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
  /// In en, this message translates to:
  /// **'Home'**
  String get inicio;

  /// No description provided for @siguiendo.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get siguiendo;

  /// No description provided for @crearPost.
  ///
  /// In en, this message translates to:
  /// **'Create post'**
  String get crearPost;

  /// No description provided for @enRespuestaA.
  ///
  /// In en, this message translates to:
  /// **'Replying to'**
  String get enRespuestaA;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @likes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get likes;

  /// No description provided for @seguir.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get seguir;

  /// No description provided for @seguidores.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get seguidores;

  /// No description provided for @seUnio.
  ///
  /// In en, this message translates to:
  /// **'Joined {fecha}'**
  String seUnio(DateTime fecha);

  /// No description provided for @cantidadPosts.
  ///
  /// In en, this message translates to:
  /// **'{cantidad, plural, =1{1 post} other{{cantidad} posts}}'**
  String cantidadPosts(int cantidad);

  /// No description provided for @crearCuenta.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get crearCuenta;

  /// No description provided for @nombreUsuario.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get nombreUsuario;

  /// No description provided for @correoElectronico.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get correoElectronico;

  /// No description provided for @ayudaContrasena.
  ///
  /// In en, this message translates to:
  /// **'Make sure it has 8 characters or more.'**
  String get ayudaContrasena;

  /// No description provided for @contrasena.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get contrasena;

  /// No description provided for @registrarse.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get registrarse;

  /// No description provided for @iniciaSesion.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get iniciaSesion;

  /// No description provided for @iniciarSesion.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get iniciarSesion;

  /// No description provided for @registrate.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get registrate;

  /// No description provided for @errorCamposVacios.
  ///
  /// In en, this message translates to:
  /// **'Fill in all the fields.'**
  String get errorCamposVacios;

  /// No description provided for @errorCorreoInvalido.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorCorreoInvalido;

  /// No description provided for @errorContrasenaCorta.
  ///
  /// In en, this message translates to:
  /// **'The password must have 8 characters or more.'**
  String get errorContrasenaCorta;

  /// No description provided for @errorUsuarioEnUso.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get errorUsuarioEnUso;

  /// No description provided for @errorCorreoEnUso.
  ///
  /// In en, this message translates to:
  /// **'An account with that email already exists.'**
  String get errorCorreoEnUso;

  /// No description provided for @errorCredenciales.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errorCredenciales;

  /// No description provided for @errorDesconocido.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorDesconocido;

  /// No description provided for @cerrarSesion.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get cerrarSesion;

  /// No description provided for @verPerfil.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get verPerfil;

  /// No description provided for @followersTitle.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followersTitle;

  /// No description provided for @followingTitle.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingTitle;

  /// No description provided for @likesTitle.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get likesTitle;

  /// No description provided for @listLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list.'**
  String get listLoadError;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'This list is empty.'**
  String get emptyList;

  /// No description provided for @createPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Create post'**
  String get createPostTitle;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @postComposerHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s happening?'**
  String get postComposerHint;

  /// No description provided for @addMediaHint.
  ///
  /// In en, this message translates to:
  /// **'Add images, GIFs, or videos.'**
  String get addMediaHint;

  /// No description provided for @removeFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get removeFile;

  /// No description provided for @addMedia.
  ///
  /// In en, this message translates to:
  /// **'Add images, GIFs, or videos'**
  String get addMedia;

  /// No description provided for @pickFilesError.
  ///
  /// In en, this message translates to:
  /// **'Could not select files. {error}'**
  String pickFilesError(Object error);

  /// No description provided for @publishError.
  ///
  /// In en, this message translates to:
  /// **'Could not publish. {error}'**
  String publishError(Object error);

  /// No description provided for @repliesTitle.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get repliesTitle;

  /// No description provided for @postDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postDetailTitle;

  /// No description provided for @repliesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load replies.'**
  String get repliesLoadError;

  /// No description provided for @emptyReplies.
  ///
  /// In en, this message translates to:
  /// **'There are no replies yet.'**
  String get emptyReplies;

  /// No description provided for @replyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply'**
  String get replyHint;

  /// No description provided for @replyError.
  ///
  /// In en, this message translates to:
  /// **'Could not reply. {error}'**
  String replyError(Object error);

  /// No description provided for @updateLikeError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the like. {error}'**
  String updateLikeError(Object error);

  /// No description provided for @feedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the feed. {error}'**
  String feedLoadError(Object error);

  /// No description provided for @emptyHomeFeed.
  ///
  /// In en, this message translates to:
  /// **'No posts yet. Be the first to publish!'**
  String get emptyHomeFeed;

  /// No description provided for @emptyFollowingFeed.
  ///
  /// In en, this message translates to:
  /// **'There are no posts from accounts you follow yet.'**
  String get emptyFollowingFeed;

  /// No description provided for @privateLists.
  ///
  /// In en, this message translates to:
  /// **'This account\'s follower and following lists are private.'**
  String get privateLists;

  /// No description provided for @followUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the follow. {error}'**
  String followUpdateError(Object error);

  /// No description provided for @privatePostsMessage.
  ///
  /// In en, this message translates to:
  /// **'This account is private. Follow this user to see their posts.'**
  String get privatePostsMessage;

  /// No description provided for @privateLikesMessage.
  ///
  /// In en, this message translates to:
  /// **'This account\'s likes are private.'**
  String get privateLikesMessage;

  /// No description provided for @emptyUserPosts.
  ///
  /// In en, this message translates to:
  /// **'This user has not posted yet.'**
  String get emptyUserPosts;

  /// No description provided for @emptyUserLikes.
  ///
  /// In en, this message translates to:
  /// **'This user has not liked any posts yet.'**
  String get emptyUserLikes;

  /// No description provided for @viewReplies.
  ///
  /// In en, this message translates to:
  /// **'View replies'**
  String get viewReplies;

  /// No description provided for @unlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get unlike;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @previousFile.
  ///
  /// In en, this message translates to:
  /// **'Previous file'**
  String get previousFile;

  /// No description provided for @nextFile.
  ///
  /// In en, this message translates to:
  /// **'Next file'**
  String get nextFile;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'user'**
  String get userFallback;

  /// No description provided for @fileCounter.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String fileCounter(int current, int total);

  /// No description provided for @configuracion.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get configuracion;

  /// No description provided for @editarPerfil.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editarPerfil;

  /// No description provided for @editarPerfilDescripcion.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture and banner'**
  String get editarPerfilDescripcion;

  /// No description provided for @idioma.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get idioma;

  /// No description provided for @idiomaDescripcion.
  ///
  /// In en, this message translates to:
  /// **'Spanish or English'**
  String get idiomaDescripcion;

  /// No description provided for @tema.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get tema;

  /// No description provided for @temaDescripcion.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get temaDescripcion;

  /// No description provided for @temaClaro.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get temaClaro;

  /// No description provided for @temaOscuro.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get temaOscuro;

  /// No description provided for @temaSistema.
  ///
  /// In en, this message translates to:
  /// **'Same as system'**
  String get temaSistema;

  /// No description provided for @idiomaEspanol.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get idiomaEspanol;

  /// No description provided for @idiomaIngles.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get idiomaIngles;

  /// No description provided for @idiomaSistema.
  ///
  /// In en, this message translates to:
  /// **'Same as system'**
  String get idiomaSistema;

  /// No description provided for @buscarUsuarios.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get buscarUsuarios;

  /// No description provided for @buscarUsuariosHint.
  ///
  /// In en, this message translates to:
  /// **'Search by username'**
  String get buscarUsuariosHint;

  /// No description provided for @sinResultados.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get sinResultados;

  /// No description provided for @solicitudesSeguimiento.
  ///
  /// In en, this message translates to:
  /// **'Follow requests'**
  String get solicitudesSeguimiento;

  /// No description provided for @sinSolicitudes.
  ///
  /// In en, this message translates to:
  /// **'You have no pending follow requests.'**
  String get sinSolicitudes;

  /// No description provided for @aceptar.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get aceptar;

  /// No description provided for @rechazar.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get rechazar;

  /// No description provided for @solicitar.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get solicitar;

  /// No description provided for @solicitado.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get solicitado;

  /// No description provided for @cuentaPrivada.
  ///
  /// In en, this message translates to:
  /// **'Private account'**
  String get cuentaPrivada;

  /// No description provided for @cuentaPrivadaDescripcion.
  ///
  /// In en, this message translates to:
  /// **'Only people you approve can see your posts, likes and lists.'**
  String get cuentaPrivadaDescripcion;

  /// No description provided for @cambiarFotoPerfil.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get cambiarFotoPerfil;

  /// No description provided for @cambiarBanner.
  ///
  /// In en, this message translates to:
  /// **'Change banner'**
  String get cambiarBanner;

  /// No description provided for @guardar.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get guardar;

  /// No description provided for @perfilActualizado.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get perfilActualizado;

  /// No description provided for @perfilActualizarError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the profile. {error}'**
  String perfilActualizarError(Object error);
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
