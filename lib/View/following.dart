import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/View/home.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/y_colors.dart';

/// Feed Siguiendo (issue #20): posts de las personas que sigues,
/// del más reciente al más antiguo.
class Following extends StatefulWidget {
  const Following({super.key});

  @override
  State<Following> createState() => _Following();
}

class _Following extends State<Following> {
  final FeedController _controller = FeedController();

  @override
  Widget build(BuildContext context) {
    final posts = _controller.postsSiguiendo();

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
