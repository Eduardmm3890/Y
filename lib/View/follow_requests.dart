import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/post_card.dart' show Avatar;
import 'package:y/View/profile.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

/// Solicitudes de seguimiento recibidas (#52). Si el perfil es privado,
/// quien quiera seguirlo envía una solicitud que se acepta o rechaza aquí.
class FollowRequests extends StatefulWidget {
  const FollowRequests({super.key});

  @override
  State<FollowRequests> createState() => _FollowRequestsState();
}

class _FollowRequestsState extends State<FollowRequests> {
  late Future<List<Map<String, dynamic>>> _solicitudes = DB()
      .incomingFollowRequests();
  final Map<String, Future<String?>> _avatarUrls = {};
  final Set<String> _ocupados = {};

  Future<void> _recargar() async {
    setState(() {
      _solicitudes = DB().incomingFollowRequests();
    });
    try {
      await _solicitudes;
    } catch (_) {
      // El FutureBuilder muestra el error.
    }
  }

  Future<String?> _avatarUrl(String userId) => _avatarUrls.putIfAbsent(
    userId,
    () => DB().profileImageUrlForUser(userId),
  );

  Future<void> _responder(String requesterId, {required bool aceptar}) async {
    setState(() => _ocupados.add(requesterId));
    try {
      if (aceptar) {
        await DB().acceptFollowRequest(requesterId);
      } else {
        await DB().rejectFollowRequest(requesterId);
      }
      await _recargar();
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.followUpdateError(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _ocupados.remove(requesterId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        title: Text(l10n.solicitudesSeguimiento),
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _solicitudes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorDesconocido));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final usuarios = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _recargar,
            child: usuarios.isEmpty
                ? CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(l10n.sinSolicitudes)),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: usuarios.length,
                    itemBuilder: (context, i) {
                      final username = usuarios[i]['username'] as String;
                      final userId = usuarios[i]['user_id'] as String;
                      final ocupado = _ocupados.contains(userId);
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
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              onPressed: ocupado
                                  ? null
                                  : () => _responder(userId, aceptar: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: YColors.azul,
                                foregroundColor: Colors.white,
                                elevation: 0,
                              ),
                              child: Text(l10n.aceptar),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: ocupado
                                  ? null
                                  : () => _responder(userId, aceptar: false),
                              child: Text(l10n.rechazar),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
