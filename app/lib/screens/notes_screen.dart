import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/file_drop.dart';
import '../widgets/note_actions.dart';
import '../widgets/notebook_files.dart';
import '../widgets/note_preview.dart' show NoteImage;
import '../widgets/note_views.dart';
import '../widgets/sync_button.dart';
import 'branches_screen.dart';
import 'editor_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

enum _Mode { all, folder, tag }

/// The notes of the open notebook: all of them, one folder or one tag.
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
  List<Folder> _folders = [];
  List<FileInfo> _files = [];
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
    final request = ++_request;
    NoteImage.clearCache();
    try {
      final res = await state.api.listNotes(
        ListNotesRequest(
          notebookId: nb.id,
          folder: _mode == _Mode.folder ? _folder : '',
          recursive: _mode != _Mode.folder,
          tag: _mode == _Mode.tag ? _tag : '',
          query: _searching ? _search.text : '',
          sort: _sort,
          reverse: _reverse,
        ),
      );
      if (request != _request || !mounted) return;
      setState(() {
        _notes = res.notes;
        _selected.retainAll(res.notes.map((n) => n.path));
        _folders = _mode == _Mode.folder ? res.folders : [];
        _files = _mode == _Mode.folder ? res.files : [];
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

  Future<void> _open(NoteSummary? note, {NoteType type = NoteType.NOTE_TYPE_MARKDOWN}) async {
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
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          notebook: state.current!,
          path: note?.path,
          folder: _mode == _Mode.folder ? _folder : '',
          tags: _mode == _Mode.tag ? [_tag] : const [],
          type: type,
        ),
      ),
    );
    if (changed == true) {
      state.changed();
    } else {
      _reload();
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
          await state.api.renameFolder(
            RenameFolderRequest(notebookId: id, path: f.path, newPath: join(parent, newName)),
          );
        case 'move':
          final to = await pickFolder(context, title: 'Move “$name” to', exclude: f.path);
          if (to == null || to == parent) return;
          await state.api.renameFolder(RenameFolderRequest(notebookId: id, path: f.path, newPath: join(to, name)));
        case 'delete':
          final notes = f.noteCount == 1 ? '1 note' : '${f.noteCount} notes';
          final yes = await confirm(
            context,
            title: 'Delete folder?',
            text:
                '“$name” with the $notes and other files in it is removed here and, after the next sync, '
                'everywhere. Git history keeps them.',
            action: 'Delete',
          );
          if (!yes) return;
          await state.api.deleteFolder(DeleteFolderRequest(notebookId: id, path: f.path));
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
                        decoration: const InputDecoration(hintText: 'Search notes', border: InputBorder.none),
                        onChanged: (_) => _reload(),
                      )
                    : Text(_title),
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
                      }
                    },
                    itemBuilder: (_) => [
                      for (final v in NotesView.values)
                        CheckedPopupMenuItem(value: v, checked: v == _view, child: Text(v.label)),
                      const PopupMenuDivider(),
                      for (final (order, label) in const [
                        (SortOrder.SORT_ORDER_MODIFIED_DESC, 'Last modified'),
                        (SortOrder.SORT_ORDER_CREATED_DESC, 'Created'),
                        (SortOrder.SORT_ORDER_TITLE_ASC, 'Title'),
                        (SortOrder.SORT_ORDER_PATH_ASC, 'File name'),
                      ])
                        CheckedPopupMenuItem(value: order, checked: order == _sort, child: Text('Sort: $label')),
                      CheckedPopupMenuItem(
                        value: 'reverse',
                        checked: _reverse,
                        child: Text(switch (_sort) {
                          SortOrder.SORT_ORDER_TITLE_ASC || SortOrder.SORT_ORDER_PATH_ASC => 'Reverse: Z to A',
                          _ => 'Reverse: oldest first',
                        }),
                      ),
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
        drawer: _Drawer(
          mode: _mode,
          onAll: () => _show(_Mode.all),
          onFolders: () => _show(_Mode.folder),
          onTag: (t) => _show(_Mode.tag, tag: t),
        ),
        floatingActionButton: _selected.isNotEmpty || state.checkedOut != null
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
              PopupMenuItem(value: 'rename', child: Text('Rename file')),
              PopupMenuItem(value: 'share', child: Text('Share')),
              PopupMenuItem(value: 'history', child: Text('History')),
            ],
          ),
      ],
    );
  }

  Widget _body(ThemeData theme) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final checkedOut = AppScope.of(context).checkedOut;
    final actions = NoteActions(open: _tap, select: checkedOut == null ? _toggle : (_) {}, selected: _selected);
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
            onTap: () => _show(
              _Mode.folder,
              folder: _folder.contains('/') ? _folder.substring(0, _folder.lastIndexOf('/')) : '',
            ),
          ),
        for (final f in _folders)
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(f.path.split('/').last),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${f.noteCount}'),
                if (checkedOut == null)
                  PopupMenuButton<String>(
                    tooltip: 'Folder actions',
                    onSelected: (a) => _folderAction(f, a),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'rename', child: Text('Rename')),
                      PopupMenuItem(value: 'move', child: Text('Move')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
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
                  notebookId: AppScope.read(context).current!.id,
                  file: f,
                  commit: checkedOut?.hash ?? '',
                  onTap: () => checkedOut == null
                      ? showNotebookFile(context, AppScope.read(context).current!.id, f)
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
  const _Drawer({required this.mode, required this.onAll, required this.onFolders, required this.onTag});

  final _Mode mode;
  final VoidCallback onAll, onFolders;
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final nb = state.current!;
    void go(VoidCallback f) {
      Navigator.pop(context);
      f();
    }

    return NavigationDrawer(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 8),
          child: Text('Notebooks', style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final n in state.notebooks)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 28),
            leading: Icon(n.id == nb.id ? Icons.book : Icons.book_outlined),
            title: Text(n.name),
            subtitle: Text(
              n.hasRemote() ? n.remote.url : 'Only on this device',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            selected: n.id == nb.id,
            onTap: () => go(() => state.select(n)),
          ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.add),
          title: const Text('Add notebook'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SetupScreen()))),
        ),
        const Divider(),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.notes),
          title: const Text('All notes'),
          selected: mode == _Mode.all,
          onTap: () => go(onAll),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.folder_outlined),
          title: const Text('Folders'),
          selected: mode == _Mode.folder,
          onTap: () => go(onFolders),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.tag),
          title: const Text('Tags'),
          selected: mode == _Mode.tag,
          onTap: () async {
            Navigator.pop(context);
            final tag = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const TagsScreen()));
            if (tag != null) onTag(tag);
          },
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.history),
          title: const Text('History'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.call_split),
          title: const Text('Branches'),
          subtitle: state.branch.isEmpty ? null : Text(state.branch, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const BranchesScreen()))),
        ),
        if (nb.webUrl.isNotEmpty)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 28),
            leading: const Icon(Icons.open_in_new),
            title: Text(openOnLabel(context)),
            onTap: () => go(() => openWeb(nb.webUrl)),
          ),
        const Divider(),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.settings_outlined),
          title: const Text('Settings'),
          onTap: () => go(() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ),
      ],
    );
  }
}

class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  List<Tag>? _tags;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tags != null || _error != null) return;
    final state = AppScope.read(context);
    state.api
        .listTags(ListTagsRequest(notebookId: state.current!.id))
        .then((res) => setState(() => _tags = res.tags), onError: (Object e) => setState(() => _error = errorText(e)));
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tags;
    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      body: _error != null
          ? Center(child: Text(_error!))
          : tags == null
          ? const Center(child: CircularProgressIndicator())
          : tags.isEmpty
          ? const Center(child: Text('No tags. Add #tags to notes or tags: in their front matter.'))
          : ListView(
              children: [
                for (final t in tags)
                  ListTile(
                    leading: const Icon(Icons.tag),
                    title: Text(t.name),
                    trailing: Text('${t.noteCount}'),
                    onTap: () => Navigator.pop(context, t.name),
                  ),
              ],
            ),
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
