import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import 'bytes_image.dart';
import 'file_drop.dart';
import 'note_preview.dart' show NoteImage;

String formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

IconData fileIcon(String name) => switch (p.extension(name).toLowerCase()) {
  '.pdf' => Icons.picture_as_pdf_outlined,
  '.zip' || '.gz' || '.tar' || '.7z' => Icons.folder_zip_outlined,
  '.mp3' || '.ogg' || '.wav' || '.m4a' || '.flac' => Icons.audio_file_outlined,
  '.mp4' || '.webm' || '.mkv' || '.mov' => Icons.video_file_outlined,
  _ when isImageName(name) => Icons.image_outlined,
  _ => Icons.insert_drive_file_outlined,
};

/// A file in a folder that is not a note, with a thumbnail for images.
class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.notebookId,
    required this.file,
    required this.onTap,
    this.commit = '',
    this.hidden = false,
  });

  final String notebookId;
  final FileInfo file;
  final VoidCallback onTap;

  /// A hidden file, dimmed.
  final bool hidden;

  /// Shows the file as it was at this commit.
  final String commit;

  @override
  Widget build(BuildContext context) {
    final name = p.posix.basename(file.path);
    final tile = ListTile(
      leading: SizedBox.square(
        dimension: 48,
        child: isImageName(name)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _Thumbnail(notebookId: notebookId, path: file.path, commit: commit, icon: fileIcon(name)),
              )
            : Icon(fileIcon(name)),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(formatSize(file.size.toInt())),
      onTap: onTap,
    );
    return hidden ? Opacity(opacity: .6, child: tile) : tile;
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.notebookId, required this.path, required this.commit, required this.icon});

  final String notebookId, path, commit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GetFileResponse>(
      future: NoteImage.fetch(context, notebookId, path, commit: commit),
      builder: (context, snap) {
        if (snap.hasError) NoteImage.forget(notebookId, path, commit: commit);
        final data = snap.data?.data;
        if (data == null) return Icon(icon);
        return BytesImage(
          data,
          mimeType: snap.data!.mimeType,
          fit: BoxFit.cover,
          cacheWidth: 144,
          errorBuilder: (_, _, _) => Icon(icon),
        );
      },
    );
  }
}

/// Shows an image full screen, to zoom into and turn.
Future<void> showImage(BuildContext context, {required String title, required Widget image}) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ImageScreen(title: title, image: image),
    ),
  );
}

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key, required this.title, required this.image, this.actions = const []});

  final String title;
  final Widget image;
  final List<Widget> actions;

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  int _quarterTurns = 0;
  final _zoom = TransformationController();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _turn(int by) => setState(() {
    _quarterTurns = (_quarterTurns + by) % 4;
    _zoom.value = Matrix4.identity();
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(tooltip: 'Turn left', icon: const Icon(Icons.rotate_left), onPressed: () => _turn(3)),
          IconButton(tooltip: 'Turn right', icon: const Icon(Icons.rotate_right), onPressed: () => _turn(1)),
          ...widget.actions,
        ],
      ),
      body: GestureDetector(
        // Double tap zooms in and back out.
        onDoubleTapDown: (d) => setState(() {
          if (_zoom.value.getMaxScaleOnAxis() > 1.01) {
            _zoom.value = Matrix4.identity();
          } else {
            final at = d.localPosition;
            _zoom.value = Matrix4.identity()
              ..translateByDouble(-at.dx * 2, -at.dy * 2, 0, 1)
              ..scaleByDouble(3, 3, 1, 1);
          }
        }),
        onDoubleTap: () {},
        child: InteractiveViewer(
          transformationController: _zoom,
          maxScale: 8,
          child: SizedBox.expand(
            child: Center(
              child: RotatedBox(quarterTurns: _quarterTurns, child: widget.image),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a file of the notebook full screen: images to zoom into, other
/// files with their name and size. It can be deleted from there.
Future<void> showNotebookFile(BuildContext context, String notebookId, FileInfo file) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _FileScreen(notebookId: notebookId, file: file),
    ),
  );
}

class _FileScreen extends StatelessWidget {
  const _FileScreen({required this.notebookId, required this.file});

  final String notebookId;
  final FileInfo file;

  Future<void> _delete(BuildContext context) async {
    final state = AppScope.read(context);
    final name = p.posix.basename(file.path);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete file?'),
        content: Text('“$name” goes to the trash. Notes linking to it keep their links.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await state.api.deleteNote(DeleteNoteRequest(notebookId: notebookId, path: file.path));
      state.changed();
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = p.posix.basename(file.path);
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(fileIcon(name), size: 64, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(file.path, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(formatSize(file.size.toInt()), style: theme.textTheme.bodyMedium),
      ],
    );
    final delete = IconButton(
      tooltip: 'Delete',
      icon: const Icon(Icons.delete_outline),
      onPressed: () => _delete(context),
    );
    if (isImageName(name)) {
      return ImageScreen(
        title: name,
        actions: [delete],
        image: FutureBuilder<GetFileResponse>(
          future: NoteImage.fetch(context, notebookId, file.path),
          builder: (context, snap) {
            if (snap.hasError) {
              NoteImage.forget(notebookId, file.path);
              return Text(errorText(snap.error!));
            }
            final data = snap.data?.data;
            if (data == null) return const CircularProgressIndicator();
            return BytesImage(data, mimeType: snap.data!.mimeType, errorBuilder: (_, _, _) => info);
          },
        ),
      );
    }
    final centered = Center(
      child: Padding(padding: const EdgeInsets.all(24), child: info),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [delete],
      ),
      // Small text files, like .gitignore, show their text.
      body: file.size > _maxText
          ? centered
          : FutureBuilder<GetFileResponse>(
              future: NoteImage.fetch(context, notebookId, file.path),
              builder: (context, snap) {
                final text = snap.data == null ? null : _textOf(snap.data!.data);
                if (text == null) return centered;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(text, style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'monospace')),
                );
              },
            ),
    );
  }

  static const _maxText = 256 * 1024;

  /// The file's text, or null when it is no UTF-8 text.
  static String? _textOf(List<int> data) {
    if (data.contains(0)) return null;
    try {
      return utf8.decode(data);
    } on FormatException {
      return null;
    }
  }
}
