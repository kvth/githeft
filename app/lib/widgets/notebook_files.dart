import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfTextSearcher, PdfViewerController;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../screens/text_file_screen.dart';
import '../state.dart';
import 'audio_player.dart';
import 'bytes_image.dart';
import 'file_view.dart';
import 'menu_entry.dart';
import 'note_actions.dart';
import 'note_preview.dart' show NoteImage;

String formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

IconData fileIcon(String name) => switch (p.extension(name).toLowerCase()) {
  '.zip' || '.gz' || '.tar' || '.7z' => Icons.folder_zip_outlined,
  '.mp3' || '.ogg' || '.wav' || '.m4a' || '.flac' || '.3gp' || '.amr' => Icons.audio_file_outlined,
  '.mp4' || '.webm' || '.mkv' || '.mov' => Icons.video_file_outlined,
  _ => switch (fileKindOf(name)) {
    FileKind.image => Icons.image_outlined,
    FileKind.pdf => Icons.picture_as_pdf_outlined,
    FileKind.audio => Icons.audio_file_outlined,
    FileKind.table => Icons.table_chart_outlined,
    FileKind.text when isCodeName(name) => Icons.code,
    FileKind.text => Icons.article_outlined,
    FileKind.other => Icons.insert_drive_file_outlined,
  },
};

/// PDFs larger than this get no thumbnail: the whole file would be loaded
/// for it.
const _maxPdfThumbnail = 10 << 20;

/// A file in a folder that is not a note, with a thumbnail for images and
/// PDFs.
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
    final kind = fileKindOf(name);
    final thumbnail = kind == FileKind.image || kind == FileKind.pdf && file.size.toInt() <= _maxPdfThumbnail;
    final tile = ListTile(
      leading: SizedBox.square(
        dimension: 48,
        child: thumbnail
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _Thumbnail(notebookId: notebookId, path: file.path, commit: commit, icon: fileIcon(name)),
              )
            : Icon(fileIcon(name)),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [formatSize(file.size.toInt()), if (file.ignored) 'ignored by git, not synced'].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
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
        if (fileKindOf(path) == FileKind.pdf) {
          return PdfThumbnail(
            data: data is Uint8List ? data : Uint8List.fromList(data),
            name: '$notebookId@$commit/$path',
            placeholder: Icon(icon),
          );
        }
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

/// Shows a file of the notebook that is no note full screen: images to
/// zoom into, PDFs, text and code to edit (CSV also as a table), anything
/// else with its name and size, to open in another app.
Future<void> showNotebookFile(BuildContext context, String notebookId, String path) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _FileScreen(notebookId: notebookId, path: path),
    ),
  );
}

/// Text files larger than this open read only: the editor would lag.
const _maxEditable = 1 << 20;

class _FileScreen extends StatefulWidget {
  const _FileScreen({required this.notebookId, required this.path});

  final String notebookId, path;

  @override
  State<_FileScreen> createState() => _FileScreenState();
}

class _FileScreenState extends State<_FileScreen> {
  GetFileResponse? _file;
  String? _error;

  String get _name => p.posix.basename(widget.path);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_file == null && _error == null) _load();
  }

  Future<void> _load() async {
    try {
      final file = await AppScope.read(
        context,
      ).api.getFile(GetFileRequest(notebookId: widget.notebookId, path: widget.path, editor: true));
      if (mounted) setState(() => _file = file);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    if (file == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
        ),
      );
    }
    final data = Uint8List.fromList(file.data);
    final menu = FileMenuButton(
      notebookId: widget.notebookId,
      path: widget.path,
      mimeType: file.mimeType,
      data: () async => data,
      onDeleted: () => Navigator.pop(context),
    );
    final kind = fileKindOfData(_name, data, file.mimeType);
    final text = kind == FileKind.text || kind == FileKind.table ? TextContent.decode(data) : null;
    if (text != null && data.length <= _maxEditable && AppScope.of(context).checkedOut == null) {
      return TextFileScreen(notebookId: widget.notebookId, path: widget.path, file: file, content: text);
    }
    if (kind == FileKind.image) {
      return ImageScreen(
        title: _name,
        actions: [menu],
        image: BytesImage(
          data,
          mimeType: file.mimeType,
          errorBuilder: (_, _, _) => _OtherFile(name: _name, data: data, mimeType: file.mimeType, path: widget.path),
        ),
      );
    }
    if (kind == FileKind.pdf) return _PdfScreen(name: _name, data: data, menu: menu);
    if (kind == FileKind.audio) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_name, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [menu],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AudioPlayerView(notebookId: widget.notebookId, path: widget.path, data: data),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [menu],
      ),
      body: kind == FileKind.other
          ? _OtherFile(name: _name, data: data, mimeType: file.mimeType, path: widget.path)
          : FileContentView(name: _name, data: data, mimeType: file.mimeType),
    );
  }
}

/// A PDF full screen, with find.
class _PdfScreen extends StatefulWidget {
  const _PdfScreen({required this.name, required this.data, required this.menu});

  final String name;
  final Uint8List data;
  final Widget menu;

  @override
  State<_PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<_PdfScreen> {
  final _controller = PdfViewerController();

  /// Made once the document is shown; it needs it.
  PdfTextSearcher? _searcher;
  final _find = TextEditingController();
  final _findFocus = FocusNode();
  bool _finding = false;

  @override
  void dispose() {
    _searcher
      ?..removeListener(_searched)
      ..dispose();
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  void _searched() {
    if (mounted) setState(() {});
  }

  void _openFind() {
    setState(() => _finding = true);
    _find.selection = TextSelection(baseOffset: 0, extentOffset: _find.text.length);
    _findFocus.requestFocus();
  }

  /// Goes to the next or previous match; the searcher does not tell.
  Future<void> _step(int by) async {
    final searcher = _searcher;
    if (searcher == null) return;
    await (by > 0 ? searcher.goToNextMatch() : searcher.goToPrevMatch());
    if (mounted) setState(() {});
  }

  void _closeFind() {
    _searcher?.resetTextSearch();
    setState(() => _finding = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final searcher = _searcher;
    final matches = searcher?.matches.length ?? 0;
    final status = _find.text.isEmpty
        ? ''
        : searcher == null || searcher.isSearching
        ? 'Finding…'
        : matches == 0
        ? 'No matches'
        : '${(searcher.currentIndex ?? 0) + 1} of $matches';
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _openFind,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_finding) _closeFind();
        },
      },
      // Takes the keys until something below wants them.
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(tooltip: 'Find (Ctrl+F)', icon: const Icon(Icons.search), onPressed: _openFind),
              widget.menu,
            ],
          ),
          body: Column(
            children: [
              if (_finding)
                Material(
                  color: theme.colorScheme.surfaceContainer,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _find,
                            focusNode: _findFocus,
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(hintText: 'Find in PDF', border: InputBorder.none),
                            onChanged: (q) => searcher?.startTextSearch(q),
                            onSubmitted: (_) {
                              _step(1);
                              _findFocus.requestFocus();
                            },
                          ),
                        ),
                        Text(status, style: theme.textTheme.bodySmall),
                        IconButton(
                          tooltip: 'Previous',
                          icon: const Icon(Icons.keyboard_arrow_up),
                          onPressed: matches == 0 ? null : () => _step(-1),
                        ),
                        IconButton(
                          tooltip: 'Next',
                          icon: const Icon(Icons.keyboard_arrow_down),
                          onPressed: matches == 0 ? null : () => _step(1),
                        ),
                        IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: _closeFind),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: PdfView(
                  data: widget.data,
                  name: widget.name,
                  controller: _controller,
                  searcher: searcher,
                  onReady: () {
                    if (_searcher == null) {
                      setState(() => _searcher = PdfTextSearcher(_controller)..addListener(_searched));
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A file the app cannot show, with what can be done with it instead.
class _OtherFile extends StatelessWidget {
  const _OtherFile({required this.name, required this.data, required this.mimeType, required this.path});

  final String name, mimeType, path;
  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    final notebookId = AppScope.read(context).current!.id;
    return FileInfoView(
      name: name,
      size: data.length,
      children: [
        const SizedBox(height: 24),
        FilledButton.icon(
          icon: Icon(Device.openFileDownloads(mimeType) ? Icons.download : Icons.open_in_new),
          label: Text(Device.openFileLabel(mimeType)),
          onPressed: () => openNotebookFile(context, notebookId, path, data, mimeType),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            if (Device.canShareFiles)
              OutlinedButton.icon(
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share'),
                onPressed: () => shareNotebookFile(context, path, data, mimeType),
              ),
            if (!Device.openFileDownloads(mimeType))
              OutlinedButton.icon(
                icon: const Icon(Icons.save_alt),
                label: const Text('Save a copy'),
                onPressed: () => saveNotebookFileCopy(context, path, data, mimeType),
              ),
          ],
        ),
      ],
    );
  }
}

/// Opens a file of the notebook in another app (Device.openFile): on Linux
/// the file itself, so edits there land in the notebook.
Future<void> openNotebookFile(
  BuildContext context,
  String notebookId,
  String path,
  Uint8List data,
  String mimeType,
) async {
  final nb = AppScope.read(context).notebooks.where((n) => n.id == notebookId).firstOrNull;
  try {
    final opened = await Device.openFile(
      name: p.posix.basename(path),
      data: data,
      mimeType: mimeType,
      path: nb == null || nb.path.isEmpty ? null : p.joinAll([nb.path, ...p.posix.split(path)]),
    );
    if (!opened && context.mounted) showError(context, 'No app here opens ${p.posix.basename(path)}');
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

Future<void> shareNotebookFile(BuildContext context, String path, Uint8List data, String mimeType) async {
  try {
    if (!await Device.shareFile(name: p.posix.basename(path), data: data, mimeType: mimeType) && context.mounted) {
      showError(context, 'Files cannot be shared from here');
    }
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

/// Saves a copy of the file where the user picks, outside the notebook.
Future<void> saveNotebookFileCopy(BuildContext context, String path, Uint8List data, String mimeType) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Save a copy',
      fileName: p.posix.basename(path),
      bytes: data,
      mimeType: mimeType.isEmpty ? 'application/octet-stream' : mimeType,
    );
    if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Copy saved')));
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

/// The menu of a file of the notebook: open it in another app, share it,
/// save a copy and delete it, after [items] of the screen's own, which go
/// to [onSelected].
class FileMenuButton extends StatelessWidget {
  const FileMenuButton({
    super.key,
    required this.notebookId,
    required this.path,
    required this.mimeType,
    required this.data,
    this.items = const [],
    this.onSelected,
    this.onDeleted,
  });

  final String notebookId, path, mimeType;

  /// The file as stored, or null when it cannot be had (saving failed).
  final Future<Uint8List?> Function() data;
  final List<PopupMenuEntry<String>> items;
  final ValueChanged<String>? onSelected;

  /// After the file went to the trash; no deleting without it.
  final VoidCallback? onDeleted;

  Future<void> _delete(BuildContext context) async {
    final state = AppScope.read(context);
    final name = p.posix.basename(path);
    final yes = await confirm(
      context,
      title: 'Delete file?',
      text: '“$name” goes to the trash. Notes linking to it keep their links.',
      action: 'Delete',
    );
    if (!yes || !context.mounted) return;
    try {
      await state.api.deleteNote(DeleteNoteRequest(notebookId: notebookId, path: path));
      state.changed();
      onDeleted?.call();
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (v) async {
        Future<Uint8List?> load() async {
          final bytes = await data();
          return context.mounted ? bytes : null;
        }

        switch (v) {
          case 'open':
            if (await load() case final bytes?) {
              if (context.mounted) await openNotebookFile(context, notebookId, path, bytes, mimeType);
            }
          case 'share':
            if (await load() case final bytes?) {
              if (context.mounted) await shareNotebookFile(context, path, bytes, mimeType);
            }
          case 'copy':
            if (await load() case final bytes?) {
              if (context.mounted) await saveNotebookFileCopy(context, path, bytes, mimeType);
            }
          case 'delete':
            await _delete(context);
          default:
            onSelected?.call(v);
        }
      },
      itemBuilder: (context) => [
        ...items,
        if (items.isNotEmpty) const PopupMenuDivider(),
        PopupMenuItem(value: 'open', child: MenuEntry(Icons.open_in_new, Device.openFileLabel(mimeType))),
        if (Device.canShareFiles) const PopupMenuItem(value: 'share', child: MenuEntry(Icons.share_outlined, 'Share')),
        if (!Device.openFileDownloads(mimeType))
          const PopupMenuItem(value: 'copy', child: MenuEntry(Icons.download_outlined, 'Save a copy')),
        if (onDeleted != null && AppScope.read(context).checkedOut == null)
          const PopupMenuItem(value: 'delete', child: MenuEntry(Icons.delete_outline, 'Delete', destructive: true)),
      ],
    );
  }
}
