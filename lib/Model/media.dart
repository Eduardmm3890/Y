class Media {
  final String mediaId;
  final String path;
  final String fileName;
  final String bucket;
  final int byteSize;

  Media({
    required this.mediaId,
    required this.path,
    required this.fileName,
    required this.bucket,
    required this.byteSize
  });

  Map<String, dynamic> toMap(){
    return {
      'media_id': mediaId,
      'file_name': fileName,
      'path': path,
      'bucket': bucket,
      'byte_size': byteSize
    };
  }

  factory Media.fromMap(Map<String, dynamic> map){
    return Media(
      mediaId: map['media_id'],
      path: map['path'],
      fileName: map['file_name'],
      byteSize: map['byte_size'],
      bucket: map['bucket']
    );
  }
}