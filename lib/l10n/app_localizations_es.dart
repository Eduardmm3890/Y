// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get inicio => 'Inicio';

  @override
  String get siguiendo => 'Siguiendo';

  @override
  String get crearPost => 'Crear post';

  @override
  String get enRespuestaA => 'En respuesta a';

  @override
  String get posts => 'Posts';

  @override
  String get likes => 'Likes';

  @override
  String get seguir => 'Seguir';

  @override
  String get seguidores => 'Seguidores';

  @override
  String seUnio(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMM(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Se unió en $fechaString';
  }

  @override
  String cantidadPosts(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get crearCuenta => 'Crear una cuenta';

  @override
  String get nombreUsuario => 'Nombre de usuario';

  @override
  String get correoElectronico => 'Correo electrónico';

  @override
  String get ayudaContrasena => 'Asegúrate de que tenga 8 caracteres o más.';

  @override
  String get contrasena => 'Contraseña';

  @override
  String get registrarse => 'Registrarse';

  @override
  String get iniciaSesion => 'Inicia sesión';

  @override
  String get iniciarSesion => 'Iniciar sesión';

  @override
  String get registrate => 'Regístrate';

  @override
  String get errorCamposVacios => 'Completa todos los campos.';

  @override
  String get errorCorreoInvalido => 'Escribe un correo electrónico válido.';

  @override
  String get errorContrasenaCorta =>
      'La contraseña debe tener 8 caracteres o más.';

  @override
  String get errorUsuarioEnUso => 'Ese nombre de usuario ya está en uso.';

  @override
  String get errorCorreoEnUso => 'Ya existe una cuenta con ese correo.';

  @override
  String get errorCredenciales => 'Correo o contraseña incorrectos.';

  @override
  String get errorDesconocido => 'Ocurrió un error. Inténtalo de nuevo.';

  @override
  String get cerrarSesion => 'Cerrar sesión';

  @override
  String get verPerfil => 'Ver perfil';

  @override
  String get followersTitle => 'Seguidores';

  @override
  String get followingTitle => 'Siguiendo';

  @override
  String get likesTitle => 'Me gusta';

  @override
  String get listLoadError => 'No se pudo cargar la lista.';

  @override
  String get emptyList => 'Esta lista está vacía.';

  @override
  String get createPostTitle => 'Crear publicación';

  @override
  String get publish => 'Publicar';

  @override
  String get postComposerHint => '¿Qué está pasando?';

  @override
  String get addMediaHint => 'Agrega imágenes, GIF o videos.';

  @override
  String get removeFile => 'Quitar archivo';

  @override
  String get addMedia => 'Agregar imágenes, GIF o videos';

  @override
  String pickFilesError(Object error) {
    return 'No se pudieron seleccionar los archivos. $error';
  }

  @override
  String publishError(Object error) {
    return 'No se pudo publicar. $error';
  }

  @override
  String get repliesTitle => 'Respuestas';

  @override
  String get postDetailTitle => 'Publicación';

  @override
  String get repliesLoadError => 'No se pudieron cargar las respuestas.';

  @override
  String get emptyReplies => 'Aún no hay respuestas.';

  @override
  String get replyHint => 'Escribe una respuesta';

  @override
  String replyError(Object error) {
    return 'No se pudo responder. $error';
  }

  @override
  String updateLikeError(Object error) {
    return 'No se pudo actualizar el me gusta. $error';
  }

  @override
  String feedLoadError(Object error) {
    return 'No se pudo cargar el feed. $error';
  }

  @override
  String get emptyHomeFeed =>
      'Aún no hay publicaciones. ¡Sé el primero en publicar!';

  @override
  String get emptyFollowingFeed =>
      'Aún no hay publicaciones de las cuentas que sigues.';

  @override
  String get privateLists =>
      'Las listas de seguidores y seguidos de esta cuenta son privadas.';

  @override
  String followUpdateError(Object error) {
    return 'No se pudo actualizar el seguimiento. $error';
  }

  @override
  String get privatePostsMessage =>
      'Esta cuenta es privada. Sigue a este usuario para ver sus publicaciones.';

  @override
  String get privateLikesMessage => 'Los me gusta de esta cuenta son privados.';

  @override
  String get emptyUserPosts => 'Este usuario todavía no ha publicado.';

  @override
  String get emptyUserLikes =>
      'Este usuario todavía no ha dado me gusta a publicaciones.';

  @override
  String get viewReplies => 'Ver respuestas';

  @override
  String get unlike => 'Quitar me gusta';

  @override
  String get like => 'Me gusta';

  @override
  String get previousFile => 'Archivo anterior';

  @override
  String get nextFile => 'Archivo siguiente';

  @override
  String get userFallback => 'usuario';

  @override
  String fileCounter(int current, int total) {
    return '$current/$total';
  }

  @override
  String get configuracion => 'Configuración';

  @override
  String get editarPerfil => 'Editar perfil';

  @override
  String get editarPerfilDescripcion => 'Cambiar foto de perfil y banner';

  @override
  String get idioma => 'Idioma';

  @override
  String get idiomaDescripcion => 'Español o inglés';

  @override
  String get tema => 'Tema';

  @override
  String get temaDescripcion => 'Claro u oscuro';

  @override
  String get temaClaro => 'Claro';

  @override
  String get temaOscuro => 'Oscuro';

  @override
  String get temaSistema => 'Igual que el sistema';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'Inglés';

  @override
  String get idiomaSistema => 'Igual que el sistema';

  @override
  String get buscarUsuarios => 'Buscar usuarios';

  @override
  String get buscarUsuariosHint => 'Busca por nombre de usuario';

  @override
  String get sinResultados => 'No se encontraron usuarios.';

  @override
  String get solicitudesSeguimiento => 'Solicitudes de seguimiento';

  @override
  String get sinSolicitudes => 'No tienes solicitudes pendientes.';

  @override
  String get aceptar => 'Aceptar';

  @override
  String get rechazar => 'Rechazar';

  @override
  String get solicitar => 'Solicitar';

  @override
  String get solicitado => 'Solicitado';

  @override
  String get cuentaPrivada => 'Cuenta privada';

  @override
  String get cuentaPrivadaDescripcion =>
      'Solo las personas que apruebes pueden ver tus posts, likes y listas.';

  @override
  String get cambiarFotoPerfil => 'Cambiar foto de perfil';

  @override
  String get cambiarBanner => 'Cambiar banner';

  @override
  String get guardar => 'Guardar';

  @override
  String get perfilActualizado => 'Perfil actualizado';

  @override
  String perfilActualizarError(Object error) {
    return 'No se pudo actualizar el perfil. $error';
  }
}
