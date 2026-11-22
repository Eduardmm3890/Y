import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @inicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get inicio;

  /// No description provided for @siguiendo.
  ///
  /// In es, this message translates to:
  /// **'Siguiendo'**
  String get siguiendo;

  /// No description provided for @crearPost.
  ///
  /// In es, this message translates to:
  /// **'Crear post'**
  String get crearPost;

  /// No description provided for @enRespuestaA.
  ///
  /// In es, this message translates to:
  /// **'En respuesta a'**
  String get enRespuestaA;

  /// No description provided for @posts.
  ///
  /// In es, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @likes.
  ///
  /// In es, this message translates to:
  /// **'Likes'**
  String get likes;

  /// No description provided for @seguir.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get seguir;

  /// No description provided for @seguidores.
  ///
  /// In es, this message translates to:
  /// **'Seguidores'**
  String get seguidores;

  /// No description provided for @seUnio.
  ///
  /// In es, this message translates to:
  /// **'Se unió en {fecha}'**
  String seUnio(DateTime fecha);

  /// No description provided for @cantidadPosts.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 post} other{{cantidad} posts}}'**
  String cantidadPosts(int cantidad);

  /// No description provided for @crearCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear una cuenta'**
  String get crearCuenta;

  /// No description provided for @nombreUsuario.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get nombreUsuario;

  /// No description provided for @correoElectronico.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correoElectronico;

  /// No description provided for @ayudaContrasena.
  ///
  /// In es, this message translates to:
  /// **'Asegúrate de que tenga 8 caracteres o más.'**
  String get ayudaContrasena;

  /// No description provided for @contrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// No description provided for @registrarse.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get registrarse;

  /// No description provided for @iniciaSesion.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get iniciaSesion;

  /// No description provided for @iniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get iniciarSesion;

  /// No description provided for @registrate.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get registrate;

  /// No description provided for @errorCamposVacios.
  ///
  /// In es, this message translates to:
  /// **'Completa todos los campos.'**
  String get errorCamposVacios;

  /// No description provided for @errorCorreoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo electrónico válido.'**
  String get errorCorreoInvalido;

  /// No description provided for @errorContrasenaCorta.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener 8 caracteres o más.'**
  String get errorContrasenaCorta;

  /// No description provided for @errorUsuarioEnUso.
  ///
  /// In es, this message translates to:
  /// **'Ese nombre de usuario ya está en uso.'**
  String get errorUsuarioEnUso;

  /// No description provided for @errorCorreoEnUso.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo.'**
  String get errorCorreoEnUso;

  /// No description provided for @errorCredenciales.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get errorCredenciales;

  /// No description provided for @errorDesconocido.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error. Inténtalo de nuevo.'**
  String get errorDesconocido;

  /// No description provided for @cerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get cerrarSesion;

  /// No description provided for @verPerfil.
  ///
  /// In es, this message translates to:
  /// **'Ver perfil'**
  String get verPerfil;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
