import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../state.dart';
import '../widgets/keep_import.dart';
import '../widgets/remote_form.dart';
import '../widgets/settings_transfer.dart';
import 'folder_settings_screen.dart';
import 'history_screen.dart' show openOnLabel, openWeb;
import 'setup_screen.dart' show AuthorFields;

/// Settings of the open notebook (remote, author, note names) and the app.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
  late bool _onDevice;
  late NewNoteName _newNoteName;
  late TitleFrom _titleFrom;
  late bool _frontMatter;
  late DateFormat _dateFormat;
  String? _message, _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _nb = AppScope.read(context).current!;
    _remote = RemoteFormController(_nb.hasRemote() ? _nb.remote : null);
    _name.text = _nb.name;
    _authorName.text = _nb.author.name;
    _authorEmail.text = _nb.author.email;
    _autoSync = _nb.autoSync;
    _loadNoteSettings(_nb);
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
    author: Author(name: _authorName.text.trim(), email: _authorEmail.text.trim()),
    autoSync: _autoSync,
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
    final before = state.branch;
    final old = _noteSettings(_nb);
    final nb = await state.api.updateNotebook(
      UpdateNotebookRequest(notebook: _edited(), replaceSharedSettings: replaceShared),
    );
    _nb = nb;
    _remote.password.clear();
    _remote.hasStoredPassword = nb.remote.passwordStored;
    setState(() => _loadNoteSettings(nb));
    state.updated(nb);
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
      appBar: AppBar(title: const Text('Settings')),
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
            RemoteForm(controller: _remote),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sync automatically'),
              subtitle: const Text('After changes, when the app opens and every 10 minutes'),
              value: _autoSync,
              onChanged: (v) => setState(() => _autoSync = v),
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
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FolderSettingsScreen(folder: ''))),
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
            section('App'),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (s) => state.setThemeMode(s.first),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Link previews'),
              subtitle: const Text(
                'Title and image of web pages linked in notes. The app fetches each linked page to get them.',
              ),
              value: state.linkPreviews,
              onChanged: state.setLinkPreviews,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Close brackets'),
              subtitle: const Text(
                'Typing ( [ or ` adds the closing one; typing * _ ~ = ( [ ` or quotes over selected text wraps it.',
              ),
              value: state.autoPair,
              onChanged: state.setAutoPair,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show hidden files'),
              subtitle: const Text(
                'Folders list files and folders whose names start with a dot, like .gitignore and .github. '
                'Never .git and the trash.',
              ),
              value: state.showHidden,
              onChanged: state.setShowHidden,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Image captions'),
              subtitle: const Text('Below images in the preview, from ![alt text](… "title")'),
              trailing: DropdownButton<ImageCaptions>(
                value: state.imageCaptions,
                onChanged: (v) => v == null ? null : state.setImageCaptions(v),
                items: const [
                  DropdownMenuItem(value: ImageCaptions.both, child: Text('Alt text and title')),
                  DropdownMenuItem(value: ImageCaptions.alt, child: Text('Alt text')),
                  DropdownMenuItem(value: ImageCaptions.title, child: Text('Title')),
                  DropdownMenuItem(value: ImageCaptions.none, child: Text('None')),
                ],
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Images in the dark theme'),
              subtitle: const Text(
                'Inverting suits drawings and scans. "notheme" or "dotheme" in an image\'s title decides for it.',
              ),
              trailing: DropdownButton<ImageTheming>(
                value: state.imageTheming,
                onChanged: (v) => v == null ? null : state.setImageTheming(v),
                items: const [
                  DropdownMenuItem(value: ImageTheming.off, child: Text('As they are')),
                  DropdownMenuItem(value: ImageTheming.invert, child: Text('Inverted')),
                ],
              ),
            ),
            if (Device.backgroundSyncSupported)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sync while the app is closed'),
                subtitle: Text(
                  Device.isAndroid
                      ? 'Notebooks with automatic sync, when there is a network connection'
                      : 'Notebooks with automatic sync, with a systemd user timer',
                ),
                trailing: DropdownButton<int>(
                  value: state.backgroundSync,
                  onChanged: (m) async {
                    if (m == null) return;
                    try {
                      await state.setBackgroundSync(m);
                    } catch (e) {
                      setState(() => _error = errorText(e));
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Off')),
                    DropdownMenuItem(value: 15, child: Text('15 min')),
                    DropdownMenuItem(value: 30, child: Text('30 min')),
                    DropdownMenuItem(value: 60, child: Text('1 hour')),
                    DropdownMenuItem(value: 360, child: Text('6 hours')),
                  ],
                ),
              )
            else
              Text(
                'The server syncs in the background when started with -sync-every.',
                style: theme.textTheme.bodySmall,
              ),
            section('Backup and import'),
            Text(
              'All notebooks with their remotes, the SSH keys and these preferences, '
              'to set up another device or restore this one.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => exportSettings(context),
                  icon: const Icon(Icons.upload_file_outlined),
                  label: const Text('Export settings'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => importSettings(context),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Import settings'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Notes from a Google Keep export (Google Takeout), with labels, checklists, colours, '
              'pinned and archived notes, into “${_nb.name}”.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _busy || state.checkedOut != null ? null : () => importKeep(context),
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
