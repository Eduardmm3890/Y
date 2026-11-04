import 'dart:convert';
import 'package:y/Model/db.dart';
import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';
import 'package:y/Controller/password_hashes.dart';

class AuthController {

  // Función para registrar usuarios
  Future<int> registerUser(String username, String email, String password) async{
    String hashedPassword = await PasswordHashes.hashPassword(password);

    if (username.isEmpty) return -1;
    if (email.isEmpty) return -2;

    final existeCurUser = await DB.instance.existUser(username, email);
    if (existeCurUser.isNotEmpty){
      return -3;
    }

    User user = User(username: username, email: email, password: hashedPassword);

    int user_id = await DB.instance.insertUser(user);
    Profile profile = Profile(id: user_id, username: username, profilePicture: '/assets/images/photo_profile.png', bannerPicture: '/assets/images/background_default_images.png');

    return await DB.instance.insertProfile(profile);
  }

  Future<int> loginUser(String email, String password) async{
    final existUser = await DB.instance.existUser("", email);

    if (existUser.isEmpty) return -1;
    
    String storeHash = existUser[0]['passowrd'];
    bool res = await PasswordHashes.verifyPassword(password, storeHash);

    if (res) return 1;
    return 0;
  }
}