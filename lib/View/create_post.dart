import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:y/Model/db.dart';
import 'package:y/View/y_colors.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final _text = TextEditingController();
  final _picker = ImagePicker();
  final _files = <XFile>[];
  bool _saving = false;

  Future<void> _pickFiles() async {
    try {
      final picked = await _picker.pickMultipleMedia();
      if (picked.isNotEmpty && mounted) {
        setState(() => _files.addAll(picked));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudieron seleccionar los archivos. $error')),
      );
    }
  }

  void _reordenar(int oldIndex, int newIndex) {
    setState(() {
      final file = _files.removeAt(oldIndex);
      _files.insert(newIndex, file);
    });
  }

  Future<void> _publish() async {
    if (_text.text.trim().isEmpty && _files.isEmpty) return;
    setState(() => _saving = true);
    try {
      await DB().createPost(_text.text, _files);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo publicar. ${error.toString()}')),
      );
    }
  }

  bool _esVideo(XFile file) {
    final type = file.mimeType?.toLowerCase() ?? '';
    return type.startsWith('video/') ||
        const {'.mp4', '.m4v', '.mov', '.webm', '.mkv', '.avi'}
            .any(file.name.toLowerCase().endsWith);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: YColors.fondo(context),
        appBar: AppBar(
          backgroundColor: YColors.fondo(context),
          foregroundColor: YColors.texto(context),
          title: const Text('Crear post'),
          actions: [
            TextButton(
              onPressed: _saving ? null : _publish,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(),
                    )
                  : const Text('Publicar'),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _text,
                autofocus: true,
                maxLines: null,
                minLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: '¿Qué está pasando?',
                  border: InputBorder.none,
                ),
              ),
            ),
            Expanded(
              child: _files.isEmpty
                  ? const Center(child: Text('Agrega imágenes, GIF o videos.'))
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _files.length,
                      onReorderItem: _reordenar,
                      itemBuilder: (context, index) {
                        final file = _files[index];
                        return Card(
                          key: ValueKey(file.path),
                          color: YColors.fondo(context),
                          child: Row(
                            children: [
                              Expanded(
                                child: _esVideo(file)
                                    ? SizedBox(
                                        height: 100,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.videocam_outlined),
                                            const SizedBox(width: 8),
                                            Flexible(child: Text(file.name)),
                                          ],
                                        ),
                                      )
                                    : FutureBuilder<Uint8List>(
                                        future: file.readAsBytes(),
                                        builder: (context, snapshot) => snapshot.hasData
                                            ? ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: Image.memory(
                                                  snapshot.data!,
                                                  height: 180,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                              )
                                            : const SizedBox(
                                                height: 100,
                                                child: Center(
                                                  child: CircularProgressIndicator(),
                                                ),
                                              ),
                                      ),
                              ),
                              IconButton(
                                tooltip: 'Quitar archivo',
                                onPressed: _saving
                                    ? null
                                    : () => setState(() => _files.removeAt(index)),
                                icon: const Icon(Icons.close),
                              ),
                              const Icon(Icons.drag_handle),
                              const SizedBox(width: 8),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _saving ? null : _pickFiles,
                  tooltip: 'Agregar imágenes, GIF o videos',
                  icon: const Icon(Icons.attach_file, color: YColors.azul),
                ),
              ),
            ),
          ],
        ),
      );
}
