import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../state.dart';
import '../widgets/remote_form.dart' show ImportKeyDialog, newSshKeyName, sshKeyName, sshKeyUsers;
import '../widgets/settings_transfer.dart';
import 'code_languages_screen.dart';
import 'notebook_settings_screen.dart';
import 'setup_screen.dart' show AuthorFields, SetupScreen;
import 'spelling_screen.dart';

/// Settings of the app rather than of one notebook: how it looks and
/// edits, syncing while it is closed, the author new notebooks start with,
/// the SSH keys and host keys, and a backup of all of it. Each notebook's
/// own settings are in NotebookSettingsScreen.
class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  final _authorName = TextEditingController();
  final _authorEmail = TextEditingController();
  List<SshKey>? _keys;
  List<HostKey>? _hostKeys;
  String? _error;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    AuthorFields.prefill(_authorName, _authorEmail).then((_) {
      for (final c in [_authorName, _authorEmail]) {
        c.addListener(() => AuthorFields.remember(_authorName.text.trim(), _authorEmail.text.trim()));
      }
    });
    _loadKeys();
  }

  @override
  void dispose() {
    _authorName.dispose();
    _authorEmail.dispose();
    super.dispose();
  }

  Future<void> _loadKeys() async {
    final api = AppScope.read(context).api;
    try {
      final keys = await api.listSshKeys(ListSshKeysRequest());
      final hosts = await api.listHostKeys(ListHostKeysRequest());
      if (!mounted) return;
      setState(() {
        _keys = keys.keys;
        _hostKeys = hosts.keys;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<bool> _confirm(String title, String text, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
          ],
        ),
      ) ==
      true;

  Future<void> _deleteKey(SshKey k) async {
    final api = AppScope.read(context).api;
    if (!await _confirm(
      'Delete the SSH key?',
      '${sshKeyName(k)}\n${k.fingerprint}\n\nThe key is deleted from this device and cannot be brought back. '
          'Git hosts that have it as a deploy key keep it until you remove it there.',
      'Delete',
    )) {
      return;
    }
    try {
      await api.deleteSshKey(DeleteSshKeyRequest(id: k.id));
      _snack('SSH key deleted');
    } catch (e) {
      _snack(errorText(e));
    }
    await _loadKeys();
  }

  Future<void> _forgetHost(HostKey k) async {
    final api = AppScope.read(context).api;
    if (!await _confirm(
      'Forget the host key of ${k.host}?',
      'The next connection accepts the key ${k.host} presents then. Do this only after the server\'s key '
          'changed for a known reason.',
      'Forget',
    )) {
      return;
    }
    try {
      await api.forgetHostKey(ForgetHostKeyRequest(host: k.host));
      _snack('Host key forgotten');
    } catch (e) {
      _snack(errorText(e));
    }
    await _loadKeys();
  }

  Future<void> _generateKey(SshKeyType type) async {
    final api = AppScope.read(context).api;
    setState(() => _generating = true);
    SshKey? k;
    try {
      k = await api.generateSshKey(GenerateSshKeyRequest(type: type, comment: newSshKeyName()));
      await _loadKeys();
    } catch (e) {
      _snack(errorText(e));
    } finally {
      if (mounted) setState(() => _generating = false);
    }
    if (k != null && mounted) await _renameKey(k, title: 'Name the new key');
  }

  Future<void> _importKey() async {
    final k = await showDialog<SshKey>(context: context, builder: (_) => const ImportKeyDialog());
    if (k == null) return;
    if (_keys?.any((old) => old.id == k.id) ?? false) _snack('The key is already on this device');
    await _loadKeys();
  }

  Future<void> _renameKey(SshKey k, {String title = 'Rename the SSH key'}) async {
    final api = AppScope.read(context).api;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(title: title, name: k.name),
    );
    if (name == null || name == k.name) return;
    try {
      await api.renameSshKey(RenameSshKeyRequest(id: k.id, name: name));
    } catch (e) {
      _snack(errorText(e));
    }
    await _loadKeys();
  }

  static const _lineHeights = [1.2, 1.35, 1.5, 1.75, 2.0];
  static const _wrapColumns = [0, 72, 80, 100, 120];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(title, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
    );
    Widget toggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('For the app on this device and all its notebooks.', style: small),
          section('Appearance'),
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
          section('Editing'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Font'),
            subtitle: const Text('Of the text in the editor; code and tables stay in monospace'),
            trailing: DropdownButton<EditorFont>(
              value: state.editorFont,
              onChanged: (v) => v == null ? null : state.setEditorFont(v),
              items: const [
                DropdownMenuItem(value: EditorFont.sans, child: Text('Sans serif')),
                DropdownMenuItem(value: EditorFont.serif, child: Text('Serif')),
                DropdownMenuItem(value: EditorFont.mono, child: Text('Monospace')),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Text size'),
            subtitle: const Text('Also Ctrl and + or − in the editor, Ctrl+0 back to 16'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  tooltip: 'Smaller',
                  onPressed: state.editorFontSize > AppState.minFontSize
                      ? () => state.setEditorFontSize(state.editorFontSize - 1)
                      : null,
                ),
                SizedBox(width: 28, child: Text('${state.editorFontSize.round()}', textAlign: TextAlign.center)),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Bigger',
                  onPressed: state.editorFontSize < AppState.maxFontSize
                      ? () => state.setEditorFontSize(state.editorFontSize + 1)
                      : null,
                ),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Line spacing'),
            subtitle: const Text('How high the lines are, as a multiple of the text size'),
            trailing: DropdownButton<double>(
              value: _lineHeights.contains(state.editorLineHeight)
                  ? state.editorLineHeight
                  : AppState.defaultLineHeight,
              onChanged: (v) => v == null ? null : state.setEditorLineHeight(v),
              items: [
                for (final h in _lineHeights)
                  DropdownMenuItem(value: h, child: Text(h == AppState.defaultLineHeight ? '$h (normal)' : '$h')),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Wrap lines'),
            subtitle: const Text('Long lines go on below, at the edge or after a number of characters'),
            trailing: DropdownButton<int>(
              value: _wrapColumns.contains(state.wrapColumn) ? state.wrapColumn : 0,
              onChanged: (v) => v == null ? null : state.setWrapColumn(v),
              items: [
                for (final c in _wrapColumns)
                  DropdownMenuItem(value: c, child: Text(c == 0 ? 'At the edge' : 'After $c')),
              ],
            ),
          ),
          toggle(
            'Line numbers',
            'Beside the lines of notes and text files; folded lines are skipped',
            state.lineNumbers,
            state.setLineNumbers,
          ),
          Container(
            margin: const EdgeInsets.only(top: 4, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'The quick brown fox jumps over the lazy dog.\nZwölf Boxkämpfer jagen Viktor quer über den Sylter Deich.',
              style: state.editorStyle(theme.textTheme.bodyLarge!),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Images while writing'),
            subtitle: const Text('Below their links in the text; the arrow beside one shows or hides it'),
            trailing: DropdownButton<EditorImages>(
              value: state.editorImages,
              onChanged: (v) => v == null ? null : state.setEditorImages(v),
              items: const [
                DropdownMenuItem(value: EditorImages.shown, child: Text('Shown')),
                DropdownMenuItem(value: EditorImages.folded, child: Text('Hidden')),
                DropdownMenuItem(value: EditorImages.off, child: Text('Off')),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Code block languages'),
            subtitle: Text(
              state.codeLanguages.isEmpty
                  ? 'Holding the code block button offers only other languages'
                  : 'Holding the code block button offers ${state.codeLanguages.take(5).join(', ')}'
                        '${state.codeLanguages.length > 5 ? ', …' : ''}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CodeLanguagesScreen())),
          ),
          toggle(
            'Close brackets',
            'Typing ( [ or ` adds the closing one; typing * _ ~ = ( [ ` or quotes over selected text wraps it.',
            state.autoPair,
            state.setAutoPair,
          ),
          if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)
            toggle(
              'Keyboard on tapping the text',
              'Off: tapping the text only moves the cursor, the keyboard button at the start of the toolbar '
                  'opens the keyboard. Holding that button switches this too.',
              state.keyboardOnTap,
              state.setKeyboardOnTap,
            ),
          toggle(
            'Preview beside the editor',
            'On wide screens, the editor and the preview side by side',
            state.splitView,
            state.setSplitView,
          ),
          toggle(
            'Document map',
            'The whole note in small beside the text in place of the scroll bar, as code editors show it: '
                'drag it or tap it to get somewhere',
            state.documentMap,
            state.setDocumentMap,
          ),
          toggle(
            'Word count',
            'The number of words below the text while writing; the editor\'s menu has more counts',
            state.wordCount,
            state.setWordCount,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Spelling'),
            subtitle: Text(state.spellCheck ? 'Languages, dictionaries and the notebook\'s words' : 'Not checked'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpellingScreen())),
          ),
          toggle(
            'Markdown checks',
            'Mistakes like skipped heading levels, mixed bullets or ** bold ** with spaces get a yellow wavy line, '
                'as markdownlint finds them. A .markdownlint.yaml in the notebook chooses the rules.',
            state.markdownChecks,
            state.setMarkdownChecks,
          ),
          toggle(
            'Scroll the preview with the text',
            'The preview beside the editor follows the text, and the text the preview; '
                'switching between the text and the preview keeps the place',
            state.scrollTogether,
            state.setScrollTogether,
          ),
          toggle(
            'Checked items to the bottom',
            'Checklists list checked items below the others',
            state.checkedToBottom,
            state.setCheckedToBottom,
          ),
          toggle(
            'Link previews',
            'Title and image of web pages linked in notes. The app fetches each linked page to get them.',
            state.linkPreviews,
            state.setLinkPreviews,
          ),
          toggle(
            'Show hidden files',
            'Folders list files and folders whose names start with a dot, like .gitignore and .github. '
                'Never .git and the trash.',
            state.showHidden,
            state.setShowHidden,
          ),
          section('Sync'),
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
                    _snack(errorText(e));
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
            Text('The server syncs in the background when started with -sync-every.', style: small),
          const SizedBox(height: 8),
          Text('Whether a notebook syncs automatically is in its settings.', style: small),
          section('Notebooks'),
          for (final n in state.notebooks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(n.id == state.current?.id ? Icons.book : Icons.book_outlined),
              title: Text(n.name),
              subtitle: Text(
                n.hasRemote() ? n.remote.url : 'Only on this device',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => NotebookSettingsScreen(notebookId: n.id))),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.add),
            title: const Text('Add notebook'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SetupScreen())),
          ),
          section('New notebooks'),
          Text(
            'New notebooks start with this author for their commits; each notebook can have its own '
            'in its settings.',
            style: small,
          ),
          const SizedBox(height: 12),
          AuthorFields(name: _authorName, email: _authorEmail),
          section('SSH keys'),
          Text(
            'The keys notebooks sign in to their remotes with. One key can serve several notebooks: pick it '
            'in their remote settings. A key no notebook uses can be deleted.',
            style: small,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          if (_keys case final keys?) ...[
            if (keys.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('No keys yet.', style: small),
              ),
            for (final k in keys) _keyTile(k, state.notebooks),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _generating ? null : () => _generateKey(SshKeyType.SSH_KEY_TYPE_ED25519),
                icon: _generating
                    ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.key),
                label: const Text('Generate key'),
              ),
              OutlinedButton(
                onPressed: _generating ? null : () => _generateKey(SshKeyType.SSH_KEY_TYPE_RSA),
                child: const Text('Generate RSA key'),
              ),
              OutlinedButton(onPressed: _importKey, child: const Text('Add existing key')),
            ],
          ),
          section('Host keys'),
          Text(
            'The keys of SSH servers, remembered the first time Githeft connects to them. A server that '
            'presents another key later is refused until its old key is forgotten here.',
            style: small,
          ),
          if (_hostKeys case final hosts?) ...[
            if (hosts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('No host keys yet.', style: small),
              ),
            for (final k in hosts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.dns_outlined),
                title: Text(k.host),
                subtitle: Text('${k.type}\n${k.fingerprint}'),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Forget',
                  onPressed: () => _forgetHost(k),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
          ],
          section('Backup and import'),
          Text(
            'All notebooks with their remotes, the SSH keys and these settings, to set up another device '
            'or restore this one.',
            style: small,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => exportSettings(context),
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Export settings'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await importSettings(context);
                  if (!mounted) return;
                  await AuthorFields.prefill(_authorName, _authorEmail);
                  await _loadKeys();
                },
                icon: const Icon(Icons.download_outlined),
                label: const Text('Import settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _keyTile(SshKey k, List<Notebook> notebooks) {
    final users = sshKeyUsers(k, notebooks);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.key),
      title: Text(sshKeyName(k)),
      subtitle: Text('${k.fingerprint}\n${users.isEmpty ? 'Not used' : 'Used by ${users.join(', ')}'}'),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(tooltip: 'Rename', onPressed: () => _renameKey(k), icon: const Icon(Icons.edit_outlined)),
          IconButton(
            tooltip: 'Copy public key',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: k.publicKey));
              _snack('Public key copied');
            },
            icon: const Icon(Icons.copy),
          ),
          IconButton(
            tooltip: users.isEmpty ? 'Delete' : 'In use',
            onPressed: users.isEmpty ? () => _deleteKey(k) : null,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

/// Asks for a key's name.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.name});

  final String title;
  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.name.length);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _name,
      autofocus: true,
      decoration: const InputDecoration(
        labelText: 'Name',
        hintText: 'e.g. GitHub account',
        helperText: 'The comment of the public key',
        border: OutlineInputBorder(),
      ),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
