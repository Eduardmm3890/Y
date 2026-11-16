class Post {
  final String userId;
  final String postId;
  final String asocPostId;
  final String content;
  final DateTime datePublication;

  Post({
    required this.userId,
    required this.postId,
    required this.asocPostId,
    required this.content,
    required this.datePublication,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'post_id': postId,
      'asoc_post_id': asocPostId,
      'content': content,
      'date_publication': datePublication,
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      userId: map['user_id'],
      postId: map['post_id'],
      asocPostId: map['asoc_post_id'],
      content: map['content'],
      datePublication: map['date_publication'],
    );
  }
}
