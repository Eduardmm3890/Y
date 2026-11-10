import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:y/Model/user.dart';

/// Acceso a Supabase: autenticación (Supabase Auth) y tablas.
/// Las filas de users y profiles las crea el trigger handle_new_user
/// cuando Auth registra un usuario; por eso aquí no hay inserts.
class DB {
  final supabase = Supabase.instance.client;

  /// Registra al usuario en Supabase Auth. El username viaja en los
  /// metadatos y el trigger lo guarda en public.users.
  Future<AuthResponse> signUp(String email, String password, String username) {
    return supabase.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
  }

  Future<AuthResponse> signIn(String email, String password) {
    return supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() {
    return supabase.auth.signOut();
  }

  /// true si ya existe un usuario con ese username.
  Future<bool> usernameExists(String username) async {
    final fila = await supabase
        .from('users')
        .select('user_id')
        .eq('username', username)
        .maybeSingle();
    return fila != null;
  }

  /// Cambia el username. La política RLS solo lo permite
  /// para el usuario con la sesión iniciada.
  Future<void> updateUser(User user) async {
    await supabase
        .from('users')
        .update({'username': user.username})
        .eq('user_id', user.id);
  }
}