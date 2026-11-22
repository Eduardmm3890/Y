import 'package:y/Model/sample_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';

/// Controlador de los feeds y del perfil.
/// Feeds y perfiles ajenos: datos de ejemplo (SampleData).
/// Perfil propio (perfilPropio): datos reales de Supabase.
class FeedController {
  /// Une el post con los datos de su autor (nombre y color del avatar).
  Map<String, dynamic> _conAutor(Map<String, dynamic> post) {
    final autor = SampleData.usuarios[post['usuario']]!;
    return {...post, 'nombre': autor['nombre'], 'color': autor['color']};
  }

  List<Map<String, dynamic>> postsInicio() =>
      SampleData.inicio.map(_conAutor).toList();

  List<Map<String, dynamic>> postsSiguiendo() =>
      SampleData.siguiendo.map(_conAutor).toList();

  /// Datos del perfil. Todos los usuarios de ejemplo se registraron en octubre de 2026.
  Map<String, dynamic> perfil(String usuario) => {
        ...SampleData.usuarios[usuario]!,
        'usuario': usuario,
        'registro': DateTime(2026, 10),
      };

  List<Map<String, dynamic>> postsDe(String usuario) =>
      SampleData.postsDe(usuario).map(_conAutor).toList();

  List<Map<String, dynamic>> likesDe(String usuario) =>
      SampleData.likesDe(usuario).map(_conAutor).toList();

    final DB _db = DB();

  /// Perfil del usuario con la sesión iniciada, con datos reales de Supabase.
  /// Bio, seguidores y posts todavía no existen en la base, por eso van en 0.
  Future<Map<String, dynamic>> perfilPropio() async {
    final id = _db.currentUserId;
    if (id == null) throw StateError('No hay sesión iniciada');

    final usuario = await _db.findUser(id);
    if (usuario == null) throw StateError('No se encontró el usuario');

    final perfil = await _db.findProfile(id);

    return {
      'nombre': usuario.username,
      'usuario': usuario.username,
      'color': Colors.blue,
      'bio': '',
      'siguiendo': 0,
      'seguidores': 0,
      'posts': 0,
      'registro': _db.currentUserCreatedAt ?? DateTime.now(),
      'imagenUrl': await _urlDe(perfil?.profileImage),
      'bannerUrl': await _urlDe(perfil?.profileBanner),
      'propio': true,
    };
  }

  /// Convierte un media_id en la URL de la imagen (null si no hay).
  Future<String?> _urlDe(String? mediaId) async {
    if (mediaId == null) return null;
    final media = await _db.findMedia(mediaId);
    return media == null ? null : _db.mediaUrl(media);
  }
}
