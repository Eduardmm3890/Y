import 'package:y/Model/db.dart';
import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';
import 'package:y/Controller/password_hashes.dart';

class AuthController {
  // Función para registrar usuarios
  Future<String> registerUser(
    String username,
    String email,
    String password,
  ) async {
    String hashedPassword = await PasswordHashes.hashPassword(password);

    if (username.isEmpty) return 'Falta el nombre de usuario';
    if (email.isEmpty) return 'Falta el email';

    final existeCurUser = await DB().getUser(-1, username, email);
    if (existeCurUser.isNotEmpty) {
      return 'Nombre de usuario o email registrado';
    }

    User user = User(
      username: username,
      email: email,
      password: hashedPassword,
    );

    final res = await DB().insertUser(user);
    if (res['code'] != 1) return res['message'];

    var querry = await DB().getUser(-1, username, email);

    int userId = querry[0]['id'];
    Profile profile = Profile(
      userId: userId,
      username: username,
      profilePicture: '/assets/images/photo_profile.png',
      bannerPicture: '/assets/images/background_default_images.png',
    );

    final profileRes = await DB().insertProfile(profile);
    return profileRes['message'];
  }

  Future<bool> loginUser(String email, String password) async {
    final existUser = await DB().getUser(-1, '', email);

    if (existUser.isEmpty) return false;

    final storeHash = existUser[0]['password'] as String?;
    if (storeHash == null) return false;
    bool res = await PasswordHashes.verifyPassword(password, storeHash);

    if (res) return true;
    return false;
  }
}
