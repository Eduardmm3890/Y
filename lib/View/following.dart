import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/View/home.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

/// Feed Siguiendo (issue #20): posts de las personas que sigues,
/// del más reciente al más antiguo.
class Following extends StatefulWidget {
  const Following({super.key});

  @override
  State<Following> createState() => FollowingState();
}

/// Es pública (sin guion bajo) para que HomePage pueda pedirle
/// que recargue cuando se toca la pestaña Siguiendo.
class FollowingState extends State<Following> {
  final FeedController _controller = FeedController();
  late Future<List<Map<String, dynamic>>> _posts = _controller.postsSiguiendo();

  /// Vuelve a pedir los posts a Supabase.
  Future<void> recargar() async {
    if (!mounted) return;
    setState(() {
      _posts = _controller.postsSiguiendo();
    });
    try {
      await _posts;
    } catch (_) {
      // Si falla, el FutureBuilder ya muestra el error en pantalla.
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
            return Center(child: Text(l10n.errorDesconocido));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data!;
          return RefreshIndicator(
            onRefresh: recargar,
            child: posts.isEmpty
                ? CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(l10n.emptyFollowingFeed)),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: posts.length,
                    itemBuilder: (context, i) => PostCard.desdeMapa(
                      posts[i],
                      onAutorTap: () =>
                          abrirPerfil(context, posts[i]['usuario']),
                    ),
                  ),
          );
        },
      ),
      floatingActionButton: BotonCrearPost(onCreated: recargar),
    );
  }
}
