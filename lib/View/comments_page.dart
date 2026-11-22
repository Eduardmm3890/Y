import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/l10n/app_localizations.dart';

class CommentsPage extends StatefulWidget {
  final String postId;

  const CommentsPage({super.key, required this.postId});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final _controller = FeedController();
  final _text = TextEditingController();
  late Future<List<Map<String, dynamic>>> _comments;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _comments = _controller.comentariosDe(widget.postId);
  }

  Future<void> _send() async {
    final content = _text.text.trim();
    if (content.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await DB().createComment(widget.postId, content);
      _text.clear();
      if (mounted) {
        setState(() => _comments = _controller.comentariosDe(widget.postId));
      }
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.replyError(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        title: Text(l10n.repliesTitle),
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _comments,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(l10n.repliesLoadError));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final comments = snapshot.data!;
                if (comments.isEmpty) {
                  return Center(child: Text(l10n.emptyReplies));
                }
                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) =>
                      _CommentTile(comment: comments[index]),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText: l10n.replyHint,
                        counterText: '',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send, color: YColors.azul),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final Map<String, dynamic> comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    final username =
        comment['usuario'] as String? ??
        AppLocalizations.of(context)!.userFallback;
    return ListTile(
      leading: CircleAvatar(
        child: Text(username.isEmpty ? '?' : username[0].toUpperCase()),
      ),
      title: Text('@$username'),
      subtitle: Text(comment['texto'] as String? ?? ''),
      trailing: _CommentLike(
        postId: comment['postId'] as String,
        liked: comment['like'] as bool? ?? false,
        count: comment['likes'] as int? ?? 0,
      ),
    );
  }
}

class _CommentLike extends StatefulWidget {
  final String postId;
  final bool liked;
  final int count;

  const _CommentLike({
    required this.postId,
    required this.liked,
    required this.count,
  });

  @override
  State<_CommentLike> createState() => _CommentLikeState();
}

class _CommentLikeState extends State<_CommentLike> {
  late bool _liked = widget.liked;
  late int _count = widget.count;
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final liked = await DB().toggleLike(widget.postId);
      final count = await DB().countLikes(widget.postId);
      if (mounted) {
        setState(() {
          _liked = liked;
          _count = count;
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

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: _busy ? null : _toggle,
        visualDensity: VisualDensity.compact,
        icon: Icon(
          _liked ? Icons.favorite : Icons.favorite_border,
          color: _liked ? Colors.pink : YColors.secundario(context),
          size: 19,
        ),
      ),
      Text('$_count'),
    ],
  );
}
