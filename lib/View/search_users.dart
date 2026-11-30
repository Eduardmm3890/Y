import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/post_card.dart' show Avatar;
import 'package:y/View/profile.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

/// Búsqueda de usuarios por nombre de usuario (#51).
/// Al tocar un resultado se abre su perfil.
class SearchUsers extends StatefulWidget {
  const SearchUsers({super.key});

  @override
  State<SearchUsers> createState() => _SearchUsersState();
}

class _SearchUsersState extends State<SearchUsers> {
  final TextEditingController _texto = TextEditingController();
  final Map<String, Future<String?>> _avatarUrls = {};
  Timer? _espera;
  Future<List<Map<String, dynamic>>>? _resultados;

  /// Espera a que se deje de escribir (300 ms) antes de consultar Supabase.
  void _alEscribir(String valor) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _resultados = valor.trim().isEmpty
            ? null
            : DB().searchUsers(valor);
      });
    });
  }

  Future<String?> _avatarUrl(String userId) => _avatarUrls.putIfAbsent(
    userId,
    () => DB().profileImageUrlForUser(userId),
  );

  @override
  void dispose() {
    _espera?.cancel();
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
        surfaceTintColor: Colors.transparent,
        title: TextField(
          controller: _texto,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _alEscribir,
          decoration: InputDecoration(
            hintText: l10n.buscarUsuariosHint,
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
      ),
      body: _resultados == null
          ? const SizedBox.shrink()
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _resultados,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(l10n.errorDesconocido));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final usuarios = snapshot.data!;
                if (usuarios.isEmpty) {
                  return Center(child: Text(l10n.sinResultados));
                }
                return ListView.builder(
                  itemCount: usuarios.length,
                  itemBuilder: (context, i) {
                    final username = usuarios[i]['username'] as String;
                    final userId = usuarios[i]['user_id'] as String;
                    return ListTile(
                      leading: FutureBuilder<String?>(
                        future: _avatarUrl(userId),
                        builder: (context, snapshot) => Avatar(
                          nombre: username,
                          color: YColors.azul,
                          radio: 20,
                          imagenUrl: snapshot.data,
                        ),
                      ),
                      title: Text(username),
                      subtitle: Text('@$username'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Profile(usuario: username),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
