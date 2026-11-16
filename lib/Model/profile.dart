/// Perfil del usuario (tabla public.profiles de Supabase).
/// La fila la crea el trigger handle_new_user al registrarse.
class Profile {
  final String userId; // uuid de Supabase Auth (columna user_id)
  final String profileImage;
  final String profileBanner;

  Profile({
    required this.userId,
    required this.profileImage,
    required this.profileBanner,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'profile_image': profileImage,
      'profile_banner': profileBanner,
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      userId: map['user_id'],
      profileImage: map['profile_image'],
      profileBanner: map['profile_banner'],
    );
  }
}
