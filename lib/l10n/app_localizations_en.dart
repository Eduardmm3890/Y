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
}
