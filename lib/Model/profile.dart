class Profile {
  final int userId;
  final String username;
  final String profilePicture;
  final String bannerPicture;

  Profile({
    required this.userId,
    required this.username,
    required this.profilePicture,
    required this.bannerPicture,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'profilePicture': profilePicture,
      'bannerPicture': bannerPicture,
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      userId: map['user_id'],
      username: map['username'],
      profilePicture: map['profilePicture'],
      bannerPicture: map['bannerPicture'],
    );
  }
}
