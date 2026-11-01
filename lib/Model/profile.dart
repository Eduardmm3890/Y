class Profile{
  final int? id;
  final String username;
  final String profilePicture;
  final String bannerPicture;

  Profile({this.id, required this.username, required this.profilePicture, required this.bannerPicture});

  Map<String, dynamic> toMap(){
    return {
      'id': id,
      'username': username,
      'profilePicture': profilePicture,
      'bannerPicture': bannerPicture
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map){
    return Profile(
      id: map['id'],
      username: map['username'],
      profilePicture: map['profilePicture'],
      bannerPicture: map['bannerPicture']
    );
  }
}