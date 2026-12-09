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

IconData _fileIcon(String name) => switch (p.extension(name).toLowerCase()) {
  '.pdf' => Icons.picture_as_pdf_outlined,
  '.zip' || '.gz' || '.tar' || '.7z' => Icons.folder_zip_outlined,
  '.mp3' || '.ogg' || '.wav' || '.m4a' || '.flac' => Icons.audio_file_outlined,
  '.mp4' || '.webm' || '.mkv' || '.mov' => Icons.video_file_outlined,
  _ when isImageName(name) => Icons.image_outlined,
  _ => Icons.insert_drive_file_outlined,
};

/// A file in a folder that is not a note, with a thumbnail for images.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.notebookId, required this.file, required this.onTap});

  final String notebookId;
  final FileInfo file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = p.posix.basename(file.path);
    return ListTile(
      leading: SizedBox.square(
        dimension: 48,
        child: isImageName(name)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _Thumbnail(notebookId: notebookId, path: file.path, icon: _fileIcon(name)),
              )
            : Icon(_fileIcon(name)),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(formatSize(file.size.toInt())),
      onTap: onTap,
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.notebookId, required this.path, required this.icon});

  final String notebookId, path;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GetFileResponse>(
      future: NoteImage.fetch(context, notebookId, path),
      builder: (context, snap) {
        if (snap.hasError) NoteImage.forget(notebookId, path);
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
        content: Text(
          '“$name” is removed here and, after the next sync, everywhere. Notes linking to it keep their links.',
        ),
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
        Icon(_fileIcon(name), size: 64, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(file.path, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(formatSize(file.size.toInt()), style: theme.textTheme.bodyMedium),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context)),
        ],
      ),
      body: !isImageName(name)
          ? Center(
              child: Padding(padding: const EdgeInsets.all(24), child: info),
            )
          : FutureBuilder<GetFileResponse>(
              future: NoteImage.fetch(context, notebookId, file.path),
              builder: (context, snap) {
                if (snap.hasError) {
                  NoteImage.forget(notebookId, file.path);
                  return Center(child: Text(errorText(snap.error!)));
                }
                final data = snap.data?.data;
                if (data == null) return const Center(child: CircularProgressIndicator());
                return InteractiveViewer(
                  maxScale: 8,
                  child: Center(
                    child: BytesImage(data, mimeType: snap.data!.mimeType, errorBuilder: (_, _, _) => info),
                  ),
                );
              },
            ),
    );
  }
}
