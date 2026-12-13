import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/bytes_image.dart';
import '../widgets/file_drop.dart' show isImageName;
import '../widgets/note_actions.dart';
import '../widgets/note_preview.dart';
import '../widgets/note_views.dart' show formatDate;
import '../widgets/notebook_files.dart';

/// Where the trash is in the notebook.
const _trash = '.trash';

/// The notes and files in the trash: to look at, restore or delete for
/// good.
class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  List<TrashItem> _items = const [];
  final _selected = <String>{};
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.listTrash(ListTrashRequest(notebookId: state.current!.id));
      if (!mounted) return;
      setState(() {
        _items = res.items;
        _selected.retainAll(_items.map((i) => i.path));
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = errorText(e);
        });
      }
    }
  }

  String _name(TrashItem i) => i.note && i.title.isNotEmpty ? i.title : p.posix.basename(i.path);

  String _what(List<TrashItem> items) => items.length == 1 ? '“${_name(items.single)}”' : '${items.length} files';

  Future<void> _restore(List<TrashItem> items) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final res = await state.api.restoreTrash(
        RestoreTrashRequest(notebookId: state.current!.id, paths: [for (final i in items) i.path]),
      );
      state.changed();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            items.length == 1 && res.paths.single != items.single.path
                ? 'Restored ${_what(items)} as ${res.paths.single}'
                : 'Restored ${_what(items)}',
          ),
        ),
      );
      setState(() => _selected.clear());
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    await _load();
  }

  Future<void> _delete(List<TrashItem> items, {bool all = false}) async {
    final yes = await confirm(
      context,
      title: all ? 'Empty the trash?' : 'Delete for good?',
      text:
          '${all ? 'Everything in the trash' : _what(items)} is deleted here and, after the next sync, everywhere. '
          'Only the notebook’s history still has ${all || items.length > 1 ? 'them' : 'it'}.',
      action: all ? 'Empty trash' : 'Delete',
    );
    if (!yes || !mounted) return;
    final state = AppScope.read(context);
    setState(() => _busy = true);
    try {
      await state.api.deleteTrash(
        DeleteTrashRequest(notebookId: state.current!.id, all: all, paths: [for (final i in items) i.path]),
      );
      setState(() => _selected.clear());
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    await _load();
  }

  Future<void> _open(TrashItem item) async {
    final action = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => _TrashItemScreen(item: item, title: _name(item)),
      ),
    );
    if (!mounted) return;
    if (action == 'restore') await _restore([item]);
    if (action == 'delete') await _delete([item]);
  }

  void _toggle(TrashItem item) => setState(() {
    if (!_selected.remove(item.path)) _selected.add(item.path);
  });

  @override
  Widget build(BuildContext context) {
    final selected = _items.where((i) => _selected.contains(i.path)).toList();
    final readOnly = AppScope.of(context).checkedOut != null;
    return PopScope(
      canPop: _selected.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: selected.isNotEmpty
            ? AppBar(
                leading: IconButton(
                  tooltip: 'Clear selection',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(_selected.clear),
                ),
                title: Text('${selected.length} selected'),
                actions: [
                  IconButton(
                    tooltip: 'Select all',
                    icon: const Icon(Icons.select_all),
                    onPressed: () => setState(() => _selected.addAll(_items.map((i) => i.path))),
                  ),
                  IconButton(
                    tooltip: 'Restore',
                    icon: const Icon(Icons.restore_from_trash_outlined),
                    onPressed: _busy ? null : () => _restore(selected),
                  ),
                  IconButton(
                    tooltip: 'Delete for good',
                    icon: const Icon(Icons.delete_forever_outlined),
                    onPressed: _busy ? null : () => _delete(selected),
                  ),
                ],
              )
            : AppBar(
                title: const Text('Trash'),
                actions: [
                  if (_items.isNotEmpty && !readOnly)
                    TextButton.icon(
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Empty trash'),
                      onPressed: _busy ? null : () => _delete(_items, all: true),
                    ),
                ],
                bottom: _busy
                    ? const PreferredSize(
                        preferredSize: Size.fromHeight(3),
                        child: LinearProgressIndicator(minHeight: 3),
                      )
                    : null,
              ),
        body: _body(readOnly),
      ),
    );
  }

  Widget _body(bool readOnly) {
    final theme = Theme.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'The trash is empty. Deleted notes and files stay here until you delete them for good.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }
    final id = AppScope.read(context).current!.id;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final name = p.posix.basename(item.path);
          final selected = _selected.contains(item.path);
          final where = p.posix.dirname(item.path);
          return ListTile(
            selected: selected,
            leading: SizedBox.square(
              dimension: 48,
              child: selected
                  ? const Icon(Icons.check_circle)
                  : isImageName(name)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: NoteImage(
                        notebookId: id,
                        folder: '',
                        uri: Uri(path: '$_trash/${item.path}'),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(item.note ? Icons.description_outlined : fileIcon(name)),
            ),
            title: Text(_name(item), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [
                if (item.note && item.excerpt.isNotEmpty) item.excerpt,
                '${where == '.' ? '' : '$where/'}$name · deleted ${formatDate(item.deleted.toInt())}'
                    '${item.note ? '' : ' · ${formatSize(item.size.toInt())}'}',
              ].join('\n'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: readOnly
                ? null
                : PopupMenuButton<String>(
                    onSelected: (a) => a == 'restore' ? _restore([item]) : _delete([item]),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'restore', child: Text('Restore')),
                      PopupMenuItem(value: 'delete', child: Text('Delete for good')),
                    ],
                  ),
            onTap: _selected.isEmpty ? () => _open(item) : () => _toggle(item),
            onLongPress: readOnly ? null : () => _toggle(item),
          );
        },
      ),
    );
  }
}

/// A note or file in the trash, read only, with the ways out.
class _TrashItemScreen extends StatelessWidget {
  const _TrashItemScreen({required this.item, required this.title});

  final TrashItem item;
  final String title;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final id = state.current!.id;
    final path = '$_trash/${item.path}';
    final name = p.posix.basename(item.path);
    final readOnly = state.checkedOut != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (!readOnly) ...[
            IconButton(
              tooltip: 'Restore',
              icon: const Icon(Icons.restore_from_trash_outlined),
              onPressed: () => Navigator.pop(context, 'restore'),
            ),
            IconButton(
              tooltip: 'Delete for good',
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ],
      ),
      body: FutureBuilder<GetFileResponse>(
        future: NoteImage.fetch(context, id, path),
        builder: (context, snap) {
          if (snap.hasError) {
            NoteImage.forget(id, path);
            return Center(child: Text(errorText(snap.error!)));
          }
          final data = snap.data?.data;
          if (data == null) return const Center(child: CircularProgressIndicator());
          if (isImageName(name)) {
            return InteractiveViewer(
              child: Center(child: BytesImage(data, mimeType: snap.data!.mimeType)),
            );
          }
          if (item.note) {
            final dir = p.posix.dirname(path);
            return NotePreview(
              notebookId: id,
              folder: dir == '.' ? '' : dir,
              text: utf8.decode(data, allowMalformed: true),
              backlinks: const [],
              onOpenLink: (_) {},
              onOpenNote: (_) {},
            );
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(fileIcon(name), size: 64),
                const SizedBox(height: 12),
                Text(item.path),
                Text(formatSize(item.size.toInt())),
              ],
            ),
          );
        },
      ),
    );
  }
}
