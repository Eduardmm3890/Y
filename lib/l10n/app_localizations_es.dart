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
}
