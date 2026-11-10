import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import 'package:y/Model/db.dart';

/// Resultado de registrarse o iniciar sesión.
/// La vista lo convierte en un texto en español o inglés (l10n).
enum AuthResult {
  ok,
  emptyFields,
  invalidEmail,
  shortPassword,
  usernameTaken,
  emailTaken,
  wrongCredentials,
  unknownError,
}

class AuthController {
  final DB _db = DB();

  static const int minPasswordLength = 8;

  Future<AuthResult> registerUser(
      String username,
      String email,
      String password,
      ) async {
    username = username.trim();
    email = email.trim();

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      return AuthResult.emptyFields;
    }
    if (!_isValidEmail(email)) return AuthResult.invalidEmail;
    if (password.length < minPasswordLength) return AuthResult.shortPassword;

    try {
      if (await _db.usernameExists(username)) return AuthResult.usernameTaken;
      await _db.signUp(email, password, username);
      return AuthResult.ok;
    } on AuthException catch (e) {
      if (e.code == 'user_already_exists') return AuthResult.emailTaken;
      return AuthResult.unknownError;
    } catch (_) {
      return AuthResult.unknownError;
    }
  }

  Future<AuthResult> loginUser(String email, String password) async {
    email = email.trim();
    if (email.isEmpty || password.isEmpty) return AuthResult.emptyFields;

    try {
      await _db.signIn(email, password);
      return AuthResult.ok;
    } on AuthException catch (e) {
      if (e.code == 'invalid_credentials') return AuthResult.wrongCredentials;
      return AuthResult.unknownError;
    } catch (_) {
      return AuthResult.unknownError;
    }
  }

  Future<void> logoutUser() => _db.signOut();

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}