import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;
import '../state.dart';
import '../widgets/file_drop.dart';
import '../widgets/folder_note.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import '../widgets/notebook_files.dart';
import '../widgets/note_preview.dart' show NoteImage;
import '../widgets/note_views.dart';
import '../widgets/sync_button.dart';
import 'app_settings_screen.dart';
import 'branches_screen.dart';
import 'broken_links_screen.dart';
import 'conflict_screen.dart';
import 'editor_screen.dart';
import 'folder_settings_screen.dart';
import 'graph_screen.dart';
import 'history_screen.dart';
import 'markdown_problems_screen.dart';
import 'notebook_settings_screen.dart';
import 'settings_file_screen.dart';
import 'setup_screen.dart';
import 'sync_preview_screen.dart';
import 'tags_screen.dart';
import 'trash_screen.dart';

enum _Mode { all, folder, tag, archive }

/// The notes of the open notebook: all of them, one folder, one tag or the
/// archived ones.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  _Mode _mode = _Mode.all;
  String _folder = '';
  String _tag = '';
  SortOrder _sort = SortOrder.SORT_ORDER_MODIFIED_DESC;
  bool _reverse = false;
  NotesView _view = NotesView.list;

  /// Paths of the selected notes; selecting starts with a long press.
  final _selected = <String>{};
  final _search = TextEditingController();
  bool _searching = false;

  List<NoteSummary> _notes = [];
  Map<String, String> _tagColors = const {};
  List<Folder> _folders = [];
  List<FileInfo> _files = [];

  /// The folder's README or index note, shown above it.
  Note? _folderNote;
  bool _loading = true;
  bool _adding = false;
  String? _error;

  String? _loadedNotebook;
  int _loadedVersion = -1;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final saved = SortOrder.valueOf(p.getInt('sort') ?? 0);
      final reverse = p.getBool('sortReverse') ?? false;
      if (!mounted) return;
      if ((saved != null && saved != SortOrder.SORT_ORDER_UNSPECIFIED) || reverse) {
        setState(() {
          if (saved != null && saved != SortOrder.SORT_ORDER_UNSPECIFIED) _sort = saved;
          _reverse = reverse;
        });
        _reload();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.of(context);
    final id = state.current?.id;
    if (id != _loadedNotebook) {
      _mode = _Mode.all;
      _folder = _tag = '';
      _selected.clear();
      _loadView(id);
    }
    if (state.notice case final notice?) {
      state.notice = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(notice), duration: const Duration(seconds: 8)));
        }
      });
    }
    if (id != _loadedNotebook || state.notesVersion != _loadedVersion) {
      _loadedNotebook = id;
      _loadedVersion = state.notesVersion;
      _reload();
    }
  }

  /// Each notebook remembers its view.
  Future<void> _loadView(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('view.$id');
    final view = NotesView.values.where((v) => v.name == name).firstOrNull ?? NotesView.list;
    if (mounted && id == AppScope.read(context).current?.id) setState(() => _view = view);
  }

  Future<void> _setView(NotesView view) async {
    setState(() => _view = view);
    final id = AppScope.read(context).current?.id;
    (await SharedPreferences.getInstance()).setString('view.$id', view.name);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final state = AppScope.read(context);
    final nb = state.current;
    if (nb == null) return;
    // A hidden folder is left when hidden files are no longer shown.
    if (_mode == _Mode.folder && !state.showHidden && _folder.split('/').any((s) => s.startsWith('.'))) {
      final parts = _folder.split('/');
      _folder = parts.takeWhile((s) => !s.startsWith('.')).join('/');
    }
    final request = ++_request;
    NoteImage.clearCache();
    try {
      final tags = state.api.listTags(ListTagsRequest(notebookId: nb.id));
      final res = await state.api.listNotes(
        ListNotesRequest(
          notebookId: nb.id,
          folder: _mode == _Mode.folder ? _folder : '',
          recursive: _mode != _Mode.folder,
          tag: _mode == _Mode.tag ? _tag : '',
          query: _searching ? _search.text : '',
          sort: _sort,
          reverse: _reverse,
          // The folders show every file; search finds archived notes too.
          archived: _mode == _Mode.archive
              ? ArchiveFilter.ARCHIVE_FILTER_ONLY
              : _mode == _Mode.folder || _searching
              ? ArchiveFilter.ARCHIVE_FILTER_INCLUDE
              : ArchiveFilter.ARCHIVE_FILTER_UNSPECIFIED,
          hidden: _mode == _Mode.folder && state.showHidden,
        ),
      );
      Note? folderNote;
      if (_mode == _Mode.folder && res.folderNote.isNotEmpty) {
        try {
          folderNote = await state.api.getNote(GetNoteRequest(notebookId: nb.id, path: res.folderNote));
        } catch (_) {
          // The folder shows without it.
        }
      }
      final tagColors = {
        for (final t in (await tags).tags)
          if (t.color.isNotEmpty) t.name.toLowerCase(): t.color,
      };
      if (request != _request || !mounted) return;
      setState(() {
        _notes = res.notes;
        _tagColors = tagColors;
        _selected.retainAll(res.notes.map((n) => n.path));
        _folders = _mode == _Mode.folder ? res.folders : [];
        _files = _mode == _Mode.folder ? res.files : [];
        _folderNote = folderNote;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (request != _request || !mounted) return;
      setState(() {
        _loading = false;
        _error = errorText(e);
      });
    }
  }

  void _show(_Mode mode, {String folder = '', String tag = ''}) {
    setState(() {
      _selected.clear();
      _mode = mode;
      _folder = folder;
      _tag = tag;
    });
    _reload();
  }

  /// Opens [note], with [others] in tabs after it, or a new note.
  Future<void> _open(
    NoteSummary? note, {
    NoteType type = NoteType.NOTE_TYPE_MARKDOWN,
    List<String> others = const [],
  }) async {
    final state = AppScope.read(context);
    if (state.checkedOut case final commit? when note != null) {
      // An older version is read only.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FileVersionScreen(path: note.path, commit: commit),
        ),
      );
      return;
    }
    if (note != null && note.conflict) {
      // A conflict copy, or a note with conflict markers: compare first.
      final resolved = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => ConflictScreen(path: note.path)),
      );
      if (resolved == true) state.changed();
      return;
    }
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          notebook: state.current!,
          path: note?.path,
          folder: _mode == _Mode.folder ? _folder : '',
          tags: _mode == _Mode.tag ? [_tag] : const [],
          type: type,
          others: others,
        ),
      ),
    );
    if (changed == true) {
      state.changed();
    } else {
      _reload();
    }
  }

  /// Opens what a link in the note [from] points to, a note of the
  /// notebook.
  Future<void> _openLink(String from, String target) async {
    final state = AppScope.read(context);
    // [[Note#Heading]] opens the note.
    if (target.contains('#') && !target.startsWith('#')) target = target.substring(0, target.indexOf('#'));
    if (target.isEmpty || target.startsWith('#')) return;
    try {
      final res = await state.api.resolveLink(
        ResolveLinkRequest(notebookId: state.current!.id, fromPath: from, target: target),
      );
      if (!mounted) return;
      if (res.path.isEmpty) {
        showError(context, 'No note “${Uri.decodeComponent(target)}”');
        return;
      }
      await _open(NoteSummary(path: res.path));
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// The pen button: a journal entry in the journal and calendar views, a
  /// note elsewhere. Holding it offers all kinds.
  void _new() => _open(
    null,
    type: _view == NotesView.journal || _view == NotesView.calendar
        ? NoteType.NOTE_TYPE_JOURNAL
        : NoteType.NOTE_TYPE_MARKDOWN,
  );

  Future<void> _newMenu() async {
    final type = await showModalBottomSheet<NoteType>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Note'),
              onTap: () => Navigator.pop(context, NoteType.NOTE_TYPE_MARKDOWN),
            ),
            ListTile(
              leading: const Icon(Icons.event_note_outlined),
              title: const Text('Journal entry'),
              subtitle: const Text('Named by date and time, no title needed'),
              onTap: () => Navigator.pop(context, NoteType.NOTE_TYPE_JOURNAL),
            ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: const Text('Checklist'),
              onTap: () => Navigator.pop(context, NoteType.NOTE_TYPE_CHECKLIST),
            ),
          ],
        ),
      ),
    );
    if (type != null) await _open(null, type: type);
  }

  /// Opens the selected notes together, each in a tab; notes with
  /// conflicts are left to open on their own.
  Future<void> _openSelected() async {
    final notes = _selectedNotes;
    final open = notes.where((n) => !n.conflict).toList();
    setState(_selected.clear);
    if (open.length < notes.length) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notes with conflicts open on their own, to compare them.')));
    }
    if (open.isEmpty) return;
    await _open(open.first, others: [for (final n in open.skip(1)) n.path]);
  }

  void _tap(NoteSummary note) => _selected.isEmpty ? _open(note) : _toggle(note);

  void _toggle(NoteSummary note) => setState(() {
    if (!_selected.remove(note.path)) _selected.add(note.path);
  });

  List<NoteSummary> get _selectedNotes => _notes.where((n) => _selected.contains(n.path)).toList();

  Future<void> _selectionAction(String action) async {
    final state = AppScope.read(context);
    final notes = _selectedNotes;
    if (notes.isEmpty) return;
    switch (action) {
      case 'all':
        setState(() => _selected.addAll(_notes.map((n) => n.path)));
      case 'pin':
        final pin = notes.any((n) => !n.pinned);
        try {
          for (final n in notes.where((n) => n.pinned != pin)) {
            await state.api.updateNoteMeta(
              UpdateNoteMetaRequest(notebookId: state.current!.id, path: n.path, pinned: pin),
            );
          }
        } catch (e) {
          if (mounted) showError(context, e);
        }
        setState(_selected.clear);
        state.changed();
      case 'move':
        if (await moveNotes(context, [for (final n in notes) n.path]) != null) setState(_selected.clear);
      case 'archive':
        if (await archiveNotes(context, notes, archive: notes.any((n) => !n.archived))) setState(_selected.clear);
      case 'color':
        if (await colorNotes(context, notes) != null) setState(_selected.clear);
      case 'delete':
        if (await deleteNotes(context, notes)) setState(_selected.clear);
      case 'rename':
        if (await renameFile(context, notes.single.path) != null) setState(_selected.clear);
      case 'history':
        final path = notes.single.path;
        setState(_selected.clear);
        await Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(path: path)));
      case 'share':
        try {
          final note = await state.api.getNote(GetNoteRequest(notebookId: state.current!.id, path: notes.single.path));
          if (mounted) await shareNote(context, title: note.summary.title, text: note.body.trim());
        } catch (e) {
          if (mounted) showError(context, e);
        }
    }
  }

  Future<void> _folderAction(Folder f, String action) async {
    final state = AppScope.read(context);
    final id = state.current!.id;
    final name = f.path.split('/').last;
    final parent = f.path.contains('/') ? f.path.substring(0, f.path.lastIndexOf('/')) : '';
    String join(String dir, String name) => dir.isEmpty ? name : '$dir/$name';
    try {
      switch (action) {
        case 'settings':
          await Navigator.push(context, MaterialPageRoute(builder: (_) => FolderSettingsScreen(folder: f.path)));
          return;
        case 'rename':
          final newName = (await promptText(
            context,
            title: 'Rename folder',
            label: 'Name',
            action: 'Rename',
            initial: name,
          ))?.trim();
          if (newName == null || newName.isEmpty || newName == name) return;
          if (newName.contains('/')) {
            if (mounted) showError(context, 'A folder name cannot contain /. Use “Move” to move it.');
            return;
          }
          final res = await state.api.renameFolder(
            RenameFolderRequest(notebookId: id, path: f.path, newPath: join(parent, newName)),
          );
          state.notesMoved(id, {'${f.path}/': '${join(parent, newName)}/'});
          if (mounted) showRelinked(ScaffoldMessenger.of(context), res.relinked);
        case 'move':
          final to = await pickFolder(context, title: 'Move “$name” to', exclude: f.path);
          if (to == null || to == parent) return;
          final res = await state.api.renameFolder(
            RenameFolderRequest(notebookId: id, path: f.path, newPath: join(to, name)),
          );
          state.notesMoved(id, {'${f.path}/': '${join(to, name)}/'});
          if (mounted) showRelinked(ScaffoldMessenger.of(context), res.relinked);
        case 'delete':
          final notes = f.noteCount == 1 ? '1 note' : '${f.noteCount} notes';
          final yes = await confirm(
            context,
            title: 'Delete folder?',
            text: '“$name” with the $notes and other files in it goes to the trash.',
            action: 'Delete',
          );
          if (!yes || !mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          final res = await state.api.deleteFolder(DeleteFolderRequest(notebookId: id, path: f.path));
          state.notesGone(id, ['${f.path}/']);
          showUndo(messenger, state, 'Moved “$name” to the trash', () async {
            final trashed = [
              for (final t in res.trashPaths)
                if (t.isNotEmpty) t,
            ];
            if (trashed.isNotEmpty) await state.api.restoreTrash(RestoreTrashRequest(notebookId: id, paths: trashed));
          });
      }
      state.changed();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _newFolder() async {
    final state = AppScope.read(context);
    final name = await promptText(context, title: 'New folder', label: 'Name', action: 'Create');
    if (name == null || name.trim().isEmpty) return;
    final path = _folder.isEmpty ? name.trim() : '$_folder/${name.trim()}';
    try {
      await state.api.createFolder(CreateFolderRequest(notebookId: state.current!.id, path: path));
      state.changed();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// Files dropped onto a folder go into it under their own names.
  Future<void> _dropFiles(List<NewFile> files) async {
    final state = AppScope.read(context);
    final folder = _folder;
    setState(() => _adding = true);
    var added = 0;
    try {
      for (final (name, bytes) in files) {
        await state.api.addAttachment(
          AddAttachmentRequest(
            notebookId: state.current!.id,
            folder: folder,
            fileName: name,
            data: await bytes,
            keepName: true,
          ),
          options: state.long,
        );
        added++;
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
    if (added == 0) return;
    state.changed();
    if (mounted) {
      final where = folder.isEmpty ? state.current!.name : folder;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(added == 1 ? 'Added ${files.first.$1} to $where' : 'Added $added files to $where')),
      );
    }
  }

  String get _title {
    final nb = AppScope.of(context).current!;
    return switch (_mode) {
      _Mode.all => nb.name,
      _Mode.folder => _folder.isEmpty ? '${nb.name} /' : _folder.split('/').last,
      _Mode.tag => '#$_tag',
      _Mode.archive => 'Archive',
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return PopScope(
      canPop: _mode == _Mode.all && !_searching && _selected.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_selected.isNotEmpty) {
          setState(_selected.clear);
        } else if (_searching) {
          setState(() {
            _searching = false;
            _search.clear();
          });
          _reload();
        } else if (_mode == _Mode.folder && _folder.isNotEmpty) {
          _show(_Mode.folder, folder: _folder.contains('/') ? _folder.substring(0, _folder.lastIndexOf('/')) : '');
        } else {
          _show(_Mode.all);
        }
      },
      child: Scaffold(
        appBar: _selected.isNotEmpty
            ? _selectionBar()
            : AppBar(
                title: _searching
                    ? TextField(
                        controller: _search,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Search notes',
                          border: InputBorder.none,
                          suffixIcon: IconButton(
                            tooltip: 'How to search',
                            icon: const Icon(Icons.help_outline),
                            onPressed: () => showSearchHelp(context, _search, _reload),
                          ),
                        ),
                        onChanged: (_) => _reload(),
                      )
                    : state.branch.isEmpty
                    ? Text(_title)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          _BranchLabel(branch: state.branch, olderVersion: state.checkedOut != null),
                        ],
                      ),
                actions: [
                  IconButton(
                    tooltip: _searching ? 'Close search' : 'Search',
                    icon: Icon(_searching ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _searching = !_searching;
                        _search.clear();
                      });
                      _reload();
                    },
                  ),
                  const SyncButton(),
                  PopupMenuButton<Object>(
                    tooltip: 'View and sorting',
                    icon: Icon(_view.icon),
                    onSelected: (v) async {
                      if (v is NotesView) {
                        await _setView(v);
                      } else if (v is SortOrder) {
                        setState(() => _sort = v);
                        (await SharedPreferences.getInstance()).setInt('sort', v.value);
                        _reload();
                      } else if (v == 'reverse') {
                        setState(() => _reverse = !_reverse);
                        (await SharedPreferences.getInstance()).setBool('sortReverse', _reverse);
                        _reload();
                      } else if (v == 'hidden') {
                        await state.setShowHidden(!state.showHidden);
                      }
                    },
                    itemBuilder: (_) => [
                      for (final v in NotesView.values)
                        PopupMenuItem(
                          value: v,
                          child: MenuEntry(v.icon, v.label, checked: v == _view),
                        ),
                      const PopupMenuDivider(),
                      for (final (order, icon, label) in const [
                        (SortOrder.SORT_ORDER_MODIFIED_DESC, Icons.update, 'Last modified'),
                        (SortOrder.SORT_ORDER_CREATED_DESC, Icons.event_outlined, 'Created'),
                        (SortOrder.SORT_ORDER_TITLE_ASC, Icons.title, 'Title'),
                        (SortOrder.SORT_ORDER_PATH_ASC, Icons.insert_drive_file_outlined, 'File name'),
                      ])
                        PopupMenuItem(
                          value: order,
                          child: MenuEntry(icon, 'Sort: $label', checked: order == _sort),
                        ),
                      PopupMenuItem(
                        value: 'reverse',
                        child: MenuEntry(Icons.swap_vert, switch (_sort) {
                          SortOrder.SORT_ORDER_TITLE_ASC || SortOrder.SORT_ORDER_PATH_ASC => 'Reverse: Z to A',
                          _ => 'Reverse: oldest first',
                        }, checked: _reverse),
                      ),
                      if (_mode == _Mode.folder) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'hidden',
                          child: MenuEntry(Icons.visibility_outlined, 'Show hidden files', checked: state.showHidden),
                        ),
                      ],
                    ],
                  ),
                ],
                bottom: _adding
                    ? const PreferredSize(
                        preferredSize: Size.fromHeight(3),
                        child: LinearProgressIndicator(minHeight: 3),
                      )
                    : null,
              ),
        onDrawerChanged: (open) {
          if (open) unawaited(state.refreshStatuses());
        },
        drawer: _Drawer(
          mode: _mode,
          tag: _mode == _Mode.tag ? _tag : null,
          onAll: () => _show(_Mode.all),
          onFolders: () => _show(_Mode.folder),
          onArchive: () => _show(_Mode.archive),
          onTag: (t) => _show(_Mode.tag, tag: t),
          onNote: (path) => _open(NoteSummary(path: path)),
        ),
        floatingActionButton: state.checkedOut != null
            ? null
            : _selected.isNotEmpty
            ? FloatingActionButton.extended(
                tooltip: 'Open the selected notes, each in a tab',
                onPressed: _openSelected,
                icon: const Icon(Icons.tab),
                label: Text(_selected.length == 1 ? 'Open' : 'Open ${_selected.length}'),
              )
            : _mode == _Mode.archive
            ? null
            : GestureDetector(
                onLongPress: _newMenu,
                child: FloatingActionButton(
                  tooltip: 'New note (hold for journal entry or checklist)',
                  onPressed: _new,
                  child: Icon(
                    _view == NotesView.journal || _view == NotesView.calendar
                        ? Icons.edit_calendar_outlined
                        : Icons.edit,
                  ),
                ),
              ),
        body: FileDropTarget(
          label: 'Add to ${_folder.isEmpty ? state.current!.name : _folder}',
          enabled: _mode == _Mode.folder && !_searching && !_loading && state.checkedOut == null,
          onDrop: _dropFiles,
          child: Column(
            children: [
              if (state.checkedOut case final commit?) _CheckedOutBanner(commit: commit),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await state.sync();
                    await _reload();
                  },
                  child: _body(theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The app bar while notes are selected.
  AppBar _selectionBar() {
    final notes = _selectedNotes;
    final one = notes.length == 1;
    final pin = notes.any((n) => !n.pinned);
    final archive = notes.any((n) => !n.archived);
    return AppBar(
      leading: IconButton(
        tooltip: 'Clear selection',
        icon: const Icon(Icons.close),
        onPressed: () => setState(_selected.clear),
      ),
      title: Text('${notes.length} selected'),
      actions: [
        IconButton(tooltip: 'Select all', icon: const Icon(Icons.select_all), onPressed: () => _selectionAction('all')),
        IconButton(
          tooltip: pin ? 'Pin to top' : 'Unpin',
          icon: Icon(pin ? Icons.push_pin_outlined : Icons.push_pin),
          onPressed: () => _selectionAction('pin'),
        ),
        IconButton(
          tooltip: archive ? 'Archive' : 'Unarchive',
          icon: Icon(archive ? Icons.archive_outlined : Icons.unarchive_outlined),
          onPressed: () => _selectionAction('archive'),
        ),
        IconButton(
          tooltip: 'Colour',
          icon: const Icon(Icons.palette_outlined),
          onPressed: () => _selectionAction('color'),
        ),
        IconButton(
          tooltip: 'Move to folder',
          icon: const Icon(Icons.drive_file_move_outline),
          onPressed: () => _selectionAction('move'),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _selectionAction('delete'),
        ),
        if (one)
          PopupMenuButton<String>(
            onSelected: _selectionAction,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: MenuEntry(Icons.drive_file_rename_outline, 'Rename file')),
              PopupMenuItem(value: 'share', child: MenuEntry(Icons.share_outlined, 'Share')),
              PopupMenuItem(value: 'history', child: MenuEntry(Icons.history, 'History')),
            ],
          ),
      ],
    );
  }

  /// Hidden files and folders look dimmed, as in file managers, and so do
  /// those git ignores.
  Color? _hiddenColor(ThemeData theme, String path, {bool ignored = false}) =>
      ignored || path.split('/').last.startsWith('.') ? theme.colorScheme.onSurfaceVariant.withValues(alpha: .6) : null;

  Widget _body(ThemeData theme) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final checkedOut = AppScope.of(context).checkedOut;
    final actions = NoteActions(
      open: _tap,
      select: checkedOut == null ? _toggle : (_) {},
      selected: _selected,
      tagColors: _tagColors,
    );
    if (_view == NotesView.calendar && !_searching) {
      return CalendarView(
        notes: _notes,
        actions: actions,
        onNewToday: () => _open(null, type: NoteType.NOTE_TYPE_JOURNAL),
      );
    }
    final top = <Widget>[
      if (_error != null)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ),
      if (_mode == _Mode.folder) ...[
        if (_folder.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.arrow_upward),
            title: Text(_folder),
            trailing: checkedOut == null
                ? IconButton(
                    tooltip: 'Folder settings',
                    icon: const Icon(Icons.tune),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FolderSettingsScreen(folder: _folder)),
                    ),
                  )
                : null,
            onTap: () => _show(
              _Mode.folder,
              folder: _folder.contains('/') ? _folder.substring(0, _folder.lastIndexOf('/')) : '',
            ),
          ),
        if (_folderNote case final note? when !_searching)
          FolderNoteCard(
            key: ValueKey(note.summary.path),
            notebookId: AppScope.read(context).current!.id,
            path: note.summary.path,
            text: note.raw,
            commit: checkedOut?.hash ?? '',
            onOpen: () => _open(note.summary),
            onOpenLink: (target) => _openLink(note.summary.path, target),
          ),
        for (final f in _folders)
          ListTile(
            leading: Icon(Icons.folder_outlined, color: _hiddenColor(theme, f.path, ignored: f.ignored)),
            title: Text(
              f.path.split('/').last,
              style: TextStyle(color: _hiddenColor(theme, f.path, ignored: f.ignored)),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${f.noteCount}'),
                if (checkedOut == null)
                  PopupMenuButton<String>(
                    tooltip: 'Folder actions',
                    onSelected: (a) => _folderAction(f, a),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'rename', child: MenuEntry(Icons.drive_file_rename_outline, 'Rename')),
                      PopupMenuItem(value: 'move', child: MenuEntry(Icons.drive_file_move_outline, 'Move')),
                      PopupMenuItem(value: 'settings', child: MenuEntry(Icons.settings_outlined, 'Settings')),
                      PopupMenuItem(
                        value: 'delete',
                        child: MenuEntry(Icons.delete_outline, 'Delete', destructive: true),
                      ),
                    ],
                  ),
              ],
            ),
            onTap: () => _show(_Mode.folder, folder: f.path),
          ),
        if (checkedOut == null)
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: const Text('New folder'),
            onTap: _newFolder,
          ),
        if (_notes.isNotEmpty || _folders.isNotEmpty || _files.isNotEmpty) const Divider(height: 1),
      ],
      if (_notes.isEmpty && _files.isEmpty && _error == null)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              _searching
                  ? 'No notes found'
                  : _mode == _Mode.archive
                  ? 'No archived notes. Archive notes to keep them out of the way without deleting them.'
                  : _mode == _Mode.folder
                  ? 'No notes yet. Write one with the pen button or drop files here.'
                  : 'No notes yet. Write one with the pen button.',
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ),
    ];
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverList.list(children: top),
        ...noteSlivers(
          context,
          _view == NotesView.calendar ? NotesView.list : _view,
          _notes,
          actions,
          byCreated: _sort == SortOrder.SORT_ORDER_CREATED_DESC,
        ),
        if (_files.isNotEmpty)
          SliverList.list(
            children: [
              if (_notes.isNotEmpty) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text('Files', style: theme.textTheme.titleSmall),
              ),
              for (final f in _files)
                FileTile(
                  hidden: f.ignored || f.path.split('/').last.startsWith('.'),
                  notebookId: AppScope.read(context).current!.id,
                  file: f,
                  commit: checkedOut?.hash ?? '',
                  onTap: () => checkedOut == null
                      ? f.path.split('/').last == '.githeft.yaml'
                            ? Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SettingsFileScreen(
                                    folder: f.path.contains('/') ? f.path.substring(0, f.path.lastIndexOf('/')) : '',
                                  ),
                                ),
                              )
                            : showNotebookFile(context, AppScope.read(context).current!.id, f.path)
                      : Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FileVersionScreen(path: f.path, commit: checkedOut),
                          ),
                        ),
                ),
            ],
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 88)),
      ],
    );
  }
}

class _Drawer extends StatelessWidget {
  const _Drawer({
    required this.mode,
    required this.tag,
    required this.onAll,
    required this.onFolders,
    required this.onArchive,
    required this.onTag,
    required this.onNote,
  });

  final _Mode mode;
  final String? tag;
  final VoidCallback onAll, onFolders, onArchive;
  final ValueChanged<String> onTag;

  /// Opens the note at the path, one of the recent ones.
  final ValueChanged<String> onNote;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final nb = state.current!;
    void go(VoidCallback f) {
      Navigator.pop(context);
      f();
    }

    const padding = EdgeInsets.symmetric(horizontal: 28);
    final recent = state.checkedOut == null ? state.recentNotes(nb.id) : const <RecentNote>[];
    return NavigationDrawer(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 8),
          child: Text('Notebooks', style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final n in state.notebooks)
          ListTile(
            contentPadding: padding,
            leading: Icon(n.id == nb.id ? Icons.book : Icons.book_outlined),
            title: Text(n.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.hasRemote() ? n.remote.url : 'Only on this device',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SyncCounts(status: state.statusOf(n.id)),
              ],
            ),
            selected: n.id == nb.id,
            onTap: () => go(() => state.select(n)),
            trailing: IconButton(
              tooltip: 'Settings of ${n.name}',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => go(
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NotebookSettingsScreen(notebookId: n.id)),
                ),
              ),
            ),
          ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.add),
          title: const Text('Add notebook'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SetupScreen()))),
        ),
        const Divider(),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.notes),
          title: const Text('All notes'),
          selected: mode == _Mode.all,
          onTap: () => go(onAll),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.folder_outlined),
          title: const Text('Folders'),
          selected: mode == _Mode.folder,
          onTap: () => go(onFolders),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.archive_outlined),
          title: const Text('Archive'),
          selected: mode == _Mode.archive,
          onTap: () => go(onArchive),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.delete_outline),
          title: const Text('Trash'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrashScreen()))),
        ),
        if (recent.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 4),
            child: Text('Recent', style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final n in recent)
            ListTile(
              contentPadding: padding,
              dense: true,
              leading: const Icon(Icons.description_outlined),
              title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => go(() => onNote(n.path)),
            ),
        ],
        _DrawerTags(selected: tag, onTag: (t) => go(() => onTag(t))),
        const Divider(),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.compare_arrows),
          title: const Text('Changes to sync'),
          subtitle: switch (SyncCounts.describe(state.status)) {
            '' => null,
            final what => Text(what, maxLines: 1, overflow: TextOverflow.ellipsis),
          },
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SyncPreviewScreen()))),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.hub_outlined),
          title: const Text('Graph'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const GraphScreen()))),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.link_off),
          title: const Text('Broken links'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const BrokenLinksScreen()))),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.rule),
          title: const Text('Markdown problems'),
          onTap: () =>
              go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarkdownProblemsScreen()))),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.history),
          title: const Text('History'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
        ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.call_split),
          title: const Text('Branches'),
          subtitle: state.branch.isEmpty ? null : Text(state.branch, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const BranchesScreen()))),
        ),
        if (nb.webUrl.isNotEmpty)
          ListTile(
            contentPadding: padding,
            leading: const Icon(Icons.open_in_new),
            title: Text(openOnLabel(context)),
            onTap: () => go(() => openWeb(nb.webUrl)),
          ),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.tune),
          title: const Text('Notebook settings'),
          onTap: () =>
              go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotebookSettingsScreen()))),
        ),
        const Divider(),
        ListTile(
          contentPadding: padding,
          leading: const Icon(Icons.settings_outlined),
          title: const Text('Settings'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppSettingsScreen()))),
        ),
      ],
    );
  }
}

/// The notebook's tags in the drawer, in their colours, and the way to
/// edit them.
class _DrawerTags extends StatefulWidget {
  const _DrawerTags({required this.selected, required this.onTag});

  final String? selected;
  final ValueChanged<String> onTag;

  @override
  State<_DrawerTags> createState() => _DrawerTagsState();
}

class _DrawerTagsState extends State<_DrawerTags> {
  List<Tag> _tags = const [];

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    state.api.listTags(ListTagsRequest(notebookId: state.current!.id)).then((res) {
      if (mounted) setState(() => _tags = res.tags);
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (_tags.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 12, 0),
          child: Row(
            children: [
              Expanded(child: Text('Tags', style: theme.textTheme.titleSmall)),
              TextButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  final tag = await nav.push<String>(MaterialPageRoute(builder: (_) => const TagsScreen()));
                  if (tag != null) widget.onTag(tag);
                },
                child: const Text('Edit'),
              ),
            ],
          ),
        ),
        for (final t in _tags)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            dense: true,
            leading: TagDot(color: t.color, size: 28),
            title: Text(t.name),
            trailing: Text('${t.noteCount}'),
            selected: widget.selected?.toLowerCase() == t.name.toLowerCase(),
            onTap: () => widget.onTag(t.name),
          ),
      ],
    );
  }
}

/// Says that the notebook shows an older version, with the ways back.
class _CheckedOutBanner extends StatelessWidget {
  const _CheckedOutBanner({required this.commit});

  final Commit commit;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    Future<void> back() async {
      try {
        await state.checkout(null);
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    return Material(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.history, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This is the notebook as of ${formatDateTime(fromUnix(commit.time))}'
                    '${commit.subject.isEmpty ? '' : ' (“${commit.subject}”)'}. '
                    'It is read only and does not sync until you go back.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: commit.hash))),
                  child: const Text('Details'),
                ),
                TextButton(
                  onPressed: () => restoreNotebook(context, commit),
                  child: const Text('Restore this version'),
                ),
                FilledButton(onPressed: back, child: const Text('Back to latest')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// What a search can ask for, with examples that go into the search when
/// tapped.
void showSearchHelp(BuildContext context, TextEditingController search, VoidCallback onChanged) {
  const examples = [
    ('seeds beds', 'Notes with both words, in the text, the title or the path; any case'),
    ('"dig the beds"', 'The words as they are written, one after the other'),
    ('milk OR bread', 'Either of them'),
    ('seeds -milk', 'Without milk'),
    ('tag:garden', 'Tagged garden, or garden/…'),
    ('path:journal', 'In the folder or the file path'),
    ('file:plan', 'In the file name'),
    ('title:ideas', 'In the title'),
    ('content:anna', 'In the text only'),
    (
      r'/\d{3}-\d{4}/',
      'A regular expression, any case; start it with (?-i) to match the case, (?m) for ^ and \$ at line ends',
    ),
    ('tag:/^pro/', 'Fields take phrases and regular expressions too'),
    ('garden -(seeds OR tools)', 'Brackets group words, OR and -'),
  ];
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Searching notes', style: theme.textTheme.titleMedium),
            ),
            for (final (example, what) in examples)
              ListTile(
                title: Text(
                  example,
                  style: TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback),
                ),
                subtitle: Text(what),
                onTap: () {
                  search.text = example;
                  search.selection = TextSelection.collapsed(offset: example.length);
                  Navigator.pop(context);
                  onChanged();
                },
              ),
          ],
        ),
      );
    },
  );
}

/// The branch the notebook shows, under the title; tapping it opens the
/// branches.
class _BranchLabel extends StatelessWidget {
  const _BranchLabel({required this.branch, required this.olderVersion});

  final String branch;

  /// An older commit of it is shown.
  final bool olderVersion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Tooltip(
      message: 'Branches',
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BranchesScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.call_split, size: 14, color: style?.color),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  olderVersion ? '$branch · older version' : branch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
