import 'package:y/Model/sample_data.dart';

/// Controlador de los feeds y del perfil.
/// Por ahora entrega datos de ejemplo; luego leerá de la base de datos.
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
}
