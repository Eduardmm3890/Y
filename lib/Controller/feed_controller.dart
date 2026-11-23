import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';

/// Consulta publicaciones reales y prepara los datos que usan las tarjetas.
class FeedController {
  final DB _db = DB();

  /// Publicaciones recientes de las cuentas que sigue el usuario actual.
  Future<List<Map<String, dynamic>>> postsSiguiendo() async {
    final userIds = await _db.followedUserIds();
    if (userIds.isEmpty) return [];
    return cargarPosts(userIds: userIds, rootPostsOnly: true);
  }

  Future<List<Map<String, dynamic>>> cargarPosts({
    String? usuario,
    String? userId,
    List<String>? userIds,
    List<String>? postIds,
    String? parentPostId,
    bool publicOnly = false,
    bool rootPostsOnly = false,
  }) async {
    final filters = [
      usuario,
      userId,
      userIds,
      postIds,
      parentPostId,
    ].where((value) => value != null).length;
    if (filters > 1) {
      throw ArgumentError('Indica solo un filtro de usuario.');
    }
    final resolvedUserId =
        userId ??
        (usuario == null ? null : await _db.userIdForUsername(usuario));
    if (usuario != null && resolvedUserId == null) return [];
    if (userIds != null && userIds.isEmpty) return [];
    if (postIds != null && postIds.isEmpty) return [];
    var rows = await _db.fetchPosts(
      userId: resolvedUserId,
      userIds: userIds,
      postIds: postIds,
      parentPostId: parentPostId,
      rootPostsOnly: rootPostsOnly,
    );
    if (publicOnly && rows.isNotEmpty) {
      final privateUserIds = await _db.privateProfileUserIds(
        rows.map((row) => row['user_id'] as String).toSet().toList(),
      );
      rows = rows
          .where((row) => !privateUserIds.contains(row['user_id']))
          .toList();
    }
    final commentCounts = await _db.countComments(
      rows.map((row) => row['post_id'] as String).toList(),
    );
    final parentIds = rows
        .map((row) => row['asoc_post_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final parentRows = parentIds.isEmpty
        ? <Map<String, dynamic>>[]
        : await _db.fetchPosts(postIds: parentIds);
    final parentById = {
      for (final parent in parentRows) parent['post_id'] as String: parent,
    };
    final posts = <Map<String, dynamic>>[];
    for (final row in rows) {
      final author = row['users'] as Map<String, dynamic>? ?? {};
      final username = author['username'] as String? ?? 'usuario';
      final authorProfile = await _db.findProfile(row['user_id'] as String);
      final authorImage = await _urlDe(authorProfile?.profileImage);
      final files =
          (row['files'] as List<dynamic>? ?? [])
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList()
            ..sort(
              (a, b) => (a['position'] as int).compareTo(b['position'] as int),
            );
      final medias = <Map<String, String>>[];
      for (final file in files) {
        final media = file['media'] as Map<String, dynamic>?;
        if (media == null) continue;
        final bucket = media['bucket'] as String? ?? 'media';
        final path = media['path'] as String?;
        if (path == null) continue;
        final fileName = media['file_name'] as String? ?? path.split('/').last;
        medias.add({
          'url': _db.supabase.storage.from(bucket).getPublicUrl(path),
          'name': fileName,
          'type': _mediaType(fileName),
        });
      }
      final date = DateTime.parse(row['date_publication'] as String).toLocal();
      final postLikes = (row['likes'] as List<dynamic>? ?? [])
          .map((like) => Map<String, dynamic>.from(like as Map))
          .toList();
      final postId = row['post_id'] as String;
      final parentId = row['asoc_post_id'] as String?;
      final parent = parentId == null ? null : parentById[parentId];
      final parentAuthor = parent?['users'] as Map<String, dynamic>? ?? {};
      final parentFiles =
          (parent?['files'] as List<dynamic>? ?? [])
              .map((file) => Map<String, dynamic>.from(file as Map))
              .toList()
            ..sort(
              (a, b) => (a['position'] as int).compareTo(b['position'] as int),
            );
      String? parentImageUrl;
      if (parentFiles.isNotEmpty) {
        final media = parentFiles.first['media'] as Map<String, dynamic>?;
        final path = media?['path'] as String?;
        if (path != null) {
          final bucket = media?['bucket'] as String? ?? 'media';
          parentImageUrl = _db.supabase.storage.from(bucket).getPublicUrl(path);
        }
      }
      posts.add({
        'postId': postId,
        'userId': row['user_id'],
        'usuario': username,
        'nombre': username,
        'imagenUrlAutor': authorImage,
        'color': Colors.blue,
        'tiempo': _tiempo(date),
        'texto': row['content'] ?? '',
        'imagen': medias.isEmpty ? null : medias.first['url'],
        'medias': medias,
        'respuestaA': parentAuthor['username'],
        'postOriginalRespuesta': parent == null
            ? null
            : {
                'postId': parent['post_id'],
                'usuario': parentAuthor['username'] ?? '',
                'texto': parent['content'] ?? '',
                'imagen': parentImageUrl,
              },
        'comentarios': commentCounts[postId] ?? 0,
        'likes': postLikes.length,
        'like': postLikes.any((like) => like['user_id'] == _db.currentUserId),
      });
    }
    return posts;
  }

  Future<List<Map<String, dynamic>>> postsConLike(String userId) async {
    final postIds = await _db.likedPostIds(userId);
    if (postIds.isEmpty) return [];
    return cargarPosts(postIds: postIds);
  }

  Future<List<Map<String, dynamic>>> comentariosDe(String postId) =>
      cargarPosts(parentPostId: postId);

  String _mediaType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (const {'mp4', 'm4v', 'mov', 'webm', 'mkv', 'avi'}.contains(extension)) {
      return 'video';
    }
    return 'image';
  }

  String _tiempo(DateTime date) {
    final elapsed = DateTime.now().difference(date);
    if (elapsed.inMinutes < 1) return 'ahora';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes} min';
    if (elapsed.inDays < 1) return '${elapsed.inHours} h';
    if (elapsed.inDays < 7) return '${elapsed.inDays} d';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<Map<String, dynamic>> perfil(String username) async {
    final userId = await _db.userIdForUsername(username);
    if (userId == null) throw StateError('No se encontró el usuario');
    return _perfilPorId(userId, username, propio: userId == _db.currentUserId);
  }

  Future<Map<String, dynamic>> perfilPropio() async {
    final id = _db.currentUserId;
    if (id == null) throw StateError('No hay sesión iniciada');
    final user = await _db.findUser(id);
    if (user == null) throw StateError('No se encontró el usuario');
    return _perfilPorId(id, user.username, propio: true);
  }

  Future<Map<String, dynamic>> _perfilPorId(
    String id,
    String username, {
    required bool propio,
  }) async {
    final user = await _db.findUser(id);
    final profile = await _db.findProfile(id);
    final postCount = await _db.countPosts(id);
    final followingCount = await _db.countFollowing(id);
    final followerCount = await _db.countFollowers(id);
    final isFollowing = await _db.isFollowing(id);
    final requested = propio || isFollowing
        ? false
        : await _db.hasPendingFollowRequest(id);
    final imageUrl = await _urlDe(profile?.profileImage);
    final bannerUrl = await _urlDe(profile?.profileBanner);
    return {
      'nombre': user?.username ?? username,
      'usuario': username,
      'userId': id,
      'color': Colors.blue,
      'bio': '',
      'siguiendo': followingCount,
      'seguidores': followerCount,
      'isFollowing': isFollowing,
      'requested': requested,
      'private': profile?.isPrivate ?? false,
      'posts': postCount,
      'registro': propio
          ? (_db.currentUserCreatedAt ?? DateTime.now())
          : DateTime.now(),
      'imagenUrl': imageUrl,
      'bannerUrl': bannerUrl,
      'propio': propio,
    };
  }

  Future<String?> _urlDe(String? mediaId) async {
    if (mediaId == null) return null;
    final media = await _db.findMedia(mediaId);
    return media == null ? null : _db.mediaUrl(media);
  }
}
