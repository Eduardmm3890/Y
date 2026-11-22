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
  late Future<List<Map<String, dynamic>>> _posts = _controller.postsSiguiendo();

  Future<void> _recargar() async {
    if (mounted) setState(() => _posts = _controller.postsSiguiendo());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _posts,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('No se pudo cargar el feed.'));
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final posts = snapshot.data!;
          if (posts.isEmpty) {
            return const Center(
              child: Text('Aún no hay publicaciones de las cuentas que sigues.'),
            );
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
