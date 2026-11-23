import 'package:material_ui/material_ui.dart';

/// Datos de ejemplo para las vistas de la semana 2 (solo diseño).
/// Se reemplazan por los datos de SQLite cuando estén los modelos
/// Post, Like y Follow.
class SampleData {
  static const Map<String, Map<String, dynamic>> usuarios = {
    'carlamedina': {
      'nombre': 'Carla Medina',
      'color': Color(0xFFE65100),
      'bio': 'Fotografía y atardeceres.',
      'siguiendo': 210,
      'seguidores': 340,
      'posts': 87,
    },
    'luisortiz': {
      'nombre': 'Luis Ortiz',
      'color': Color(0xFF00897B),
      'bio': 'Estudiante de Ingeniería en Sistemas. Café, código y béisbol.',
      'siguiendo': 128,
      'seguidores': 96,
      'posts': 42,
    },
    'andresr': {
      'nombre': 'Andrés Rosario',
      'color': Color(0xFF5E35B1),
      'bio': 'Monitor del laboratorio de computación.',
      'siguiendo': 75,
      'seguidores': 150,
      'posts': 31,
    },
    'paolanunez': {
      'nombre': 'Paola Núñez',
      'color': Color(0xFFC2185B),
      'bio': 'Me gusta caminar y tomar fotos.',
      'siguiendo': 98,
      'seguidores': 120,
      'posts': 25,
    },
    'mariapena': {
      'nombre': 'María Peña',
      'color': Color(0xFF1E88E5),
      'bio': 'Nueva en Y.',
      'siguiendo': 12,
      'seguidores': 8,
      'posts': 1,
    },
  };

  /// Posts de la pestaña Inicio (los que tienen más likes recientes).
  static const List<Map<String, dynamic>> inicio = [
    {
      'usuario': 'carlamedina',
      'tiempo': '2 h',
      'texto': 'Atardecer desde el Malecón después de clases. Valió la pena salir tarde hoy.',
      'imagen': 'atardecer',
      'comentarios': 24,
      'likes': 312,
      'like': true,
    },
    {
      'usuario': 'luisortiz',
      'tiempo': '3 h',
      'texto': '¿Alguien tiene los apuntes de la clase de bases de datos del jueves? Me perdí la parte de las llaves foráneas.',
      'comentarios': 18,
      'likes': 97,
      'like': false,
    },
    {
      'usuario': 'andresr',
      'tiempo': '5 h',
      'texto': 'Recordatorio: desde la próxima semana el laboratorio de computación abre a las 8:00 a. m.',
      'comentarios': 5,
      'likes': 64,
      'like': false,
    },
    {
      'usuario': 'paolanunez',
      'tiempo': '6 h',
      'texto': 'Ya casi terminamos el proyecto final. Solo falta la presentación.',
      'comentarios': 3,
      'likes': 40,
      'like': false,
    },
  ];

  /// Posts de la pestaña Siguiendo (del más reciente al más antiguo).
  static const List<Map<String, dynamic>> siguiendo = [
    {
      'usuario': 'mariapena',
      'tiempo': '12 min',
      'texto': 'Primer día usando Y. Me gusta que sea simple: publicar, comentar y seguir a quien me interesa.',
      'comentarios': 3,
      'likes': 12,
      'like': false,
    },
    {
      'usuario': 'luisortiz',
      'tiempo': '40 min',
      'texto': 'Café, apuntes y tres horas de estudio. Así se ve un domingo de parciales.',
      'comentarios': 7,
      'likes': 41,
      'like': true,
    },
    {
      'usuario': 'paolanunez',
      'tiempo': '1 h',
      'texto': 'Caminata por el Jardín Botánico esta mañana.',
      'imagen': 'jardin',
      'comentarios': 9,
      'likes': 88,
      'like': false,
    },
    {
      'usuario': 'andresr',
      'tiempo': '2 h',
      'texto': 'Mañana hay charla sobre desarrollo móvil en el auditorio a las 10:00 a. m. ¿Quién va?',
      'comentarios': 11,
      'likes': 53,
      'like': false,
    },
  ];

  /// Comentarios de ejemplo (un comentario también es un post).
  static const List<Map<String, dynamic>> comentarios = [
    {
      'usuario': 'luisortiz',
      'tiempo': '1 d',
      'respuestaA': 'carlamedina',
      'texto': 'Esa foto quedó increíble. ¿Desde qué parte del Malecón la tomaste?',
      'comentarios': 2,
      'likes': 15,
      'like': false,
    },
  ];

  /// Todos los posts y comentarios de un usuario, para la pestaña Posts del perfil.
  static List<Map<String, dynamic>> postsDe(String usuario) {
    final todos = [...siguiendo, ...inicio, ...comentarios];
    final vistos = <String>{};
    return todos
        .where((p) => p['usuario'] == usuario && vistos.add(p['texto'] as String))
        .toList();
  }

  /// Posts a los que el usuario le dio like (ejemplo fijo para la pestaña Likes).
  static List<Map<String, dynamic>> likesDe(String usuario) {
    return [...inicio, ...siguiendo]
        .where((p) => p['usuario'] != usuario && p['like'] == true)
        .toList();
  }
}
