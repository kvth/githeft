import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_colors.dart';

/// The tags of the open notebook: tapping one shows its notes; each can be
/// renamed (merged into another by giving its name), coloured or removed
/// from all notes.
class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  List<Tag>? _tags;
  String? _error;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tags == null && _error == null) _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.listTags(ListTagsRequest(notebookId: state.current!.id));
      if (mounted) setState(() => _tags = res.tags);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  /// Runs a change to the tags, then shows them anew.
  Future<void> _change(Future<String?> Function() change) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final done = await change();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
      state.changed();
    } catch (e) {
      if (mounted) showError(context, e);
    }
    await _load();
    if (mounted) setState(() => _busy = false);
  }

  String _count(int n) => n == 1 ? '1 note' : '$n notes';

  Future<void> _rename(Tag tag) async {
    final state = AppScope.read(context);
    final name = (await promptText(
      context,
      title: 'Rename #${tag.name}',
      label: 'New name',
      action: 'Rename',
      initial: tag.name,
      helper: 'The name of another tag merges the two. Tags below it (${tag.name}/…) move along.',
    ))?.trim().replaceFirst(RegExp('^#'), '');
    if (name == null || name.isEmpty || name == tag.name || !mounted) return;
    final into = _tags?.where((t) => t.name.toLowerCase() == name.toLowerCase() && t != tag).firstOrNull;
    if (into != null) {
      final yes = await confirm(
        context,
        title: 'Merge into #${into.name}?',
        text:
            '${tag.noteCount == 1 ? 'The note' : 'The ${tag.noteCount} notes'} with #${tag.name} '
            '${tag.noteCount == 1 ? 'gets' : 'get'} #${into.name} instead. '
            '#${into.name} already has ${_count(into.noteCount)}.',
        action: 'Merge',
      );
      if (!yes) return;
    }
    await _change(() async {
      final res = await state.api.renameTag(
        RenameTagRequest(notebookId: state.current!.id, tag: tag.name, newName: into?.name ?? name),
        options: state.long,
      );
      final verb = into != null ? 'Merged #${tag.name} into #${into.name}' : 'Renamed #${tag.name} to #$name';
      return '$verb in ${_count(res.paths.length)}';
    });
  }

  Future<void> _color(Tag tag) async {
    final state = AppScope.read(context);
    final color = await pickColor(context, current: tag.color, title: 'Colour of #${tag.name}');
    if (color == null || color == tag.color) return;
    await _change(() async {
      await state.api.setTagColor(SetTagColorRequest(notebookId: state.current!.id, tag: tag.name, color: color));
      return null;
    });
  }

  Future<void> _delete(Tag tag) async {
    final state = AppScope.read(context);
    final yes = await confirm(
      context,
      title: 'Remove #${tag.name}?',
      text:
          'It is taken off ${_count(tag.noteCount)}: out of the front matter, and #${tag.name} in the text '
          'becomes the plain word. The notes stay. Git history keeps the old versions.',
      action: 'Remove',
    );
    if (!yes) return;
    await _change(() async {
      final res = await state.api.deleteTag(
        DeleteTagRequest(notebookId: state.current!.id, tag: tag.name),
        options: state.long,
      );
      return 'Removed #${tag.name} from ${_count(res.paths.length)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tags;
    final readOnly = AppScope.of(context).checkedOut != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tags'),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: _error != null
          ? Center(child: Text(_error!))
          : tags == null
          ? const Center(child: CircularProgressIndicator())
          : tags.isEmpty
          ? const Center(child: Text('No tags. Add them to a note from its menu or as tags: in its front matter.'))
          : ListView(
              children: [
                for (final t in tags)
                  ListTile(
                    leading: TagDot(color: t.color),
                    title: Text(t.name),
                    subtitle: Text(_count(t.noteCount)),
                    onTap: () => Navigator.pop(context, t.name),
                    trailing: readOnly
                        ? null
                        : PopupMenuButton<String>(
                            tooltip: 'Tag actions',
                            enabled: !_busy,
                            onSelected: (a) => switch (a) {
                              'rename' => _rename(t),
                              'color' => _color(t),
                              _ => _delete(t),
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'rename',
                                child: MenuEntry(Icons.drive_file_rename_outline, 'Rename or merge'),
                              ),
                              PopupMenuItem(value: 'color', child: MenuEntry(Icons.palette_outlined, 'Colour')),
                              PopupMenuItem(
                                value: 'delete',
                                child: MenuEntry(Icons.delete_outline, 'Remove from all notes', destructive: true),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
    );
  }
}

/// A tag's colour as a round icon.
class TagDot extends StatelessWidget {
  const TagDot({super.key, this.color = '', this.size = 32});

  final String color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: noteColor(context, color) ?? theme.colorScheme.surfaceContainerHighest,
      ),
      child: Icon(Icons.tag, size: size / 2, color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
