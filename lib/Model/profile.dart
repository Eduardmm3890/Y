/// Perfil del usuario (tabla public.profiles de Supabase).
/// La fila la crea el trigger handle_new_user al registrarse.
class Profile {
  final String userId; // uuid de Supabase Auth (columna user_id)
  // Ids de la tabla media (null si el usuario no ha subido foto/banner).
  final String? profileImage;
  final String? profileBanner;
  final bool isPrivate;

  Profile({
    required this.userId,
    this.profileImage,
    this.profileBanner,
    this.isPrivate = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'profile_image_media_id': profileImage,
      'profile_banner_media_id': profileBanner,
      'private': isPrivate,
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      userId: map['user_id'],
      profileImage: map['profile_image_media_id'],
      profileBanner: map['profile_banner_media_id'],
      isPrivate: map['private'] as bool? ?? false,
    );
  }
}
