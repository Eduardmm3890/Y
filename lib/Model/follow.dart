class Follow {
  final String followerId;
  final String followId;

  Follow({required this.followerId, required this.followId});

  Map<String, dynamic> toMap() {
    return {'follower_id': followerId, 'follow_id': followId};
  }

  factory Follow.fromMap(Map<String, dynamic> map) {
    return Follow(followerId: map['follower_id'], followId: map['follow_id']);
  }
}
