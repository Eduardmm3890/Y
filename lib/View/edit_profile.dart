import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/profile_controller.dart';
import 'package:y/View/post_card.dart' show Avatar;
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

/// Vista Editar perfil (issue #26): cambiar foto de perfil y banner.
/// Al guardar devuelve true a la pantalla anterior.
class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfile();
}

class _EditProfile extends State<EditProfile> {
  final ProfileController _controller = ProfileController();
  final ImagePicker _picker = ImagePicker();

  late final Future<ProfileEditData> _actual = _controller.cargarActual();

  // Imágenes nuevas elegidas (todavía sin subir) y sus bytes para la vista previa.
  XFile? _imagen;
  XFile? _banner;
  Uint8List? _imagenBytes;
  Uint8List? _bannerBytes;
  bool _guardando = false;

  bool get _hayCambios => _imagen != null || _banner != null;

  Future<void> _elegir({required bool esBanner}) async {
    try {
      final elegida = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: esBanner ? 1500 : 800,
        imageQuality: 85,
      );
      if (elegida == null) return;
      final bytes = await elegida.readAsBytes();
      if (!mounted) return;
      setState(() {
        if (esBanner) {
          _banner = elegida;
          _bannerBytes = bytes;
        } else {
          _imagen = elegida;
          _imagenBytes = bytes;
        }
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pickFilesError('$error'))));
    }
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      await _controller.guardar(imagen: _imagen, banner: _banner);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.perfilActualizarError('$error'))),
      );
    }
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
        title: Text(l10n.editarPerfil),
        actions: [
          TextButton(
            onPressed: (_hayCambios && !_guardando) ? _guardar : null,
            child: _guardando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(),
                  )
                : Text(l10n.guardar),
          ),
        ],
      ),
      body: FutureBuilder<ProfileEditData>(
        future: _actual,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Error cargando perfil: ${snapshot.error}');
            return Center(child: Text(l10n.errorDesconocido));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _contenido(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _contenido(BuildContext context, ProfileEditData actual) {
    final l10n = AppLocalizations.of(context)!;

    // Banner: imagen nueva > imagen actual > degradado azul.
    final ImageProvider? bannerImagen = _bannerBytes != null
        ? MemoryImage(_bannerBytes!)
        : (actual.bannerUrl == null ? null : NetworkImage(actual.bannerUrl!));

    // Foto: la nueva se muestra con CircleAvatar; si no, el Avatar de siempre.
    final fotoRadio = 40.0;

    Widget camara() => Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Colors.black54,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.camera_alt_outlined, color: Colors.white),
    );

    return ListView(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Banner (toca para cambiarlo)
            Semantics(
              button: true,
              label: l10n.cambiarBanner,
              child: GestureDetector(
                onTap: _guardando ? null : () => _elegir(esBanner: true),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: YColors.azul,
                    image: bannerImagen == null
                        ? null
                        : DecorationImage(
                            image: bannerImagen,
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: Center(child: camara()),
                ),
              ),
            ),
            // Foto de perfil (toca para cambiarla)
            Positioned(
              left: 16,
              top: 96,
              child: Semantics(
                button: true,
                label: l10n.cambiarFotoPerfil,
                child: GestureDetector(
                  onTap: _guardando ? null : () => _elegir(esBanner: false),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: YColors.fondo(context),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _imagenBytes != null
                            ? CircleAvatar(
                                radius: fotoRadio,
                                backgroundImage: MemoryImage(_imagenBytes!),
                              )
                            : Avatar(
                                nombre: actual.nombre,
                                color: Colors.blue,
                                radio: fotoRadio,
                                imagenUrl: actual.imageUrl,
                              ),
                        camara(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        // Espacio para que la foto, que sobresale del banner, no tape lo de abajo.
        const SizedBox(height: 64),
        ListTile(
          leading: Icon(Icons.image_outlined, color: YColors.secundario(context)),
          title: Text(
            l10n.cambiarBanner,
            style: TextStyle(color: YColors.texto(context)),
          ),
          onTap: _guardando ? null : () => _elegir(esBanner: true),
        ),
        ListTile(
          leading: Icon(
            Icons.account_circle_outlined,
            color: YColors.secundario(context),
          ),
          title: Text(
            l10n.cambiarFotoPerfil,
            style: TextStyle(color: YColors.texto(context)),
          ),
          onTap: _guardando ? null : () => _elegir(esBanner: false),
        ),
      ],
    );
  }
}