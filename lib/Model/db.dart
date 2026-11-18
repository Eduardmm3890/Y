import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:y/Model/user.dart';
import 'package:y/Model/profile.dart';
import 'package:y/Model/media.dart';
import 'package:image_picker/image_picker.dart';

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
  /// Se guarda el archivo en la carpeta 'profile picture'
  Future<void> uploadProfilePicture(XFile file, String filename) async {
    final bytes = await file.readAsBytes();
    String path = 'profile picture/$filename';
    await supabase.storage.from('media').uploadBinary(path, bytes);

    int size = await file.length();

    await supabase.from('media').insert({
      'path': path,
      'bucket': 'media',
      'file_name': filename,
      'byte_size': size,
    });
  }

  /// Subir imagen de la foto de perfil al bucket 'media'.
  /// Se guarda el archivo en la carpeta 'profile picture'
  Future<void> uploadProfileBanner(XFile file, String filename) async {
    final bytes = await file.readAsBytes();
    String path = 'profile banner/$filename';
    await supabase.storage.from('media').uploadBinary(path, bytes);

    int size = await file.length();

    await supabase.from('media').insert({
      'path': path,
      'bucket': 'media',
      'file_name': filename,
      'byte_size': size,
    });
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
  Future<Media?> findMedia(String mediaId) async{
    final data = await supabase
        .from('media')
        .select()
        .eq('media_id', mediaId)
        .maybeSingle();
    
    if (data == null) return null;
    return Media.fromMap(data);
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
}
