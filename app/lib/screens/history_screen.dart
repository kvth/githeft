import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/bytes_image.dart';
import '../widgets/file_drop.dart' show isImageName;
import '../widgets/note_actions.dart';
import '../widgets/note_preview.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import '../widgets/notebook_files.dart' show formatSize, showImage;
import '../markdown/code_highlight.dart' show monoFont, monoFallback;

/// The first seven characters of a commit hash, as git shows them.
String shortHash(String hash) => hash.length > 7 ? hash.substring(0, 7) : hash;

/// Opens a page on the notebook's git host in the browser.
void openWeb(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// "Open on GitHub", or on whatever host the notebook is; [what] names
/// the page, like "the commit".
String openOnLabel(BuildContext context, [String what = '']) {
  final name = AppScope.read(context).current?.webName ?? '';
  return ['Open', if (what.isNotEmpty) what, 'on', name.isEmpty ? 'the git host' : name].join(' ');
}

/// Leaves the history and the notes it opened for the notes list, which
/// shows what a checkout or restore did.
void _backToNotes(BuildContext context) => Navigator.popUntil(context, (route) => route.isFirst);

/// Shows the notebook as it was at a commit, after asking.
Future<void> browseCommit(BuildContext context, Commit commit) async {
  final state = AppScope.read(context);
  try {
    await state.checkout(commit.hash);
    if (context.mounted) _backToNotes(context);
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

/// Makes the whole notebook as it was at a commit again, in a new commit.
Future<void> restoreNotebook(BuildContext context, Commit commit) async {
  final state = AppScope.read(context);
  final yes = await confirm(
    context,
    title: 'Restore this version?',
    text:
        'All notes and files become as they were on ${formatDateTime(fromUnix(commit.time))}, in a new commit '
        'that syncs like any change. Nothing is lost: the current version stays in the history.',
    action: 'Restore',
  );
  if (!yes || !context.mounted) return;
  try {
    final changed = await state.restore(commit.hash);
    if (!context.mounted) return;
    _backToNotes(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          changed.isEmpty
              ? 'The notebook already was like that'
              : 'Restored ${changed.length == 1 ? '1 file' : '${changed.length} files'} as of ${shortHash(commit.hash)}',
        ),
      ),
    );
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

/// Brings back one file as it was at a commit, in a new commit.
Future<bool> restoreFile(BuildContext context, String hash, String path, {required String when}) async {
  final state = AppScope.read(context);
  final yes = await confirm(
    context,
    title: 'Restore “${p.posix.basename(path)}”?',
    text:
        'The file becomes as it was $when, in a new commit. The current version stays in the history.'
        '${state.checkedOut != null ? ' The notebook goes back to its latest version first.' : ''}',
    action: 'Restore',
  );
  if (!yes || !context.mounted) return false;
  try {
    final changed = await state.restore(hash, [path]);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(changed.isEmpty ? 'The file already was like that' : 'Restored $path')));
    }
    return true;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

/// The commits of the open notebook, or of one file, newest first.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.path});

  /// Only the commits that changed this file.
  final String? path;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _commits = <Commit>[];
  bool _more = false, _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool older = false}) async {
    final state = AppScope.read(context);
    setState(() => _loading = true);
    try {
      final res = await state.api.listCommits(
        ListCommitsRequest(notebookId: state.current!.id, path: widget.path ?? '', offset: older ? _commits.length : 0),
      );
      if (!mounted) return;
      setState(() {
        if (!older) _commits.clear();
        _commits.addAll(res.commits);
        _more = res.more;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _open(Commit c) {
    final path = widget.path;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => path == null ? CommitScreen(hash: c.hash) : FileChangeScreen(commit: c, path: path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final nb = state.current!;
    final shown = state.checkedOut?.hash;
    final path = widget.path;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('History'),
            Text(
              path ?? nb.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          if (path != null)
            IconButton(
              tooltip: 'This version',
              icon: const Icon(Icons.description_outlined),
              onPressed: () {
                final latest = _commits.firstOrNull;
                if (latest == null) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FileVersionScreen(path: path, commit: latest),
                  ),
                );
              },
            ),
          if (path == null && nb.webUrl.isNotEmpty)
            IconButton(
              tooltip: openOnLabel(context),
              icon: const Icon(Icons.open_in_new),
              onPressed: () => openWeb(nb.webUrl),
            ),
        ],
        bottom: _loading
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _commits.length + 1,
          itemBuilder: (context, i) {
            if (i == _commits.length) {
              if (_error != null) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                );
              }
              if (_more) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: _loading ? null : () => _load(older: true),
                      child: const Text('Older commits'),
                    ),
                  ),
                );
              }
              if (_commits.isEmpty && !_loading) {
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(child: Text(path == null ? 'No commits yet' : 'No commits of this file yet')),
                );
              }
              return const SizedBox(height: 24);
            }
            final c = _commits[i];
            return CommitTile(commit: c, shown: c.hash == shown, onTap: () => _open(c));
          },
        ),
      ),
    );
  }
}

/// A commit in a list: its message, author, time and hash.
class CommitTile extends StatelessWidget {
  const CommitTile({super.key, required this.commit, required this.onTap, this.shown = false});

  final Commit commit;
  final VoidCallback onTap;

  /// The notebook shows this commit right now.
  final bool shown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = commit;
    return ListTile(
      leading: Icon(
        shown
            ? Icons.history
            : c.local
            ? Icons.cloud_upload_outlined
            : (c.parents.length > 1 ? Icons.merge : Icons.commit),
        color: shown ? theme.colorScheme.primary : null,
      ),
      title: Text(c.subject.isEmpty ? '(no message)' : c.subject, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          c.author.name,
          formatDateTime(fromUnix(c.time)),
          shortHash(c.hash),
          if (shown) 'shown now',
          if (c.local) 'not synced yet',
        ].where((s) => s.isNotEmpty).join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      selected: shown,
      onTap: onTap,
    );
  }
}

/// One commit: its message and the files it changed, with ways to look at
/// or bring back the notebook as it was then.
class CommitScreen extends StatefulWidget {
  const CommitScreen({super.key, required this.hash});

  final String hash;

  @override
  State<CommitScreen> createState() => _CommitScreenState();
}

class _CommitScreenState extends State<CommitScreen> {
  GetCommitResponse? _res;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.getCommit(GetCommitRequest(notebookId: state.current!.id, hash: widget.hash));
      if (mounted) setState(() => _res = res);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final res = _res;
    final c = res?.commit;
    final shown = state.checkedOut?.hash == widget.hash;
    return Scaffold(
      appBar: AppBar(
        title: Text('Commit ${shortHash(widget.hash)}'),
        actions: [
          if (c != null && c.webUrl.isNotEmpty)
            IconButton(
              tooltip: openOnLabel(context),
              icon: const Icon(Icons.open_in_new),
              onPressed: () => openWeb(c.webUrl),
            ),
        ],
      ),
      body: _error != null
          ? Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
            )
          : c == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: SelectionArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.subject.isEmpty ? '(no message)' : c.subject, style: theme.textTheme.titleLarge),
                        if (c.body.isNotEmpty) ...[const SizedBox(height: 8), Text(c.body)],
                        const SizedBox(height: 12),
                        Text(
                          c.author.email.isEmpty ? c.author.name : '${c.author.name} <${c.author.email}>',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(formatDateTime(fromUnix(c.time)), style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                c.hash,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFamily: monoFont,
                                  fontFamilyFallback: monoFallback,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Copy hash',
                              visualDensity: VisualDensity.compact,
                              iconSize: 18,
                              icon: const Icon(Icons.copy),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: c.hash));
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(const SnackBar(content: Text('Commit hash copied')));
                              },
                            ),
                          ],
                        ),
                        if (c.parents.length > 1)
                          Text(
                            'Merge of ${c.parents.length} versions; the changes are those to the first.',
                            style: theme.textTheme.bodySmall,
                          ),
                        if (c.local)
                          Text(
                            'Made here and not synced yet.',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (shown)
                        FilledButton.icon(
                          onPressed: () async {
                            try {
                              await state.checkout(null);
                              if (context.mounted) _backToNotes(context);
                            } catch (e) {
                              if (context.mounted) showError(context, e);
                            }
                          },
                          icon: const Icon(Icons.update),
                          label: const Text('Back to the latest version'),
                        )
                      else
                        FilledButton.tonalIcon(
                          onPressed: () => browseCommit(context, c),
                          icon: const Icon(Icons.history),
                          label: const Text('Browse this version'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => restoreNotebook(context, c),
                        icon: const Icon(Icons.restore),
                        label: const Text('Restore this version'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    res!.files.length == 1 ? '1 file changed' : '${res.files.length} files changed',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                for (final f in res.files)
                  FileChangeTile(
                    change: f,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FileChangeScreen(commit: c, path: f.path),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Green for added lines, red for removed ones, readable in both themes.
Color _added(ThemeData theme) => Colors.green.withValues(alpha: theme.brightness == Brightness.dark ? 0.25 : 0.15);
Color _removed(ThemeData theme) =>
    theme.colorScheme.error.withValues(alpha: theme.brightness == Brightness.dark ? 0.25 : 0.12);
Color _addedText(ThemeData theme) =>
    theme.brightness == Brightness.dark ? Colors.green.shade300 : Colors.green.shade800;

/// A file a commit changed, with how many lines it added and removed.
class FileChangeTile extends StatelessWidget {
  const FileChangeTile({super.key, required this.change, required this.onTap});

  final FileChange change;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = change;
    final (icon, color, what) = switch (f.type) {
      ChangeType.CHANGE_TYPE_ADDED => (Icons.add_circle_outline, _addedText(theme), 'Added'),
      ChangeType.CHANGE_TYPE_DELETED => (Icons.remove_circle_outline, theme.colorScheme.error, 'Deleted'),
      ChangeType.CHANGE_TYPE_RENAMED => (Icons.drive_file_rename_outline, null, 'Moved from ${f.oldPath}'),
      _ => (Icons.edit_outlined, null, 'Changed'),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(f.path, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(what, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: f.binary
          ? const Text('binary')
          : Text.rich(
              TextSpan(
                children: [
                  if (f.additions > 0)
                    TextSpan(
                      text: '+${f.additions}',
                      style: TextStyle(color: _addedText(theme)),
                    ),
                  if (f.additions > 0 && f.deletions > 0) const TextSpan(text: ' '),
                  if (f.deletions > 0)
                    TextSpan(
                      text: '−${f.deletions}',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
      onTap: onTap,
    );
  }
}

enum _Side { changes, after, before }

/// What a commit did to one file: the changed lines, or the file as it was
/// after and before it.
class FileChangeScreen extends StatefulWidget {
  const FileChangeScreen({super.key, required this.commit, required this.path});

  final Commit commit;
  final String path;

  @override
  State<FileChangeScreen> createState() => _FileChangeScreenState();
}

class _FileChangeScreenState extends State<FileChangeScreen> {
  GetFileDiffResponse? _diff;
  String? _error;
  bool _whole = false, _raw = false;
  _Side _side = _Side.changes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.getFileDiff(
        GetFileDiffRequest(
          notebookId: state.current!.id,
          hash: widget.commit.hash,
          path: widget.path,
          wholeFile: _whole,
        ),
      );
      if (mounted) setState(() => _diff = res);
    } catch (e) {
      // A merge that kept the first version, for one: there is still the
      // file as it was.
      if (mounted) {
        setState(() {
          _error = errorText(e);
          _side = _Side.after;
        });
      }
    }
  }

  String get _parent => widget.commit.parents.firstOrNull ?? '';

  FileChange? get _change => _diff?.change;

  bool get _deleted => _change?.type == ChangeType.CHANGE_TYPE_DELETED;
  bool get _added => _change?.type == ChangeType.CHANGE_TYPE_ADDED;

  /// The path before the commit.
  String get _oldPath => _change?.oldPath.isNotEmpty == true ? _change!.oldPath : widget.path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final change = _change;
    final when = formatDateTime(fromUnix(widget.commit.time));
    final note = !isImageName(widget.path);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.posix.basename(widget.path), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${shortHash(widget.commit.hash)} · $when',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          if (_side != _Side.changes && note)
            IconButton(
              tooltip: _raw ? 'Preview' : 'Text',
              icon: Icon(_raw ? Icons.visibility_outlined : Icons.code),
              onPressed: () => setState(() => _raw = !_raw),
            ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              switch (v) {
                case 'whole':
                  setState(() => _whole = !_whole);
                  await _load();
                case 'restore':
                  if (await restoreFile(context, widget.commit.hash, widget.path, when: 'after this commit ($when)') &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                case 'restore-before':
                  if (await restoreFile(context, _parent, _oldPath, when: 'before this commit') && context.mounted) {
                    Navigator.pop(context);
                  }
                case 'history':
                  Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(path: widget.path)));
                case 'commit':
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: widget.commit.hash)));
                case 'web':
                  openWeb(change!.webUrl);
              }
            },
            itemBuilder: (context) => [
              if (change != null && !change.binary)
                CheckedPopupMenuItem(value: 'whole', checked: _whole, child: const Text('Show the whole file')),
              if (!_deleted) const PopupMenuItem(value: 'restore', child: Text('Restore this version')),
              if (!_added && _parent.isNotEmpty)
                const PopupMenuItem(value: 'restore-before', child: Text('Restore the version before')),
              const PopupMenuItem(value: 'history', child: Text('History of this file')),
              const PopupMenuItem(value: 'commit', child: Text('Whole commit')),
              if (change != null && change.webUrl.isNotEmpty)
                PopupMenuItem(value: 'web', child: Text(openOnLabel(context))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<_Side>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: _Side.changes, label: const Text('Changes'), enabled: _error == null),
                ButtonSegment(value: _Side.after, label: const Text('After'), enabled: !_deleted),
                ButtonSegment(value: _Side.before, label: const Text('Before'), enabled: !_added && _parent.isNotEmpty),
              ],
              selected: {_side},
              onSelectionChanged: (s) => setState(() => _side = s.first),
            ),
          ),
          if (change?.type == ChangeType.CHANGE_TYPE_RENAMED)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Moved from ${change!.oldPath}', style: theme.textTheme.bodySmall),
            ),
          Expanded(
            child: switch (_side) {
              _Side.after => FileVersionView(path: widget.path, commit: widget.commit.hash, raw: _raw),
              _Side.before => FileVersionView(path: _oldPath, commit: _parent, raw: _raw),
              _Side.changes => _changes(theme),
            },
          ),
        ],
      ),
    );
  }

  Widget _changes(ThemeData theme) {
    final diff = _diff;
    if (_error != null) return Center(child: Text(_error!));
    if (diff == null) return const Center(child: CircularProgressIndicator());
    if (isImageName(widget.path)) {
      // Before and after, one below the other.
      Widget side(String label, String path, String commit) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          SizedBox(
            height: 280,
            child: FileVersionView(path: path, commit: commit),
          ),
          const SizedBox(height: 16),
        ],
      );
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_added && _parent.isNotEmpty) side('Before', _oldPath, _parent),
          if (!_deleted) side('After', widget.path, widget.commit.hash),
        ],
      );
    }
    if (diff.change.binary) {
      return const Center(child: Text('A file that is not text changed.'));
    }
    if (diff.lines.isEmpty) {
      return Center(
        child: Text(
          diff.change.type == ChangeType.CHANGE_TYPE_RENAMED ? 'Only moved, not changed.' : 'No changes in the text.',
        ),
      );
    }
    return DiffView(
      lines: diff.lines,
      onExpand: () {
        setState(() => _whole = true);
        _load();
      },
    );
  }
}

/// Changed lines in green and red with their line numbers before and after.
class DiffView extends StatelessWidget {
  const DiffView({super.key, required this.lines, this.onExpand});

  final List<DiffLine> lines;

  /// Shows the unchanged lines left out.
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mono = theme.textTheme.bodyMedium!.copyWith(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: 13,
      height: 1.4,
    );
    final dim = mono.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 11);
    Widget number(int n) => SizedBox(
      width: 34,
      child: Text(n == 0 ? '' : '$n', style: dim, textAlign: TextAlign.right),
    );
    return SelectionArea(
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: lines.length,
        itemBuilder: (context, i) {
          final l = lines[i];
          if (l.kind == DiffLineKind.DIFF_LINE_KIND_SKIPPED) {
            return InkWell(
              onTap: onExpand,
              child: Container(
                color: theme.colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                child: Text(
                  l.skipped == 1 ? '⋯ 1 unchanged line' : '⋯ ${l.skipped} unchanged lines',
                  style: dim.copyWith(fontSize: 12),
                ),
              ),
            );
          }
          final (bg, sign) = switch (l.kind) {
            DiffLineKind.DIFF_LINE_KIND_ADDED => (_added(theme), '+'),
            DiffLineKind.DIFF_LINE_KIND_REMOVED => (_removed(theme), '−'),
            _ => (null, ' '),
          };
          return Container(
            color: bg,
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                number(l.oldLine),
                number(l.newLine),
                SizedBox(
                  width: 20,
                  child: Text(sign, style: mono, textAlign: TextAlign.center),
                ),
                Expanded(child: Text(l.text, style: mono)),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A file as it was at a commit: notes rendered or as text, images, and
/// the size of anything else.
class FileVersionView extends StatelessWidget {
  const FileVersionView({super.key, required this.path, required this.commit, this.raw = false});

  final String path, commit;

  /// Notes as their text instead of rendered.
  final bool raw;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final nb = state.current!;
    final theme = Theme.of(context);
    return FutureBuilder<GetFileResponse>(
      future: NoteImage.fetch(context, nb.id, path, commit: commit),
      builder: (context, snap) {
        if (snap.hasError) {
          NoteImage.forget(nb.id, path, commit: commit);
          return Center(
            child: Padding(padding: const EdgeInsets.all(24), child: Text(errorText(snap.error!))),
          );
        }
        final data = snap.data?.data;
        if (data == null) return const Center(child: CircularProgressIndicator());
        if (isImageName(path)) {
          final image = BytesImage(data, mimeType: snap.data!.mimeType);
          return GestureDetector(
            onTap: () => showImage(context, title: p.posix.basename(path), image: image),
            child: Center(child: image),
          );
        }
        final binary = data.take(8000).contains(0);
        if (binary) {
          return Center(child: Text('${p.posix.basename(path)}, ${formatSize(data.length)}'));
        }
        final text = utf8.decode(data, allowMalformed: true);
        final ext = p.posix.extension(path).toLowerCase();
        final isNote = nb.noteExtensions.contains(ext) && ext != '.txt';
        if (raw || !isNote) {
          return SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(fontFamily: monoFont, fontFamilyFallback: monoFallback),
                ),
              ],
            ),
          );
        }
        final folder = p.posix.dirname(path) == '.' ? '' : p.posix.dirname(path);
        return NotePreview(
          notebookId: nb.id,
          folder: folder,
          commit: commit,
          text: text,
          backlinks: const [],
          onOpenNote: (_) {},
          onOpenLink: (target) => _openLink(context, target),
        );
      },
    );
  }

  /// Links to other notes open them as they were at the same commit.
  Future<void> _openLink(BuildContext context, String target) async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.resolveLink(
        ResolveLinkRequest(notebookId: state.current!.id, fromPath: path, target: target),
      );
      if (!context.mounted) return;
      if (res.path.isEmpty) {
        showError(context, 'No note “${Uri.decodeComponent(target)}”');
        return;
      }
      // The commit shown right now is known in full, with its time.
      final shown = state.checkedOut;
      final commitInfo = shown?.hash == commit ? shown! : Commit(hash: commit);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FileVersionScreen(path: res.path, commit: commitInfo),
        ),
      );
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }
}

/// A note or file as it was at a commit, read only: what opens while the
/// notebook shows an older version.
class FileVersionScreen extends StatefulWidget {
  const FileVersionScreen({super.key, required this.path, required this.commit});

  final String path;

  /// Only the hash is needed; the time shows when known.
  final Commit commit;

  @override
  State<FileVersionScreen> createState() => _FileVersionScreenState();
}

class _FileVersionScreenState extends State<FileVersionScreen> {
  bool _raw = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.commit;
    final when = c.time > 0 ? formatDateTime(fromUnix(c.time)) : shortHash(c.hash);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.posix.basename(widget.path), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              'As of $when · read only',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          if (!isImageName(widget.path))
            IconButton(
              tooltip: _raw ? 'Preview' : 'Text',
              icon: Icon(_raw ? Icons.visibility_outlined : Icons.code),
              onPressed: () => setState(() => _raw = !_raw),
            ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              switch (v) {
                case 'history':
                  Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(path: widget.path)));
                case 'restore':
                  if (await restoreFile(context, c.hash, widget.path, when: 'as of $when') && context.mounted) {
                    Navigator.pop(context);
                  }
                case 'web':
                  openWeb(c.webUrl);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'history', child: Text('History of this file')),
              const PopupMenuItem(value: 'restore', child: Text('Restore this version')),
              if (c.webUrl.isNotEmpty) PopupMenuItem(value: 'web', child: Text(openOnLabel(context, 'the commit'))),
            ],
          ),
        ],
      ),
      body: FileVersionView(path: widget.path, commit: c.hash, raw: _raw),
    );
  }
}
