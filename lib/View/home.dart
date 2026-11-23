import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/profile.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/View/create_post.dart';

/// Feed Inicio (issue #21): posts recomendados.
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  final FeedController _controller = FeedController();

  late Future<List<Map<String, dynamic>>> _posts = _controller.cargarPosts(
    publicOnly: true,
    rootPostsOnly: true,
  );

  Future<void> _recargar() async {
    if (mounted) {
      setState(
        () => _posts = _controller.cargarPosts(
          publicOnly: true,
          rootPostsOnly: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _posts,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(l10n.feedLoadError(snapshot.error.toString())),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data!;
          if (posts.isEmpty) {
            return Center(child: Text(l10n.emptyHomeFeed));
          }
          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView.builder(
              itemCount: posts.length,
              itemBuilder: (context, i) => PostCard.desdeMapa(
                posts[i],
                onAutorTap: () => abrirPerfil(context, posts[i]['usuario']),
              ),
            ),
          );
        },
      ),
      floatingActionButton: BotonCrearPost(onCreated: _recargar),
    );
  }
}

/// Botón + para crear un post (la pantalla Crear post es el issue #8).
class BotonCrearPost extends StatelessWidget {
  final Future<void> Function()? onCreated;
  const BotonCrearPost({super.key, this.onCreated});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () async {
        final created = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const CreatePost()),
        );
        if (created == true) await onCreated?.call();
      },
      tooltip: AppLocalizations.of(context)!.crearPost,
      backgroundColor: YColors.azul,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add),
    );
  }
}

/// Abre el perfil del autor de un post.
void abrirPerfil(BuildContext context, String usuario) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => Profile(usuario: usuario)),
  );
}
