class File{
  final int position;
  final String mediaId;
  final String postId;

  File({
    required this.position,
    required this.mediaId,
    required this.postId
  });

  Map<String, dynamic> toMap(){
    return {
      'media_id': mediaId,
      'post_id': postId,
      'position': position
    };
  }

  factory File.fromMap(Map<String, dynamic> map){
    return File(
      position: map['position'],
      postId: map['post_id'],
      mediaId: map['media_id']
    );
  }
}