class Like {
  final String userId;
  final String postId;

  Like({required this.userId, required this.postId});

  Map<String, dynamic> toMap() {
    return {'user_id': userId, 'post_id': postId};
  }

  factory Like.fromMap(Map<String, dynamic> map) {
    return Like(userId: map['user_id'], postId: map['post_id']);
  }
}
