import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../state.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;

/// user@host:path or ssh://…
bool isSshUrl(String url) => url.startsWith('ssh://') || RegExp(r'^[\w.-]+@[\w.-]+:').hasMatch(url.trim());

/// The type of the key and its name, like "Ed25519 · githeft@Android".
String sshKeyName(SshKey k) {
  final type = switch (k.type) {
    SshKeyType.SSH_KEY_TYPE_ED25519 => 'Ed25519',
    SshKeyType.SSH_KEY_TYPE_RSA => 'RSA',
    _ => k.publicKey.split(' ').first,
  };
  return k.name.isEmpty ? type : '$type · ${k.name}';
}

/// The names of the notebooks that sign in with the key.
List<String> sshKeyUsers(SshKey k, List<Notebook> notebooks, {String? except}) => [
  for (final n in notebooks)
    if (n.id != except && n.hasRemote() && n.remote.authType == AuthType.AUTH_TYPE_SSH && n.remote.sshKeyId == k.id)
      n.name,
];

/// What the device is to a git host: Android, Linux or web.
String deviceName() => Device.isAndroid ? 'Android' : (Device.isLinux ? 'Linux' : 'web');

/// The name new keys get, like "githeft@Android".
String newSshKeyName() => 'githeft@${deviceName()}';

/// The values of a [RemoteForm].
class RemoteFormController extends ChangeNotifier {
  RemoteFormController([Remote? remote]) {
    url.text = remote?.url ?? '';
    username.text = remote?.username ?? '';
    branch.text = remote?.branch ?? '';
    keyId = remote?.sshKeyId ?? '';
    hasStoredPassword = remote?.passwordStored ?? false;
    url.addListener(notifyListeners);
  }

  final url = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  final branch = TextEditingController();
  String keyId = '';
  SshKey? key;
  bool hasStoredPassword = false;

  bool get ssh => isSshUrl(url.text);

  Remote toRemote() {
    final u = url.text.trim();
    return Remote(
      url: u,
      authType: ssh
          ? AuthType.AUTH_TYPE_SSH
          : (username.text.isNotEmpty || password.text.isNotEmpty || hasStoredPassword)
          ? AuthType.AUTH_TYPE_HTTPS
          : AuthType.AUTH_TYPE_NONE,
      sshKeyId: ssh ? keyId : '',
      username: ssh ? '' : username.text.trim(),
      password: ssh ? '' : password.text,
      branch: branch.text.trim(),
    );
  }

  void setKey(SshKey k) {
    key = k;
    keyId = k.id;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in [url, username, password, branch]) {
      c.dispose();
    }
    super.dispose();
  }
}

/// Clone URL plus credentials: an SSH key for SSH URLs, user name and
/// password or token for HTTPS. The SSH key can be one already on the
/// device, which other notebooks may use too.
class RemoteForm extends StatefulWidget {
  const RemoteForm({super.key, required this.controller, this.notebookId, this.branch = true});

  final RemoteFormController controller;

  /// Asks for the branch; not for a backup remote, which gets the
  /// notebook's.
  final bool branch;

  /// The notebook being edited, left out of the notebooks a key is used by.
  final String? notebookId;

  @override
  State<RemoteForm> createState() => _RemoteFormState();
}

class _RemoteFormState extends State<RemoteForm> {
  bool _busy = false;
  bool _showPassword = false;
  List<SshKey> _saved = [];

  RemoteFormController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.addListener(_changed);
    if (c.keyId.isNotEmpty && c.key == null) _loadKey();
    _loadSaved();
  }

  @override
  void dispose() {
    c.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _loadKey() async {
    try {
      c.setKey(await AppScope.read(context).api.getSshKey(GetSshKeyRequest(id: c.keyId)));
    } catch (_) {
      // The key is gone; the user has to pick a new one.
      c.keyId = '';
      _changed();
    }
  }

  Future<void> _loadSaved() async {
    try {
      final res = await AppScope.read(context).api.listSshKeys(ListSshKeysRequest());
      if (mounted) setState(() => _saved = res.keys);
    } catch (_) {
      // Without the list, a key can still be generated or added.
    }
  }

  Future<void> _generate(SshKeyType type) async {
    setState(() => _busy = true);
    try {
      final key = await AppScope.read(
        context,
      ).api.generateSshKey(GenerateSshKeyRequest(type: type, comment: newSshKeyName()));
      c.setKey(key);
    } catch (e) {
      _snack(errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final imported = await showDialog<SshKey>(context: context, builder: (_) => const ImportKeyDialog());
    if (imported != null) c.setKey(imported);
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Where the git host takes deploy keys, for the common hosts.
  Uri? _deployKeyPage() {
    final m = RegExp(r'^(?:ssh://)?[\w.-]+@([\w.-]+)[:/](?:\d+/)?(.+?)(?:\.git)?/?$').firstMatch(c.url.text.trim());
    if (m == null) return null;
    final host = m.group(1)!, repo = m.group(2)!;
    return switch (host) {
      'github.com' => Uri.parse('https://github.com/$repo/settings/keys/new'),
      'gitlab.com' => Uri.parse('https://gitlab.com/$repo/-/settings/repository#js-deploy-keys-settings'),
      'codeberg.org' => Uri.parse('https://codeberg.org/$repo/settings/keys'),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ssh = c.ssh;
    final url = c.url.text.trim();
    final notebooks = AppScope.of(context).notebooks;
    final others = c.key == null ? const <String>[] : sshKeyUsers(c.key!, notebooks, except: widget.notebookId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: c.url,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Clone URL',
            hintText: 'https://github.com/you/notes.git',
            helperText: 'HTTPS (https://…) or SSH (git@host:you/notes.git)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        if (url.isNotEmpty && ssh) ...[
          Text('SSH key', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (c.key == null) ...[
            Text(
              _saved.isEmpty
                  ? 'Githeft signs in with an SSH key. Generate one on this device, or use a key you already have.'
                  : 'Githeft signs in with an SSH key. Pick one on this device, generate a new one, or add a key '
                        'you already have.',
              style: theme.textTheme.bodyMedium,
            ),
            for (final k in _saved)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.key),
                title: Text(sshKeyName(k)),
                subtitle: Text(() {
                  final users = sshKeyUsers(k, notebooks, except: widget.notebookId);
                  return '${k.fingerprint}\n${users.isEmpty ? 'Not used' : 'Used by ${users.join(', ')}'}';
                }()),
                isThreeLine: true,
                onTap: () => c.setKey(k),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _generate(SshKeyType.SSH_KEY_TYPE_ED25519),
                  icon: _busy
                      ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.key),
                  label: const Text('Generate key'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : () => _generate(SshKeyType.SSH_KEY_TYPE_RSA),
                  child: const Text('Generate RSA key'),
                ),
                OutlinedButton(onPressed: _busy ? null : _import, child: const Text('Add existing key')),
              ],
            ),
          ] else ...[
            Text(
              others.isEmpty
                  ? 'Add this public key to the repository as a deploy key with write access '
                        '(or to your account\'s SSH keys):'
                  : 'This key is also used by ${others.join(', ')}. GitHub, GitLab and Codeberg take a deploy key '
                        'for one repository only: to sign in to several with it, add it to your account\'s SSH '
                        'keys instead.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                c.key!.publicKey,
                style: const TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback, fontSize: 12),
              ),
            ),
            const SizedBox(height: 4),
            Text('${sshKeyName(c.key!)} · ${c.key!.fingerprint}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: c.key!.publicKey));
                    _snack('Public key copied');
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy key'),
                ),
                if (_deployKeyPage() case final page? when others.isEmpty)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(page, mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open deploy keys page'),
                  ),
                TextButton(
                  onPressed: () {
                    c.key = null;
                    c.keyId = '';
                    _changed();
                    _loadSaved();
                  },
                  child: const Text('Use another key'),
                ),
              ],
            ),
          ],
        ],
        if (url.isNotEmpty && !ssh) ...[
          TextField(
            controller: c.username,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'User name',
              helperText: 'Can stay empty with an access token',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: c.password,
            obscureText: !_showPassword,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Password or access token',
              helperText: c.hasStoredPassword
                  ? 'Leave empty to keep the stored one'
                  : 'GitHub, GitLab and Codeberg want a token with read and write access to the repository',
              helperMaxLines: 3,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
        ],
        if (url.isNotEmpty && widget.branch) ...[
          const SizedBox(height: 12),
          TextField(
            controller: c.branch,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Branch',
              helperText:
                  'Empty: the repository\'s default branch. Changing it later switches the notebook to that '
                  'branch, and creates it if needed.',
              helperMaxLines: 3,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
    );
  }
}

/// Adds a private key the user already has; returns the stored key, which
/// is the one already on the device if it was added before.
class ImportKeyDialog extends StatefulWidget {
  const ImportKeyDialog({super.key});

  @override
  State<ImportKeyDialog> createState() => _ImportKeyDialogState();
}

class _ImportKeyDialogState extends State<ImportKeyDialog> {
  final _key = TextEditingController();
  final _passphrase = TextEditingController();
  final _name = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _key.dispose();
    _passphrase.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Private key');
    if (file != null) _key.text = String.fromCharCodes(await file.readAsBytes());
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final key = await AppScope.read(context).api.importSshKey(
        ImportSshKeyRequest(privateKey: _key.text, passphrase: _passphrase.text, name: _name.text.trim()),
      );
      if (mounted) Navigator.pop(context, key);
    } catch (e) {
      setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add existing SSH key'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _key,
              minLines: 4,
              maxLines: 8,
              autocorrect: false,
              style: const TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback, fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'Private key',
                hintText: '-----BEGIN OPENSSH PRIVATE KEY-----',
                border: OutlineInputBorder(),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.file_open),
                label: const Text('Load from file'),
              ),
            ),
            TextField(
              controller: _passphrase,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Passphrase (if any)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name (optional)',
                hintText: 'e.g. GitHub account',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Add key')),
      ],
    );
  }
}
