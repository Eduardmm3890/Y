import 'package:material_ui/material_ui.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/y_colors.dart';
import 'package:video_player/video_player.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/comments_page.dart';
import 'package:y/View/user_list.dart';

/// Tarjeta de post (issue #10). La usan Inicio, Siguiendo y Perfil.
/// Recibe los datos ya listos para mostrar; todavía no tiene funcionalidad.
class PostCard extends StatelessWidget {
  final String nombre;
  final String usuario;
  final Color colorAvatar;
  final String tiempo;
  final String texto;
  final String? imagen;
  final String? respuestaA;
  final Map<String, dynamic>? postOriginalRespuesta;
  final bool showReplyContext;
  final int comentarios;
  final int likes;
  final bool like;
  final VoidCallback? onAutorTap;
  final String? imagenUrlAutor;
  final List<Map<String, String>> medios;
  final String? postId;
  final bool showReplies;
  final bool openDetail;

  const PostCard({
    super.key,
    required this.nombre,
    required this.usuario,
    required this.colorAvatar,
    required this.tiempo,
    required this.texto,
    this.imagen,
    this.respuestaA,
    this.postOriginalRespuesta,
    this.showReplyContext = true,
    required this.comentarios,
    required this.likes,
    required this.like,
    this.onAutorTap,
    this.imagenUrlAutor,
    this.medios = const [],
    this.postId,
    this.showReplies = true,
    this.openDetail = true,
  });

  /// Crea la tarjeta desde un post que ya trae los datos del autor
  /// (ver FeedController).
  factory PostCard.desdeMapa(
    Map<String, dynamic> p, {
    VoidCallback? onAutorTap,
    bool showReplies = true,
    bool showReplyContext = true,
    bool openDetail = true,
  }) {
    return PostCard(
      key: ValueKey(p['postId']),
      postId: p['postId'] as String?,
      showReplies: showReplies,
      showReplyContext: showReplyContext,
      openDetail: openDetail,
      nombre: p['nombre'],
      usuario: p['usuario'],
      colorAvatar: p['color'],
      tiempo: p['tiempo'],
      texto: p['texto'],
      imagen: p['imagen'],
      respuestaA: p['respuestaA'],
      postOriginalRespuesta:
          p['postOriginalRespuesta'] as Map<String, dynamic>?,
      comentarios: p['comentarios'],
      likes: p['likes'],
      like: p['like'],
      onAutorTap: onAutorTap,
      imagenUrlAutor: p['imagenUrlAutor'],
      medios: (p['medias'] as List<dynamic>? ?? [])
          .map((media) => Map<String, String>.from(media as Map))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secundario = YColors.secundario(context);

    return InkWell(
      onTap: !openDetail || postId == null
          ? null
          : () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => CommentsPage(postId: postId!)),
            ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: YColors.divisor(context))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onAutorTap,
              child: Avatar(
                nombre: nombre,
                color: colorAvatar,
                radio: 20,
                imagenUrl: imagenUrlAutor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabecera: nombre, @usuario, tiempo y menú
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onAutorTap,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: nombre,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: YColors.texto(context),
                                  ),
                                ),
                                TextSpan(
                                  text: ' @$usuario · $tiempo',
                                  style: TextStyle(color: secundario),
                                ),
                              ],
                            ),
                            style: const TextStyle(fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Icon(Icons.more_vert, size: 18, color: secundario),
                    ],
                  ),
                  if (showReplyContext && postOriginalRespuesta != null)
                    _ReplyContext(post: postOriginalRespuesta!)
                  else if (showReplyContext && respuestaA != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l10n.enRespuestaA} '),
                            TextSpan(
                              text: '@$respuestaA',
                              style: const TextStyle(color: YColors.azul),
                            ),
                          ],
                        ),
                        style: TextStyle(fontSize: 14, color: secundario),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      texto,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.33,
                        color: YColors.texto(context),
                      ),
                    ),
                  ),
                  if (medios.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _PostMediaCarousel(medios: medios),
                    )
                  else if (imagen != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 320,
                        child: Image.network(imagen!, fit: BoxFit.contain),
                      ),
                    ),
                  const SizedBox(height: 12),
                  // Acciones: comentarios y likes
                  _PostActions(
                    postId: postId,
                    comments: comentarios,
                    likes: likes,
                    liked: like,
                    showReplies: showReplies,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyContext extends StatelessWidget {
  final Map<String, dynamic> post;

  const _ReplyContext({required this.post});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final postId = post['postId'] as String?;
    final username = post['usuario'] as String? ?? '';
    final text = post['texto'] as String? ?? '';
    final imageUrl = post['imagen'] as String?;
    return InkWell(
      onTap: postId == null
          ? null
          : () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => CommentsPage(postId: postId)),
            ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: YColors.divisor(context)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.enRespuestaA} @$username',
              style: const TextStyle(
                color: YColors.azul,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: YColors.texto(context)),
              ),
            ],
            if (imageUrl != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostActions extends StatefulWidget {
  final String? postId;
  final int comments;
  final int likes;
  final bool liked;
  final bool showReplies;

  const _PostActions({
    required this.postId,
    required this.comments,
    required this.likes,
    required this.liked,
    required this.showReplies,
  });

  @override
  State<_PostActions> createState() => _PostActionsState();
}

class _PostActionsState extends State<_PostActions> {
  late bool _liked = widget.liked;
  late int _likes = widget.likes;
  late int _comments = widget.comments;
  bool _busy = false;

  Future<void> _toggleLike() async {
    final postId = widget.postId;
    if (postId == null || _busy) return;
    setState(() => _busy = true);
    try {
      final liked = await DB().toggleLike(postId);
      final count = await DB().countLikes(postId);
      if (mounted) {
        setState(() {
          _liked = liked;
          _likes = count;
        });
      }
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.updateLikeError(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openComments() async {
    final postId = widget.postId;
    if (postId == null) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => CommentsPage(postId: postId)),
    );
    final count = await DB().countComments([postId]);
    if (mounted) setState(() => _comments = count[postId] ?? 0);
  }

  void _openLikers() {
    final postId = widget.postId;
    if (postId == null) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => UserListPage.likes(postId: postId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secondary = YColors.secundario(context);
    return Row(
      children: [
        if (widget.showReplies) ...[
          IconButton(
            onPressed: widget.postId == null ? null : _openComments,
            tooltip: l10n.viewReplies,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.chat_bubble_outline, size: 18, color: secondary),
          ),
          Text('$_comments', style: TextStyle(fontSize: 13, color: secondary)),
          const SizedBox(width: 32),
        ],
        IconButton(
          onPressed: _busy || widget.postId == null ? null : _toggleLike,
          tooltip: _liked ? l10n.unlike : l10n.like,
          visualDensity: VisualDensity.compact,
          icon: Icon(
            _liked ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: _liked ? YColors.rosaLike : secondary,
          ),
        ),
        InkWell(
          onTap: _openLikers,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '$_likes',
              style: TextStyle(
                fontSize: 13,
                color: _liked ? YColors.rosaLike : secondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PostMediaCarousel extends StatefulWidget {
  final List<Map<String, String>> medios;

  const _PostMediaCarousel({required this.medios});

  @override
  State<_PostMediaCarousel> createState() => _PostMediaCarouselState();
}

class _PostMediaCarouselState extends State<_PostMediaCarousel> {
  late final PageController _pageController = PageController();
  var _paginaActual = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 320,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.medios.length,
              onPageChanged: (index) => setState(() => _paginaActual = index),
              itemBuilder: (context, index) {
                final media = widget.medios[index];
                if (media['type'] == 'video') {
                  return ColoredBox(
                    color: Colors.black12,
                    child: Center(child: _VideoPost(url: media['url']!)),
                  );
                }
                return ColoredBox(
                  color: Colors.black12,
                  child: Image.network(
                    media['url']!,
                    width: double.infinity,
                    height: 320,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                );
              },
            ),
            if (widget.medios.length > 1)
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _FlechaCarrusel(
                    icon: Icons.chevron_left,
                    tooltip: l10n.previousFile,
                    onPressed: _paginaActual == 0
                        ? null
                        : () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          ),
                  ),
                ),
              ),
            if (widget.medios.length > 1)
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _FlechaCarrusel(
                    icon: Icons.chevron_right,
                    tooltip: l10n.nextFile,
                    onPressed: _paginaActual == widget.medios.length - 1
                        ? null
                        : () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          ),
                  ),
                ),
              ),
            if (widget.medios.length > 1)
              Positioned(
                right: 12,
                bottom: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Text(
                      l10n.fileCounter(_paginaActual + 1, widget.medios.length),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FlechaCarrusel extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _FlechaCarrusel({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.black45,
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          color: Colors.white,
          disabledColor: Colors.white38,
          icon: Icon(icon),
        ),
      ),
    );
  }
}

class _VideoPost extends StatefulWidget {
  final String url;

  const _VideoPost({required this.url});

  @override
  State<_VideoPost> createState() => _VideoPostState();
}

class _VideoPostState extends State<_VideoPost> {
  late final VideoPlayerController _controller;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller
        .initialize()
        .then((_) {
          if (mounted) setState(() {});
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(child: Icon(Icons.broken_image_outlined));
    }
    if (!_controller.value.isInitialized) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller),
            IconButton.filledTonal(
              onPressed: () => setState(() {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              }),
              icon: Icon(
                _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto de perfil, o las iniciales del nombre si no hay foto.
class Avatar extends StatelessWidget {
  final String nombre;
  final Color color;
  final double radio;

  /// Si existe, se muestra esta foto; si es null, las iniciales.
  final String? imagenUrl;

  const Avatar({
    super.key,
    required this.nombre,
    required this.color,
    required this.radio,
    this.imagenUrl,
  });

  @override
  Widget build(BuildContext context) {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    final iniciales = partes.take(2).map((p) => p[0]).join();
    return CircleAvatar(
      radius: radio,
      backgroundColor: color,
      backgroundImage: imagenUrl == null ? null : NetworkImage(imagenUrl!),
      child: imagenUrl != null
          ? null
          : Text(
              iniciales,
              style: TextStyle(
                color: Colors.white,
                fontSize: radio * 0.8,
                fontWeight: FontWeight.w500,
              ),
            ),
    );
  }
}

/// Imagen de ejemplo del post (un degradado en lugar de una foto real).
class ImagenPost extends StatelessWidget {
  final String tipo;

  const ImagenPost({super.key, required this.tipo});

  @override
  Widget build(BuildContext context) {
    final atardecer = tipo == 'atardecer';
    return Container(
      height: 190,
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YColors.divisor(context)),
        gradient: atardecer
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFB74D),
                  Color(0xFFFF8A65),
                  Color(0xFFF06292),
                  Color(0xFF5C6BC0),
                  Color(0xFF3949AB),
                ],
                stops: [0.0, 0.38, 0.58, 0.59, 1.0],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFC5E1A5),
                  Color(0xFF7CB342),
                  Color(0xFF33691E),
                ],
              ),
      ),
      child: atardecer
          ? Align(
              alignment: const Alignment(0, -0.2),
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xE6FFF3E0),
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
