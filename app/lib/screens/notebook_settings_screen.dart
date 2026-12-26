import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/keep_import.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import '../widgets/notebook_files.dart' show formatSize;
import '../widgets/remote_form.dart';
import 'folder_settings_screen.dart';
import 'history_screen.dart' show openOnLabel, openWeb;
import 'setup_screen.dart' show AuthorFields;

/// Settings of a notebook: its remote, author and how notes are named, read
/// and written. The app's own settings are in AppSettingsScreen.
class NotebookSettingsScreen extends StatefulWidget {
  const NotebookSettingsScreen({super.key, this.notebookId});

  /// The notebook; null for the open one.
  final String? notebookId;

  @override
  State<NotebookSettingsScreen> createState() => _NotebookSettingsScreenState();
}

class _NotebookSettingsScreenState extends State<NotebookSettingsScreen> {
  late Notebook _nb;
  late RemoteFormController _remote;
  final _name = TextEditingController();
  final _authorName = TextEditingController();
  final _authorEmail = TextEditingController();
  final _defaultFolder = TextEditingController();
  final _extensions = TextEditingController();
  final _createdKey = TextEditingController();
  final _modifiedKey = TextEditingController();
  final _tagsKey = TextEditingController();
  final _extraFrontMatter = TextEditingController();
  late bool _autoSync;
  late bool _squash;
  late bool _onDevice;
  late NewNoteName _newNoteName;
  late TitleFrom _titleFrom;
  late bool _frontMatter;
  late DateFormat _dateFormat;
  String? _message, _error;
  bool _busy = false;

  /// Other remotes every sync pushes to, as backups.
  late List<Remote> _mirrors;

  /// What the notebook takes on disk; null while it is being found out.
  NotebookStorage? _storage;
  bool _compacting = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    _nb = state.notebooks.where((n) => n.id == widget.notebookId).firstOrNull ?? state.current!;
    _remote = RemoteFormController(_nb.hasRemote() ? _nb.remote : null);
    _mirrors = [..._nb.mirrors];
    _name.text = _nb.name;
    _authorName.text = _nb.author.name;
    _authorEmail.text = _nb.author.email;
    _autoSync = _nb.autoSync;
    _squash = _nb.squashCommits;
    _loadNoteSettings(_nb);
    _loadStorage();
  }

  /// Adds a backup remote, or with [index] changes or removes one, and
  /// saves.
  Future<void> _editMirror([int? index]) async {
    final c = RemoteFormController(index == null ? null : _mirrors[index]);
    final result = await showDialog<Object>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(index == null ? 'Add backup remote' : 'Backup remote'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Every sync also pushes the notebook there, as a copy. Nothing is fetched from it.'),
                const SizedBox(height: 16),
                RemoteForm(controller: c, notebookId: _nb.id, branch: false),
              ],
            ),
          ),
        ),
        actions: [
          if (index != null)
            TextButton(
              onPressed: () => Navigator.pop(context, 'remove'),
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              child: const Text('Remove'),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, c.url.text.trim().isEmpty ? null : c.toRemote()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    c.dispose();
    if (result == null || !mounted) return;
    final before = [..._mirrors];
    setState(() {
      if (result is Remote) {
        result.branch = '';
        index == null ? _mirrors.add(result) : _mirrors[index] = result;
      } else if (index != null) {
        _mirrors.removeAt(index);
      }
    });
    await _save(saved: result is Remote ? 'Backup remote saved' : 'Backup remote removed');
    // Not saved: as it was.
    if (_error != null && mounted) setState(() => _mirrors = before);
  }

  Future<void> _loadStorage() async {
    try {
      final st = await AppScope.read(context).api.getStorage(GetStorageRequest(notebookId: _nb.id));
      if (mounted) setState(() => _storage = st);
    } catch (_) {}
  }

  Future<void> _compact() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final before = _storage?.history.toInt() ?? 0;
    setState(() => _compacting = true);
    try {
      final st = await state.api.compactNotebook(CompactNotebookRequest(notebookId: _nb.id), options: state.long);
      if (!mounted) return;
      setState(() => _storage = st);
      final saved = before - st.history.toInt();
      messenger.showSnackBar(SnackBar(content: Text(saved > 0 ? 'Compacted: ${formatSize(saved)} less' : 'Compacted')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Compacting failed: ${errorText(e)}')));
    } finally {
      if (mounted) setState(() => _compacting = false);
    }
  }

  /// Fills in the note settings, which the notebook may keep for all
  /// devices.
  void _loadNoteSettings(Notebook nb) {
    _onDevice = nb.settingsOnDevice;
    _defaultFolder.text = nb.defaultFolder;
    _newNoteName = nb.newNoteName == NewNoteName.NEW_NOTE_NAME_DATE_TIME
        ? NewNoteName.NEW_NOTE_NAME_DATE_TIME
        : NewNoteName.NEW_NOTE_NAME_TITLE;
    _titleFrom = nb.titleFrom == TitleFrom.TITLE_FROM_UNSPECIFIED ? TitleFrom.TITLE_FROM_HEADING : nb.titleFrom;
    _extensions.text = nb.noteExtensions.join(', ');
    final fm = nb.frontMatter;
    _frontMatter = !fm.disabled;
    _dateFormat = fm.dateFormat == DateFormat.DATE_FORMAT_UNSPECIFIED ? DateFormat.DATE_FORMAT_ISO8601 : fm.dateFormat;
    _createdKey.text = fm.createdKey;
    _modifiedKey.text = fm.modifiedKey;
    _tagsKey.text = fm.tagsKey;
    _extraFrontMatter.text = fm.extra;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _authorName,
      _authorEmail,
      _defaultFolder,
      _extensions,
      _createdKey,
      _modifiedKey,
      _tagsKey,
      _extraFrontMatter,
    ]) {
      c.dispose();
    }
    _remote.dispose();
    super.dispose();
  }

  Notebook _edited() => Notebook(
    id: _nb.id,
    name: _name.text.trim(),
    remote: _remote.url.text.trim().isEmpty ? null : _remote.toRemote(),
    mirrors: _mirrors,
    author: Author(name: _authorName.text.trim(), email: _authorEmail.text.trim()),
    autoSync: _autoSync,
    squashCommits: _squash,
    settingsOnDevice: _onDevice,
    newNoteName: _newNoteName,
    defaultFolder: _defaultFolder.text.trim(),
    noteExtensions: _extensions.text.split(RegExp(r'[,\s]+')).where((e) => e.isNotEmpty),
    titleFrom: _titleFrom,
    frontMatter: FrontMatter(
      disabled: !_frontMatter,
      dateFormat: _dateFormat,
      createdKey: _createdKey.text.trim(),
      modifiedKey: _modifiedKey.text.trim(),
      tagsKey: _tagsKey.text.trim(),
      extra: _extraFrontMatter.text.trim(),
    ),
  );

  Future<void> _run(String doing, Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _message = doing;
    });
    try {
      final msg = await action();
      setState(() => _message = msg);
    } catch (e) {
      setState(() {
        _error = errorText(e);
        _message = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The settings that decide how notes are named, read and written.
  static String _noteSettings(Notebook nb) => [
    nb.settingsOnDevice,
    nb.newNoteName,
    nb.defaultFolder,
    nb.noteExtensions.join(','),
    nb.titleFrom,
    nb.frontMatter.writeToJson(),
  ].join('\n');

  /// Saves; [replaceShared] overwrites the notebook's note settings with
  /// these when they stop being kept on this device.
  Future<void> _save({bool replaceShared = false, String saved = 'Saved'}) => _run('Saving…', () async {
    final state = AppScope.read(context);
    final open = state.current?.id == _nb.id;
    final before = state.branch;
    final old = _noteSettings(_nb);
    final nb = await state.api.updateNotebook(
      UpdateNotebookRequest(notebook: _edited(), replaceSharedSettings: replaceShared),
    );
    _nb = nb;
    _mirrors = [...nb.mirrors];
    _remote.password.clear();
    _remote.hasStoredPassword = nb.remote.passwordStored;
    setState(() => _loadNoteSettings(nb));
    state.updated(nb);
    // Another notebook syncs its changes when it is opened.
    if (!open) return saved;
    await state.refreshStatus();
    if (state.branch != before) {
      // The notebook switched to another branch: its notes changed.
      state.changed();
      return 'Saved; the notebook shows the branch ${state.branch} now';
    }
    // Titles and names may differ now, and settings kept in the notebook
    // were committed.
    if (old != _noteSettings(nb)) state.changed();
    return saved;
  });

  /// Switches between note settings for every device and for this one.
  /// Going back to the notebook's settings asks whether to take them or
  /// replace them with these, and saves.
  Future<void> _setOnDevice(bool onDevice) async {
    if (onDevice || !_nb.settingsOnDevice || !_nb.hasSharedSettings) {
      setState(() => _onDevice = onDevice);
      return;
    }
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('The notebook has its own settings'),
        content: const Text(
          'Other devices use the settings kept in the notebook. Use those here too, '
          'or replace them with the ones of this device for every device?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Replace')),
          FilledButton(onPressed: () => Navigator.pop(context, false), child: const Text("Use the notebook's")),
        ],
      ),
    );
    if (replace == null || !mounted) return;
    setState(() => _onDevice = false);
    await _save(
      replaceShared: replace,
      saved: replace ? 'Saved; every device uses these settings now' : "Saved; the notebook's settings apply now",
    );
  }

  /// Saves the notebook's files as a ZIP file where the user wants it.
  Future<void> _exportZip() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final res = await AppScope.read(context).api.exportZip(ExportZipRequest(notebookId: _nb.id));
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Export notes',
        fileName: res.fileName,
        bytes: Uint8List.fromList(res.data),
        mimeType: 'application/zip',
      );
      if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Notes exported')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: ${errorText(e)}')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _test() => _run('Connecting…', () async {
    final res = await AppScope.read(
      context,
    ).api.testRemote(TestRemoteRequest(remote: _remote.toRemote(), notebookId: _nb.id));
    return res.branches.isEmpty
        ? 'Connected. The repository is empty.'
        : 'Connected. Branches: ${res.branches.join(', ')}';
  });

  Future<void> _forgetHostKey() async {
    final m = RegExp(r'^(?:ssh://)?[\w.-]+@([\w.-]+)(?::(\d+)/)?').firstMatch(_remote.url.text.trim());
    if (m == null) return;
    final host = m.group(2) == null ? m.group(1)! : '[${m.group(1)}]:${m.group(2)}';
    await _run('Forgetting…', () async {
      await AppScope.read(context).api.forgetHostKey(ForgetHostKeyRequest(host: host));
      return 'The next sync accepts the key $host presents then.';
    });
  }

  Future<void> _delete() async {
    final state = AppScope.read(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove “${_nb.name}”?'),
        content: Text(
          _nb.path.contains('/notebooks/')
              ? 'The notes on this device are deleted. Changes that were not synced are lost; '
                    'the remote repository is not touched.'
              : 'Githeft forgets the notebook. The folder ${_nb.path} stays as it is.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await state.api.deleteNotebook(DeleteNotebookRequest(id: _nb.id, deleteFiles: true));
      await state.removed();
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(title, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Notebook settings')),
      body: ListenableBuilder(
        listenable: _remote,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            section('Notebook'),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Text(_nb.path, style: theme.textTheme.bodySmall),
            section('Sync'),
            RemoteForm(controller: _remote, notebookId: _nb.id),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sync automatically'),
              subtitle: const Text('After changes, when the app opens and every 10 minutes'),
              value: _autoSync,
              onChanged: (v) => setState(() => _autoSync = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('One commit per sync'),
              subtitle: const Text(
                'Before pushing, the commits saved here since the last sync become one, so the history '
                'shows a change per sync rather than one per save. Merges and what was pushed stay as they are.',
              ),
              value: _squash,
              onChanged: (v) => setState(() => _squash = v),
            ),
            if (_remote.url.text.trim().isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(onPressed: _busy ? null : _test, child: const Text('Test connection')),
                  if (_remote.ssh)
                    TextButton(onPressed: _busy ? null : _forgetHostKey, child: const Text('Forget host key')),
                  if (_nb.webUrl.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => openWeb(_nb.webUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: Text(openOnLabel(context)),
                    ),
                ],
              ),
            section('Notes'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Same on all devices'),
              subtitle: Text(
                _onDevice
                    ? 'These settings only apply on this device'
                    : 'Kept in the notebook (.githeft.yaml), so they sync with it',
              ),
              value: !_onDevice,
              onChanged: _busy ? null : (v) => _setOnDevice(!v),
            ),
            const SizedBox(height: 8),
            Text('Titles come from', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<TitleFrom>(
              segments: const [
                ButtonSegment(value: TitleFrom.TITLE_FROM_HEADING, label: Text('Heading')),
                ButtonSegment(value: TitleFrom.TITLE_FROM_FRONT_MATTER, label: Text('Front matter')),
                ButtonSegment(value: TitleFrom.TITLE_FROM_FILE_NAME, label: Text('File name')),
              ],
              selected: {_titleFrom},
              onSelectionChanged: (s) => setState(() => _titleFrom = s.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _extensions,
              decoration: const InputDecoration(
                labelText: 'Note file types',
                helperText: 'Files with these extensions are notes; new notes get the first one',
                helperMaxLines: 2,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('New notes are named', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<NewNoteName>(
              segments: const [
                ButtonSegment(value: NewNoteName.NEW_NOTE_NAME_TITLE, label: Text('my_title.md')),
                ButtonSegment(value: NewNoteName.NEW_NOTE_NAME_DATE_TIME, label: Text('Date and time')),
              ],
              selected: {_newNoteName},
              onSelectionChanged: (s) => setState(() => _newNoteName = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _defaultFolder,
              decoration: const InputDecoration(
                labelText: 'Folder for new notes',
                helperText: 'Empty: the top folder',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Front matter in new notes'),
              subtitle: const Text('The YAML block with dates and tags at the top'),
              value: _frontMatter,
              onChanged: (v) => setState(() => _frontMatter = v),
            ),
            if (_frontMatter) ...[
              DropdownButtonFormField<DateFormat>(
                // Saving may bring the notebook's format.
                key: ValueKey(_dateFormat),
                initialValue: _dateFormat,
                decoration: const InputDecoration(labelText: 'Dates', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: DateFormat.DATE_FORMAT_ISO8601, child: Text('2026-08-26T19:27:20')),
                  DropdownMenuItem(
                    value: DateFormat.DATE_FORMAT_ISO8601_ZONE,
                    child: Text('2026-08-26T19:27:20+02:00'),
                  ),
                  DropdownMenuItem(value: DateFormat.DATE_FORMAT_DATE, child: Text('2026-08-26')),
                  DropdownMenuItem(value: DateFormat.DATE_FORMAT_UNIX, child: Text('Unix time (seconds)')),
                  DropdownMenuItem(value: DateFormat.DATE_FORMAT_UNIX_MS, child: Text('Unix time (milliseconds)')),
                  DropdownMenuItem(value: DateFormat.DATE_FORMAT_NONE, child: Text('No dates')),
                ],
                onChanged: (v) => setState(() => _dateFormat = v ?? _dateFormat),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (c, label) in [
                    (_createdKey, 'Created key'),
                    (_modifiedKey, 'Modified key'),
                    (_tagsKey, 'Tags key'),
                  ]) ...[
                    if (c != _createdKey) const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: c,
                        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _extraFrontMatter,
                minLines: 2,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Extra front matter',
                  hintText: 'author: me',
                  helperText: 'YAML lines every new note gets',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.tune),
              title: const Text('Editing'),
              subtitle: const Text(
                'Lining up tables, formatting on saving, bullets, Tab. Folders can have their own '
                'settings: Settings in a folder\'s menu.',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FolderSettingsScreen(folder: '', notebookId: _nb.id),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AuthorFields(name: _authorName, email: _authorEmail),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ),
            if (_message != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_message!)),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
            ),
            section('Import and export'),
            Text(
              'Notes from a Google Keep export (Google Takeout), with labels, checklists, colours, '
              'pinned and archived notes, into “${_nb.name}”.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _busy || (state.current?.id == _nb.id && state.checkedOut != null)
                    ? null
                    : () => importKeep(context, _nb),
                icon: const Icon(Icons.lightbulb_outline),
                label: const Text('Import from Google Keep'),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'The notes and files of “${_nb.name}” as a ZIP file, without the git history.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _exportZip,
                icon: const Icon(Icons.folder_zip_outlined),
                label: const Text('Export notes as ZIP'),
              ),
            ),
            if (_remote.url.text.trim().isNotEmpty) ...[
              section('Backups'),
              Text(
                'Other remotes every sync also pushes to, as copies of the notebook, like a second host.',
                style: theme.textTheme.bodySmall,
              ),
              for (final (i, m) in _mirrors.indexed)
                Builder(
                  builder: (context) {
                    final st = state.statusOf(_nb.id)?.mirrors.where((s) => s.url == m.url).firstOrNull;
                    final failed = st != null && st.error.isNotEmpty;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        failed ? Icons.cloud_off_outlined : Icons.backup_outlined,
                        color: failed ? theme.colorScheme.error : null,
                      ),
                      title: Text(m.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        failed
                            ? 'Push failed: ${st.error}'
                            : st != null && st.lastPush > 0
                            ? 'Pushed ${formatDateTime(fromUnix(st.lastPush))}'
                            : 'Not pushed yet: the next sync does',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: failed ? TextStyle(color: theme.colorScheme.error) : null,
                      ),
                      onTap: _busy ? null : () => _editMirror(i),
                    );
                  },
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _busy ? null : _editMirror,
                  icon: const Icon(Icons.add),
                  label: const Text('Add backup remote'),
                ),
              ),
            ],
            section('Storage'),
            if (_storage case final st?) ...[
              Text(
                'Notes and files: ${formatSize(st.files.toInt())}\n'
                'History: ${formatSize(st.history.toInt())}, '
                '${st.looseObjects} ${st.looseObjects == 1 ? 'object' : 'objects'} one by one, '
                '${st.packs} ${st.packs == 1 ? 'pack' : 'packs'}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                st.compact
                    ? 'Compacting packs the history into one file, as git gc does, and removes what nothing refers '
                          'to any more. A sync does it by itself once there are many objects.'
                    : 'The history is compact. A sync compacts it by itself once there are many objects.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _busy || _compacting ? null : _compact,
                  icon: _compacting
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.compress),
                  label: const Text('Compact history'),
                ),
              ),
            ] else
              const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator()),
            section('Danger zone'),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove notebook from this device'),
            ),
          ],
        ),
      ),
    );
  }
}
