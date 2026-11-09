import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

class DB {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> insertUser(User user) async {
    try {
      await supabase.from('users').insert({
        'username': user.username,
        'email': user.email,
        'password': user.password,
      });

      return {'message': '', 'code': 1};
    } on PostgrestException catch (error) {
      return {'message': error.message, 'code': error.code};
    } catch (error) {
      return {'message': error, 'code': -1};
    }
  }

  Future<List<Map<String, dynamic>>> getUser(
    int id,
    String username,
    String email,
  ) async {
    final querry = await supabase
        .from('users')
        .select()
        .or('id.eq.$id,username.eq.$username,email.eq.$email');

    return querry;
  }

  Future<Map<String, dynamic>> updateUser(User user) async {
    try {
      if (user.id == null) {
        return {'message': 'No se puede actualizar un usuario sin id', 'code': -1};
      }

      await supabase.from('users').update({
        'username': user.username,
        'email': user.email,
        'password': user.password,
      }).eq('id', user.id!);
      return {'message': '', 'code': 1};
    } catch (error) {
      return {'message': error.toString(), 'code': -1};
    }
  }

  Future<Map<String, dynamic>> insertProfile(Profile profile) async {
    try {
      await supabase.from('profiles').insert({
        'user_id': profile.userId,
        'username': profile.username,
        'profilePicture': profile.profilePicture,
        'bannerPicture': profile.bannerPicture,
      });
      return {'message': '', 'code': 1};
    } on PostgrestException catch (error) {
      return {'message': error.message, 'code': error.code};
    } catch (error) {
      return {'message': error, 'code': -1};
    }
  }
}
