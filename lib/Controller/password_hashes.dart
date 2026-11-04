import 'dart:convert';
import 'dart:math';
import 'package:y/Model/db.dart';
import 'package:cryptography/cryptography.dart';

class PasswordHashes {
  static final Argon2id _argon2 = Argon2id(
    memory: 19456,
    parallelism: 1,
    iterations: 2,
    hashLength: 32,
  );

  static Future<String> hashPassword(String password) async{
    final random = Random.secure();
    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256)
    );

    final result = await _argon2.deriveKeyFromPassword(
      password: password, 
      nonce: salt
    );

    final hash = await result.extractBytes();

    return "${base64Encode(salt)}:${base64Encode(hash)}";
  }

  static Future<bool> verifyPassword(String password, String storeHash) async{
    try{
      final part = storeHash.split(':');

      if (part.length != 2) return false;

      final salt = base64Decode(part[0]);
      final originalHash = base64Decode(part[1]);

      if (salt.length != 16 || originalHash.length != 32){
        return false;
      }

      final result = await _argon2.deriveKeyFromPassword(
        password: password, 
        nonce: salt
      );

      final newHash = await result.extractBytes();
      var difference = 0;

      for (var i = 0; i < originalHash.length; ++i){
        difference |= newHash[i] ^ originalHash[i];
      }

      return difference == 0;
    }
    catch(_){
      return false;
    }
  } 
}