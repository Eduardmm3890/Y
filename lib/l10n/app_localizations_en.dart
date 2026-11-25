// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get inicio => 'Home';

  @override
  String get siguiendo => 'Following';

  @override
  String get crearPost => 'Create post';

  @override
  String get enRespuestaA => 'Replying to';

  @override
  String get posts => 'Posts';

  @override
  String get likes => 'Likes';

  @override
  String get seguir => 'Follow';

  @override
  String get seguidores => 'Followers';

  @override
  String seUnio(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMM(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Joined $fechaString';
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
  String get crearCuenta => 'Create an account';

  @override
  String get nombreUsuario => 'Username';

  @override
  String get correoElectronico => 'Email';

  @override
  String get ayudaContrasena => 'Make sure it has 8 characters or more.';

  @override
  String get contrasena => 'Password';

  @override
  String get registrarse => 'Sign up';

  @override
  String get iniciaSesion => 'Sign in';

  @override
  String get iniciarSesion => 'Sign in';

  @override
  String get registrate => 'Sign up';

  @override
  String get errorCamposVacios => 'Fill in all the fields.';

  @override
  String get errorCorreoInvalido => 'Enter a valid email address.';

  @override
  String get errorContrasenaCorta =>
      'The password must have 8 characters or more.';

  @override
  String get errorUsuarioEnUso => 'That username is already taken.';

  @override
  String get errorCorreoEnUso => 'An account with that email already exists.';

  @override
  String get errorCredenciales => 'Incorrect email or password.';

  @override
  String get errorDesconocido => 'Something went wrong. Please try again.';

  @override
  String get cerrarSesion => 'Log out';

  @override
  String get verPerfil => 'View profile';

  @override
  String get followersTitle => 'Followers';

  @override
  String get followingTitle => 'Following';

  @override
  String get likesTitle => 'Likes';

  @override
  String get listLoadError => 'Could not load the list.';

  @override
  String get emptyList => 'This list is empty.';

  @override
  String get createPostTitle => 'Create post';

  @override
  String get publish => 'Publish';

  @override
  String get postComposerHint => 'What\'s happening?';

  @override
  String get addMediaHint => 'Add images, GIFs, or videos.';

  @override
  String get removeFile => 'Remove file';

  @override
  String get addMedia => 'Add images, GIFs, or videos';

  @override
  String pickFilesError(Object error) {
    return 'Could not select files. $error';
  }

  @override
  String publishError(Object error) {
    return 'Could not publish. $error';
  }

  @override
  String get repliesTitle => 'Replies';

  @override
  String get postDetailTitle => 'Post';

  @override
  String get repliesLoadError => 'Could not load replies.';

  @override
  String get emptyReplies => 'There are no replies yet.';

  @override
  String get replyHint => 'Write a reply';

  @override
  String replyError(Object error) {
    return 'Could not reply. $error';
  }

  @override
  String updateLikeError(Object error) {
    return 'Could not update the like. $error';
  }

  @override
  String feedLoadError(Object error) {
    return 'Could not load the feed. $error';
  }

  @override
  String get emptyHomeFeed => 'No posts yet. Be the first to publish!';

  @override
  String get emptyFollowingFeed =>
      'There are no posts from accounts you follow yet.';

  @override
  String get privateLists =>
      'This account\'s follower and following lists are private.';

  @override
  String followUpdateError(Object error) {
    return 'Could not update the follow. $error';
  }

  @override
  String get privatePostsMessage =>
      'This account is private. Follow this user to see their posts.';

  @override
  String get privateLikesMessage => 'This account\'s likes are private.';

  @override
  String get emptyUserPosts => 'This user has not posted yet.';

  @override
  String get emptyUserLikes => 'This user has not liked any posts yet.';

  @override
  String get viewReplies => 'View replies';

  @override
  String get unlike => 'Unlike';

  @override
  String get like => 'Like';

  @override
  String get previousFile => 'Previous file';

  @override
  String get nextFile => 'Next file';

  @override
  String get userFallback => 'user';

  @override
  String fileCounter(int current, int total) {
    return '$current/$total';
  }

  @override
  String get configuracion => 'Settings';

  @override
  String get editarPerfil => 'Edit profile';

  @override
  String get editarPerfilDescripcion => 'Change profile picture and banner';

  @override
  String get idioma => 'Language';

  @override
  String get idiomaDescripcion => 'Spanish or English';

  @override
  String get tema => 'Theme';

  @override
  String get temaDescripcion => 'Light or dark';

  @override
  String get temaClaro => 'Light';

  @override
  String get temaOscuro => 'Dark';

  @override
  String get temaSistema => 'Same as system';

  @override
  String get idiomaEspanol => 'Spanish';

  @override
  String get idiomaIngles => 'English';

  @override
  String get idiomaSistema => 'Same as system';

  @override
  String get buscarUsuarios => 'Search users';

  @override
  String get buscarUsuariosHint => 'Search by username';

  @override
  String get sinResultados => 'No users found.';

  @override
  String get solicitudesSeguimiento => 'Follow requests';

  @override
  String get sinSolicitudes => 'You have no pending follow requests.';

  @override
  String get aceptar => 'Accept';

  @override
  String get rechazar => 'Decline';

  @override
  String get solicitar => 'Request';

  @override
  String get solicitado => 'Requested';

  @override
  String get cuentaPrivada => 'Private account';

  @override
  String get cuentaPrivadaDescripcion =>
      'Only people you approve can see your posts, likes and lists.';

  @override
  String get cambiarFotoPerfil => 'Change profile picture';

  @override
  String get cambiarBanner => 'Change banner';

  @override
  String get guardar => 'Save';

  @override
  String get perfilActualizado => 'Profile updated';

  @override
  String perfilActualizarError(Object error) {
    return 'Could not update the profile. $error';
  }
}
