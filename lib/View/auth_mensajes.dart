import 'package:y/Controller/auth_controller.dart';
import 'package:y/l10n/app_localizations.dart';

/// Convierte el resultado del AuthController en el texto que ve el usuario.
extension AuthResultTexto on AuthResult {
  String texto(AppLocalizations l10n) {
    switch (this) {
      case AuthResult.emptyFields:
        return l10n.errorCamposVacios;
      case AuthResult.invalidEmail:
        return l10n.errorCorreoInvalido;
      case AuthResult.shortPassword:
        return l10n.errorContrasenaCorta;
      case AuthResult.usernameTaken:
        return l10n.errorUsuarioEnUso;
      case AuthResult.emailTaken:
        return l10n.errorCorreoEnUso;
      case AuthResult.wrongCredentials:
        return l10n.errorCredenciales;
      case AuthResult.ok:
      case AuthResult.unknownError:
        return l10n.errorDesconocido;
    }
  }
}