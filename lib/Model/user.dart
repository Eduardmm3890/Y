/// Usuario de la app (tabla public.users de Supabase).
/// El correo y la contraseña los guarda Supabase Auth, no esta tabla.
class User {
  final String id; // uuid de Supabase Auth (columna user_id)
  final String username;

  User({required this.id, required this.username});

  Map<String, dynamic> toMap() {
    return {
      'user_id': id,
      'username': username,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['user_id'],
      username: map['username'],
    );
  }
}