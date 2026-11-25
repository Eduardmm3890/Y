import 'package:image_picker/image_picker.dart';
import 'package:y/Model/db.dart';

/// Datos que necesita la vista Editar perfil (#26).
class ProfileEditData {
  final String nombre;
  final String? imageUrl;
  final String? bannerUrl;

  ProfileEditData({required this.nombre, this.imageUrl, this.bannerUrl});
}

class ProfileController {
  final DB _db = DB();

  /// Foto y banner actuales del usuario con sesión.
  Future<ProfileEditData> cargarActual() async {
    final id = _db.currentUserId;
    if (id == null) throw StateError('No hay sesión iniciada');
    final user = await _db.findUser(id);
    final profile = await _db.findProfile(id);

    Future<String?> urlDe(String? mediaId) async {
      if (mediaId == null) return null;
      final media = await _db.findMedia(mediaId);
      return media == null ? null : _db.mediaUrl(media);
    }

    return ProfileEditData(
      nombre: user?.username ?? '',
      imageUrl: await urlDe(profile?.profileImage),
      bannerUrl: await urlDe(profile?.profileBanner),
    );
  }

  /// Sube solo las imágenes que el usuario cambió.
  Future<void> guardar({XFile? imagen, XFile? banner}) async {
    if (imagen != null) await _db.updateProfileImage(imagen);
    if (banner != null) await _db.updateProfileBanner(banner);
  }
}