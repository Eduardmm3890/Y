import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/profile.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

enum UserListKind { followers, following, likes }

class UserListPage extends StatefulWidget {
  final UserListKind kind;
  final String id;

  const UserListPage._({required this.kind, required this.id});

  factory UserListPage.followers({required String userId}) =>
      UserListPage._(kind: UserListKind.followers, id: userId);

  factory UserListPage.following({required String userId}) =>
      UserListPage._(kind: UserListKind.following, id: userId);

  factory UserListPage.likes({required String postId}) =>
      UserListPage._(kind: UserListKind.likes, id: postId);

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<Map<String, dynamic>>> _users;
  final Map<String, Future<String?>> _avatarUrls = {};

  @override
  void initState() {
    super.initState();
    _users = _load();
  }

  Future<List<Map<String, dynamic>>> _load() {
    final db = DB();
    return switch (widget.kind) {
      UserListKind.followers => db.fetchFollowerUsers(widget.id),
      UserListKind.following => db.fetchFollowingUsers(widget.id),
      UserListKind.likes => db.fetchUsersWhoLiked(widget.id),
    };
  }

  Future<String?> _avatarUrl(String userId) => _avatarUrls.putIfAbsent(
    userId,
    () => DB().profileImageUrlForUser(userId),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (widget.kind) {
      UserListKind.followers => l10n.followersTitle,
      UserListKind.following => l10n.followingTitle,
      UserListKind.likes => l10n.likesTitle,
    };
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _users,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.listLoadError));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          if (users.isEmpty) {
            return Center(child: Text(l10n.emptyList));
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final username = user['username'] as String? ?? l10n.userFallback;
              final userId = user['user_id'] as String;
              final initials = username.isEmpty
                  ? '?'
                  : username[0].toUpperCase();
              return ListTile(
                leading: FutureBuilder<String?>(
                  future: _avatarUrl(userId),
                  builder: (context, snapshot) {
                    final imageUrl = snapshot.data;
                    return CircleAvatar(
                      child: ClipOval(
                        child: SizedBox.square(
                          dimension: 40,
                          child: imageUrl == null
                              ? Center(child: Text(initials))
                              : Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint(
                                      'Error cargando avatar de $username: $error',
                                    );
                                    return Center(child: Text(initials));
                                  },
                                ),
                        ),
                      ),
                    );
                  },
                ),
                title: Text(username),
                subtitle: Text('@$username'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Profile(usuario: username)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
