import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/profile.dart';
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
  final _picker = ImagePicker();
  final _files = <XFile>[];
  late Future<_PostThread> _thread;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _thread = _loadThread();
  }

  Future<_PostThread> _loadThread() async {
    final parent = await _controller.cargarPosts(postIds: [widget.postId]);
    final replies = await _controller.comentariosDe(widget.postId);
    return _PostThread(parent: parent, replies: replies);
  }

  Future<void> _pickFiles() async {
    try {
      final picked = await _picker.pickMultipleMedia();
      if (picked.isNotEmpty && mounted) {
        setState(() => _files.addAll(picked));
      }
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pickFilesError(error.toString()))),
      );
    }
  }

  void _reorderFiles(int oldIndex, int newIndex) {
    setState(() {
      final file = _files.removeAt(oldIndex);
      _files.insert(newIndex, file);
    });
  }

  Future<void> _send() async {
    final content = _text.text.trim();
    if ((content.isEmpty && _files.isEmpty) || _sending) return;
    setState(() => _sending = true);
    try {
      await DB().createCommentWithFiles(widget.postId, content, _files);
      _text.clear();
      if (mounted) {
        setState(() {
          _files.clear();
          _thread = _loadThread();
        });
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
        title: Text(l10n.postDetailTitle),
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<_PostThread>(
              future: _thread,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(l10n.repliesLoadError));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final thread = snapshot.data!;
                if (thread.parent.isEmpty) {
                  return Center(child: Text(l10n.errorDesconocido));
                }
                return ListView(
                  children: [
                    _postCard(
                      context,
                      thread.parent.first,
                      showReplies: false,
                      openDetail: false,
                    ),
                    if (thread.replies.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l10n.emptyReplies)),
                      )
                    else
                      ...thread.replies.map(
                        (reply) =>
                            _postCard(context, reply, showReplyContext: false),
                      ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_files.isNotEmpty)
                    SizedBox(
                      height: 48,
                      child: ReorderableListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _files.length,
                        onReorderItem: _reorderFiles,
                        itemBuilder: (context, index) => Padding(
                          key: ValueKey(_files[index].path),
                          padding: const EdgeInsets.only(right: 6),
                          child: Chip(
                            label: Text('${index + 1}. ${_files[index].name}'),
                            onDeleted: _sending
                                ? null
                                : () => setState(() => _files.removeAt(index)),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _sending ? null : _pickFiles,
                        tooltip: l10n.addMedia,
                        icon: const Icon(
                          Icons.attach_file,
                          color: YColors.azul,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          maxLength: 500,
                          decoration: InputDecoration(
                            hintText: l10n.replyHint,
                            counterText: '',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send, color: YColors.azul),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _postCard(
    BuildContext context,
    Map<String, dynamic> post, {
    bool showReplies = true,
    bool showReplyContext = true,
    bool openDetail = true,
  }) => PostCard.desdeMapa(
    post,
    showReplies: showReplies,
    showReplyContext: showReplyContext,
    openDetail: openDetail,
    onAutorTap: () => Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Profile(usuario: post['usuario'] as String),
      ),
    ),
  );
}

class _PostThread {
  final List<Map<String, dynamic>> parent;
  final List<Map<String, dynamic>> replies;

  const _PostThread({required this.parent, required this.replies});
}
