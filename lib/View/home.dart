import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/profile.dart';
import 'package:y/View/y_colors.dart';

/// Feed Inicio (issue #21): posts recomendados.
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  final FeedController _controller = FeedController();

  @override
  Widget build(BuildContext context) {
    final posts = _controller.postsInicio();

    return Scaffold(
      backgroundColor: YColors.fondo(context),
      body: ListView.builder(
        itemCount: posts.length,
        itemBuilder: (context, i) => PostCard.desdeMapa(
          posts[i],
          onAutorTap: () => abrirPerfil(context, posts[i]['usuario']),
        ),
      ),
      floatingActionButton: const BotonCrearPost(),
    );
  }
}

/// Botón + para crear un post (la pantalla Crear post es el issue #8).
class BotonCrearPost extends StatelessWidget {
  const BotonCrearPost({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {},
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
