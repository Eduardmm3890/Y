import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';
import 'package:y/Model/media.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'dart:math';

/// Acceso a Supabase: autenticación (Supabase Auth) y tablas.
/// Las filas de users y profiles las crea el trigger handle_new_user
/// cuando Auth registra un usuario; por eso aquí no hay inserts.
class DB {
  final supabase = Supabase.instance.client;

  /// Registra al usuario en Supabase Auth. El username viaja en los
  /// metadatos y el trigger lo guarda en public.users.
  Future<AuthResponse> signUp(String email, String password, String username) {
    return supabase.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
  }

  Future<AuthResponse> signIn(String email, String password) {
    return supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() {
    return supabase.auth.signOut();
  }

  /// true si ya existe un usuario con ese username.
  Future<bool> usernameExists(String username) async {
    final fila = await supabase
        .from('users')
        .select('user_id')
        .eq('username', username)
        .maybeSingle();
    return fila != null;
  }

  /// Cambia el username. La política RLS solo lo permite
  /// para el usuario con la sesión iniciada.
  Future<void> updateUser(User user) async {
    await supabase
        .from('users')
        .update({'username': user.username})
        .eq('user_id', user.id);
  }

  /// Subir imagen de la foto de perfil al bucket 'media'.
  /// Se guarda el archivo en la carpeta 'profile picture'.
  /// Retorna la ruta en la que quedó guardado.
  Future<String> uploadProfilePicture(XFile file, String filename) async {
    final bytes = await file.readAsBytes();
    String path = 'profile picture/$filename';
    await supabase.storage
        .from('media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mimeType(file)),
        );
    return path;
  }

  /// Subir imagen del banner al bucket 'media'.
  /// Se guarda el archivo en la carpeta 'profile banner'.
  /// Retorna la ruta en la que quedó guardado.
  Future<String> uploadProfileBanner(XFile file, String filename) async {
    final bytes = await file.readAsBytes();
    String path = 'profile banner/$filename';
    await supabase.storage
        .from('media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mimeType(file)),
        );
    return path;
  }

  /// Cambia la foto de perfil del usuario con sesión (#26).
  Future<void> updateProfileImage(XFile file) async {
    final path = await uploadProfilePicture(file, _profileFileName(file));
    await _linkProfileMedia(path, 'profile_image_media_id');
  }

  /// Cambia el banner del perfil del usuario con sesión (#26).
  Future<void> updateProfileBanner(XFile file) async {
    final path = await uploadProfileBanner(file, _profileFileName(file));
    await _linkProfileMedia(path, 'profile_banner_media_id');
  }

  /// Nombre de archivo para las imágenes de perfil: <userId>/<uuid>.<ext>.
  /// La carpeta con el id del usuario es la que permite la política de storage,
  /// y el uuid evita que se quede en caché la imagen anterior.
  String _profileFileName(XFile file) {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';
    return '$userId/${_newId()}.$extension';
  }

  /// Enlaza en profiles la imagen subida en [path].
  /// El trigger handle_media_upload crea la fila en public.media al subir el
  /// archivo (igual que con los posts); aquí solo se lee su media_id.
  Future<void> _linkProfileMedia(String path, String column) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    final mediaRow = await supabase
        .from('media')
        .select('media_id')
        .eq('path', path)
        .single();
    await supabase
        .from('profiles')
        .update({column: mediaRow['media_id']})
        .eq('user_id', userId);
  }

  /// Consulta sobre un solo perfil de usuario
  /// Retorna null, si no se encontro dicho perfil
  /// Caso contario, retorna un Profile
  Future<Profile?> findProfile(String userId) async {
    final data = await supabase
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    print('PROFILE ROW: $data');

    if (data == null) return null;
    return Profile.fromMap(data);
  }

  /// Consultar sobre un archivo multimedia
  /// Returna null, si no se encontro el archivo
  /// Retura Media en caso contrario
  Future<Media?> findMedia(String mediaId) async {
    final data = await supabase
        .from('media')
        .select()
        .eq('media_id', mediaId)
        .maybeSingle();

    if (data == null) return null;
    return Media.fromMap(data);
  }

  /// Resuelve la foto de perfil siguiendo las referencias profiles -> media.
  Future<String?> profileImageUrlForUser(String userId) async {
    final profile = await findProfile(userId);
    final mediaId = profile?.profileImage;
    if (mediaId == null) return null;
    final media = await findMedia(mediaId);
    return media == null ? null : mediaUrl(media);
  }

  /// Id del usuario con la sesión iniciada (null si no hay sesión).
  String? get currentUserId => supabase.auth.currentUser?.id;

  /// Fecha en que se creó la cuenta del usuario con la sesión iniciada.
  DateTime? get currentUserCreatedAt {
    final fecha = supabase.auth.currentUser?.createdAt;
    return fecha == null ? null : DateTime.parse(fecha);
  }

  /// Busca un usuario por su id. Retorna null si no existe.
  Future<User?> findUser(String userId) async {
    final data = await supabase
        .from('users')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (data == null) return null;
    return User.fromMap(data);
  }

  /// URL para mostrar un archivo de la tabla media.
  String mediaUrl(Media media) {
    return supabase.storage.from('media').getPublicUrl(media.path);
  }

  /// Crea una publicación y vincula sus archivos en el orden seleccionado.
  Future<void> createPost(String content, List<XFile> files) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');

    final postId = _newId();
    await _insertPost(postId, userId, content, parentPostId: null);
    await _uploadPostFiles(postId, files);
  }

  Future<void> _uploadPostFiles(String postId, List<XFile> files) async {
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      final extension = file.name.contains('.')
          ? file.name.split('.').last
          : 'jpg';
      final fileName = '${_newId()}.$extension';
      final path = 'posts/$postId/$fileName';

      await supabase.storage
          .from('media')
          .uploadBinary(
            path,
            await file.readAsBytes(),
            fileOptions: FileOptions(contentType: _mimeType(file)),
          );
      // A database trigger creates the matching row in public.media when the
      // object is added to storage; only read its ID here.
      final mediaRow = await supabase
          .from('media')
          .select('media_id')
          .eq('path', path)
          .single();
      await supabase.from('files').insert({
        'post_id': postId,
        'media_id': mediaRow['media_id'],
        'position': i,
      });
    }
  }

  String _mimeType(XFile file) {
    if (file.mimeType != null) return file.mimeType!;
    final extension = file.name.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'mp4' || 'm4v' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      _ => 'application/octet-stream',
    };
  }

  /// Devuelve publicaciones recientes, con los datos asociados para el feed.
  Future<List<Map<String, dynamic>>> fetchPosts({
    String? userId,
    List<String>? userIds,
    List<String>? postIds,
    String? parentPostId,
    bool rootPostsOnly = false,
  }) async {
    final filters = [
      userId,
      userIds,
      postIds,
      parentPostId,
    ].where((filter) => filter != null).length;
    if (filters > 1) {
      throw ArgumentError('Indica un solo filtro para consultar posts.');
    }
    if ((userIds != null && userIds.isEmpty) ||
        (postIds != null && postIds.isEmpty)) {
      return [];
    }

    var query = supabase
        .from('posts')
        .select(
          'post_id,user_id,content,date_publication,asoc_post_id,'
          'users!posts_user_id_fkey(username),'
          'files(position,media_id,media(path,bucket,file_name,byte_size)),'
          'likes(user_id)',
        );
    if (userId != null) query = query.eq('user_id', userId);
    if (userIds != null) query = query.inFilter('user_id', userIds);
    if (postIds != null) query = query.inFilter('post_id', postIds);
    if (parentPostId != null) query = query.eq('asoc_post_id', parentPostId);
    if (rootPostsOnly) query = query.isFilter('asoc_post_id', null);
    final rows = await query.order('date_publication', ascending: false);
    return rows
        .map<Map<String, dynamic>>((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<Set<String>> privateProfileUserIds(List<String> userIds) async {
    if (userIds.isEmpty) return {};
    final rows = await supabase
        .from('profiles')
        .select('user_id')
        .eq('private', true)
        .inFilter('user_id', userIds);
    return rows.map((row) => row['user_id'] as String).toSet();
  }

  /// IDs de las cuentas que sigue la sesión actual.
  Future<List<String>> followedUserIds() async {
    final userId = currentUserId;
    if (userId == null) return [];
    final rows = await supabase
        .from('follows')
        .select('follow_id')
        .eq('follower_id', userId);
    return rows.map((row) => row['follow_id'] as String).toList();
  }

  Future<List<Map<String, dynamic>>> fetchFollowingUsers(String userId) async {
    final rows = await supabase
        .from('follows')
        .select('follow_id')
        .eq('follower_id', userId);
    return _usersForIds(rows.map((row) => row['follow_id'] as String).toList());
  }

  Future<List<Map<String, dynamic>>> fetchFollowerUsers(String userId) async {
    final rows = await supabase
        .from('follows')
        .select('follower_id')
        .eq('follow_id', userId);
    return _usersForIds(
      rows.map((row) => row['follower_id'] as String).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> _usersForIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final rows = await supabase
        .from('users')
        .select('user_id,username')
        .inFilter('user_id', ids);
    final users = rows.map((row) => Map<String, dynamic>.from(row)).toList();
    final userById = {
      for (final user in users) user['user_id'] as String: user,
    };
    final result = <Map<String, dynamic>>[];
    for (final id in ids) {
      final user = userById[id];
      if (user == null) continue;
      result.add(user);
    }
    return result;
  }

  Future<int> countFollowing(String userId) async {
    final rows = await supabase
        .from('follows')
        .select('follow_id')
        .eq('follower_id', userId);
    return rows.length;
  }

  Future<int> countFollowers(String userId) async {
    final rows = await supabase
        .from('follows')
        .select('follower_id')
        .eq('follow_id', userId);
    return rows.length;
  }

  Future<bool> isFollowing(String userId) async {
    final currentId = currentUserId;
    if (currentId == null || currentId == userId) return false;
    final row = await supabase
        .from('follows')
        .select('follower_id')
        .eq('follower_id', currentId)
        .eq('follow_id', userId)
        .maybeSingle();
    return row != null;
  }

  Future<bool> toggleFollow(String userId) async {
    final currentId = currentUserId;
    if (currentId == null) throw StateError('No hay sesión iniciada');
    if (currentId == userId) return false;
    final exists = await isFollowing(userId);
    if (exists) {
      await supabase
          .from('follows')
          .delete()
          .eq('follower_id', currentId)
          .eq('follow_id', userId);
      return false;
    }
    await supabase.from('follows').insert({
      'follower_id': currentId,
      'follow_id': userId,
    });
    return true;
  }

  Future<bool> toggleLike(String postId) async {
    final currentId = currentUserId;
    if (currentId == null) throw StateError('No hay sesión iniciada');
    final existing = await supabase
        .from('likes')
        .select('user_id')
        .eq('post_id', postId)
        .eq('user_id', currentId)
        .maybeSingle();
    if (existing != null) {
      await supabase
          .from('likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', currentId);
      return false;
    }
    await supabase.from('likes').insert({
      'post_id': postId,
      'user_id': currentId,
    });
    return true;
  }

  Future<List<Map<String, dynamic>>> fetchUsersWhoLiked(String postId) async {
    final rows = await supabase
        .from('likes')
        .select('user_id')
        .eq('post_id', postId);
    return _usersForIds(rows.map((row) => row['user_id'] as String).toList());
  }

  Future<List<String>> likedPostIds(String userId) async {
    final rows = await supabase
        .from('likes')
        .select('post_id')
        .eq('user_id', userId);
    return rows.map((row) => row['post_id'] as String).toList();
  }

  Future<int> countLikes(String postId) async {
    final rows = await supabase
        .from('likes')
        .select('user_id')
        .eq('post_id', postId);
    return rows.length;
  }

  Future<Map<String, int>> countComments(List<String> postIds) async {
    if (postIds.isEmpty) return {};
    final rows = await supabase
        .from('posts')
        .select('asoc_post_id')
        .inFilter('asoc_post_id', postIds);
    final counts = <String, int>{};
    for (final row in rows) {
      final parentId = row['asoc_post_id'] as String?;
      if (parentId != null) {
        counts.update(parentId, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  Future<List<Map<String, dynamic>>> fetchComments(String postId) =>
      fetchPosts(parentPostId: postId);

  Future<void> createComment(String postId, String content) async {
    await createCommentWithFiles(postId, content, const []);
  }

  Future<void> createCommentWithFiles(
    String parentPostId,
    String content,
    List<XFile> files,
  ) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    if (content.trim().isEmpty && files.isEmpty) return;
    final commentId = _newId();
    await _insertPost(commentId, userId, content, parentPostId: parentPostId);
    await _uploadPostFiles(commentId, files);
  }

  Future<void> _insertPost(
    String postId,
    String userId,
    String content, {
    required String? parentPostId,
  }) async {
    await supabase.from('posts').insert({
      'post_id': postId,
      'user_id': userId,
      'content': content.trim(),
      'date_publication': DateTime.now().toUtc().toIso8601String(),
      'asoc_post_id': parentPostId,
    });
  }

  /// Cuenta las publicaciones sin incluir relaciones del feed.
  Future<int> countPosts(String userId) async {
    final rows = await supabase
        .from('posts')
        .select('post_id')
        .eq('user_id', userId);
    return rows.length;
  }

  Future<String?> userIdForUsername(String username) async {
    final row = await supabase
        .from('users')
        .select('user_id')
        .eq('username', username)
        .maybeSingle();
    return row?['user_id'] as String?;
  }

  // ---------------------------------------------------------------------------
  // Búsqueda de usuarios (#51)
  // ---------------------------------------------------------------------------

  /// Usuarios cuyo nombre contiene [texto], sin distinguir mayúsculas.
  Future<List<Map<String, dynamic>>> searchUsers(String texto) async {
    // Se quitan los comodines de SQL para que se busque el texto tal cual.
    final limpio = texto.trim().replaceAll(RegExp(r'[%_,()]'), '');
    if (limpio.isEmpty) return [];
    final rows = await supabase
        .from('users')
        .select('user_id,username')
        .ilike('username', '%$limpio%')
        .order('username')
        .limit(30);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  // ---------------------------------------------------------------------------
  // Perfil privado y solicitudes de seguimiento (#52)
  // ---------------------------------------------------------------------------

  /// Pone el perfil del usuario con sesión como privado o público.
  Future<void> setPrivateProfile(bool private) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    await supabase
        .from('profiles')
        .update({'private': private})
        .eq('user_id', userId);
  }

  /// Si el usuario con sesión ya pidió seguir a [targetId].
  Future<bool> hasPendingFollowRequest(String targetId) async {
    final userId = currentUserId;
    if (userId == null || userId == targetId) return false;
    try {
      final row = await supabase
          .from('follow_requests')
          .select('target_id')
          .eq('requester_id', userId)
          .eq('target_id', targetId)
          .maybeSingle();
      return row != null;
    } catch (error) {
      debugPrint('No se pudo consultar la solicitud: $error');
      return false;
    }
  }

  Future<void> sendFollowRequest(String targetId) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    await supabase.from('follow_requests').insert({
      'requester_id': userId,
      'target_id': targetId,
    });
  }

  Future<void> cancelFollowRequest(String targetId) async {
    final userId = currentUserId;
    if (userId == null) return;
    await supabase
        .from('follow_requests')
        .delete()
        .eq('requester_id', userId)
        .eq('target_id', targetId);
  }

  /// Usuarios que pidieron seguir al usuario con sesión, del más reciente
  /// al más antiguo.
  Future<List<Map<String, dynamic>>> incomingFollowRequests() async {
    final userId = currentUserId;
    if (userId == null) return [];
    final rows = await supabase
        .from('follow_requests')
        .select('requester_id')
        .eq('target_id', userId)
        .order('created_at', ascending: false);
    return _usersForIds(
      rows.map((row) => row['requester_id'] as String).toList(),
    );
  }

  /// Acepta la solicitud: [requesterId] pasa a seguir al usuario con sesión.
  Future<void> acceptFollowRequest(String requesterId) async {
    final userId = currentUserId;
    if (userId == null) throw StateError('No hay sesión iniciada');
    await supabase.from('follows').insert({
      'follower_id': requesterId,
      'follow_id': userId,
    });
    await rejectFollowRequest(requesterId);
  }

  /// Rechaza (borra) la solicitud de [requesterId].
  Future<void> rejectFollowRequest(String requesterId) async {
    final userId = currentUserId;
    if (userId == null) return;
    await supabase
        .from('follow_requests')
        .delete()
        .eq('requester_id', requesterId)
        .eq('target_id', userId);
  }

  String _newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}