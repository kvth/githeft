import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/file_drop.dart' show isImageName;
import '../widgets/file_view.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_preview.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import '../markdown/code_highlight.dart' show monoFont, monoFallback;
import 'compare_screen.dart';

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

/// Takes back what a commit changed, in a new commit.
Future<void> undoCommit(BuildContext context, Commit commit) async {
  final state = AppScope.read(context);
  final yes = await confirm(
    context,
    title: 'Undo this commit?',
    text:
        'What “${commit.subject}” changed is taken back, in a new commit that syncs like any change. '
        'What changed since stays. The commit itself stays in the history.'
        '${state.checkedOut != null ? ' The notebook goes back to its latest version first.' : ''}',
    action: 'Undo',
  );
  if (!yes || !context.mounted) return;
  try {
    final changed = await state.revert(commit.hash);
    if (!context.mounted) return;
    _backToNotes(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          changed.isEmpty
              ? 'It was undone already'
              : 'Undid ${shortHash(commit.hash)}: ${changed.length == 1 ? changed.single : '${changed.length} files'}',
        ),
      ),
    );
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

/// Brings back one file as it was at a commit, in a new commit; under the
/// name [to] when it had another one then.
Future<bool> restoreFile(BuildContext context, String hash, String path, {required String when, String? to}) async {
  final state = AppScope.read(context);
  if (to == path) to = null;
  final yes = await confirm(
    context,
    title: 'Restore “${p.posix.basename(to ?? path)}”?',
    text:
        'The file becomes as it was $when, in a new commit. The current version stays in the history.'
        '${state.checkedOut != null ? ' The notebook goes back to its latest version first.' : ''}',
    action: 'Restore',
  );
  if (!yes || !context.mounted) return false;
  try {
    final changed = await state.restore(hash, [path], to);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(changed.isEmpty ? 'The file already was like that' : 'Restored ${to ?? path}')),
      );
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

  /// The history on this device ends before the remote's.
  bool _shallow = false;
  String? _error;

  /// The commits unfolded to show their changes, and the changes loaded.
  final _expanded = <String>{};
  final _changes = <String, Future<List<FileDiff>>>{};

  /// The version picked to compare with the next one tapped.
  Commit? _compareFrom;

  /// Only the commits Githeft made, or only those made by hand.
  CommitOrigin _origin = CommitOrigin.COMMIT_ORIGIN_UNSPECIFIED;

  /// Finding a text in the history: the field shows while [_searching];
  /// [_found] is null until a search ran.
  bool _searching = false;
  final _query = TextEditingController();
  List<HistoryMatch>? _found;
  String _foundQuery = '';
  int _searchOffset = 0;
  bool _searchMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// Brings older commits from the remote: [commits] more, or all.
  Future<void> _fetchHistory(int commits) async {
    final state = AppScope.read(context);
    setState(() => _loading = true);
    try {
      await state.api.fetchHistory(
        FetchHistoryRequest(notebookId: state.current!.id, commits: commits),
        options: state.long,
      );
      if (mounted) await _load();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e);
          _loading = false;
        });
      }
    }
  }

  /// Looks for the text in the field, or with [further] in the next older
  /// commits.
  Future<void> _search({bool further = false}) async {
    final query = further ? _foundQuery : _query.text.trim();
    if (query.isEmpty) return;
    final state = AppScope.read(context);
    setState(() => _loading = true);
    try {
      final res = await state.api.searchHistory(
        SearchHistoryRequest(
          notebookId: state.current!.id,
          query: query,
          path: widget.path ?? '',
          offset: further ? _searchOffset : 0,
        ),
        options: state.long,
      );
      if (!mounted) return;
      setState(() {
        _found = [if (further) ...?_found, ...res.matches];
        _foundQuery = query;
        _searchOffset = res.nextOffset;
        _searchMore = res.more;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _closeSearch() => setState(() {
    _searching = false;
    _found = null;
    _query.clear();
  });

  /// A line found, with the text marked.
  Widget _foundLine(ThemeData theme, String line) {
    final lower = line.toLowerCase(), needle = _foundQuery.toLowerCase();
    final spans = <TextSpan>[];
    var at = 0;
    // Lowering may change lengths: only mark when it did not.
    if (lower.length == line.length) {
      for (var i = lower.indexOf(needle); i >= 0 && needle.isNotEmpty; i = lower.indexOf(needle, at)) {
        spans.add(TextSpan(text: line.substring(at, i)));
        spans.add(
          TextSpan(
            text: line.substring(i, i + needle.length),
            style: TextStyle(backgroundColor: theme.colorScheme.tertiaryContainer, fontWeight: FontWeight.w600),
          ),
        );
        at = i + needle.length;
      }
    }
    spans.add(TextSpan(text: line.substring(at)));
    return Text.rich(TextSpan(children: spans), maxLines: 2, overflow: TextOverflow.ellipsis);
  }

  Widget _searchResults(ThemeData theme) {
    final found = _found!;
    return ListView(
      children: [
        for (final m in found)
          ListTile(
            leading: m.after > m.before
                ? Icon(Icons.add_circle_outline, color: _addedText(theme))
                : Icon(Icons.remove_circle_outline, color: theme.colorScheme.error),
            title: m.line.isEmpty ? Text(m.path) : _foundLine(theme, m.line),
            subtitle: Text(
              [
                m.after > m.before ? 'came in' : 'went out',
                m.commit.subject,
                formatDateTime(fromUnix(m.commit.time)),
                if (widget.path == null || m.path != widget.path) m.path,
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FileChangeScreen(commit: m.commit, path: m.path, currentPath: widget.path),
              ),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ),
        if (_searchMore)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: OutlinedButton(
                onPressed: _loading ? null : () => _search(further: true),
                child: Text(found.isEmpty ? 'Not found yet: look further back' : 'Look further back'),
              ),
            ),
          )
        else if (found.isEmpty && !_loading)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text('“$_foundQuery” never came in or went out in the history')),
          ),
      ],
    );
  }

  Future<void> _load({bool older = false}) async {
    final state = AppScope.read(context);
    setState(() => _loading = true);
    try {
      final res = await state.api.listCommits(
        ListCommitsRequest(
          notebookId: state.current!.id,
          path: widget.path ?? '',
          offset: older ? _commits.length : 0,
          origin: _origin,
        ),
      );
      if (!mounted) return;
      setState(() {
        if (!older) {
          _commits.clear();
          _changes.clear();
        }
        _commits.addAll(res.commits);
        _more = res.more;
        _shallow = res.shallow;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Compares the picked version with [c], or with null the latest.
  void _compareWith(Commit? c) {
    final picked = _compareFrom!;
    setState(() => _compareFrom = null);
    if (c?.hash == picked.hash) return;
    // The older one first.
    final pickedOlder = c == null || _commits.indexOf(picked) > _commits.indexOf(c);
    final (from, to) = pickedOlder ? (picked, c) : (c, picked);
    final path = widget.path;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => path == null
            ? CompareScreen(from: from.hash, to: to?.hash ?? '')
            : FileCompareScreen(
                from: from.hash,
                to: to?.hash ?? '',
                path: to == null ? path : _pathAt(to)!,
                oldPath: _pathAt(from)!,
              ),
      ),
    );
  }

  /// The file's path at the commit, which differs before a rename.
  String? _pathAt(Commit c) => widget.path == null || c.path.isEmpty ? widget.path : c.path;

  void _open(Commit c) {
    final path = _pathAt(c);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => path == null
            ? CommitScreen(hash: c.hash)
            : FileChangeScreen(commit: c, path: path, currentPath: widget.path),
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
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _searching ? BackButton(onPressed: _closeSearch) : null,
          title: _searching
              ? TextField(
                  controller: _query,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: path == null ? 'Find text in the history' : 'Find text in its history',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _search(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('History'),
                    Text(
                      [
                        path ?? nb.name,
                        if (_origin == CommitOrigin.COMMIT_ORIGIN_APP) 'auto commits',
                        if (_origin == CommitOrigin.COMMIT_ORIGIN_MANUAL) 'manual commits',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
          actions: [
            IconButton(
              tooltip: _searching ? 'Find' : 'Find text in the history',
              icon: const Icon(Icons.search),
              onPressed: _searching ? _search : () => setState(() => _searching = true),
            ),
            if (!_searching)
              PopupMenuButton<CommitOrigin>(
                tooltip: 'Which commits',
                icon: Icon(
                  _origin == CommitOrigin.COMMIT_ORIGIN_UNSPECIFIED ? Icons.filter_list : Icons.filter_list_alt,
                ),
                onSelected: (o) {
                  setState(() {
                    _origin = o;
                    _expanded.clear();
                    _compareFrom = null;
                  });
                  _load();
                },
                itemBuilder: (_) => [
                  for (final (o, icon, label) in const [
                    (CommitOrigin.COMMIT_ORIGIN_UNSPECIFIED, Icons.commit, 'All commits'),
                    (CommitOrigin.COMMIT_ORIGIN_APP, autoCommitIcon, 'Auto: made by Githeft'),
                    (CommitOrigin.COMMIT_ORIGIN_MANUAL, manualCommitIcon, 'Manual: made by hand'),
                  ])
                    PopupMenuItem(
                      value: o,
                      child: MenuEntry(icon, label, checked: o == _origin),
                    ),
                ],
              ),
            if (path != null && !_searching)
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
            if (path == null && nb.webUrl.isNotEmpty && !_searching)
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
        bottomNavigationBar: _compareFrom == null
            ? null
            : Material(
                color: theme.colorScheme.secondaryContainer,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                    child: Row(
                      children: [
                        Expanded(child: Text('Compare ${shortHash(_compareFrom!.hash)} with the version you tap, or')),
                        TextButton(onPressed: () => _compareWith(null), child: const Text('Now')),
                        IconButton(
                          tooltip: 'Cancel',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _compareFrom = null),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        body: _found != null
            ? _searchResults(theme)
            : RefreshIndicator(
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
                      if (_shallow) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                'The older history is not on this device: the notebook was cloned with only '
                                'the recent commits.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  OutlinedButton(
                                    onPressed: _loading ? null : () => _fetchHistory(100),
                                    child: const Text('Fetch 100 more'),
                                  ),
                                  TextButton(
                                    onPressed: _loading ? null : () => _fetchHistory(0),
                                    child: const Text('Fetch all'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }
                      if (_commits.isEmpty && !_loading) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(switch (_origin) {
                              CommitOrigin.COMMIT_ORIGIN_APP => 'No commits made by Githeft',
                              CommitOrigin.COMMIT_ORIGIN_MANUAL => 'No commits made by hand',
                              _ => path == null ? 'No commits yet' : 'No commits of this file yet',
                            }),
                          ),
                        );
                      }
                      return const SizedBox(height: 24);
                    }
                    final c = _commits[i];
                    final expanded = _expanded.contains(c.hash);
                    final tile = CommitTile(
                      commit: c,
                      shown: c.hash == shown,
                      wholeNotebook: path == null,
                      expanded: expanded,
                      picked: c.hash == _compareFrom?.hash,
                      onTap: _compareFrom != null
                          ? () => _compareWith(c)
                          : () => setState(() => expanded ? _expanded.remove(c.hash) : _expanded.add(c.hash)),
                      onLongPress: () => setState(() => _compareFrom = c),
                    );
                    void unfold() => setState(() => _expanded.add(c.hash));
                    if (!expanded) {
                      if (c.files == 0) return tile;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          tile,
                          if (isSmall(c, oneFile: path != null))
                            ChangesPreview(
                              changes: _changes[c.hash] ??= loadChanges(context, c, _pathAt(c)),
                              oneFile: path != null,
                              onTap: unfold,
                            )
                          else
                            ShowMore(onPressed: unfold),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        tile,
                        InlineChanges(
                          commit: c,
                          oneFile: path != null,
                          changes: _changes[c.hash] ??= loadChanges(context, c, _pathAt(c)),
                          onOpen: () => _open(c),
                        ),
                        const Divider(height: 1),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }
}

const autoCommitIcon = Icons.smart_toy_outlined, manualCommitIcon = Icons.person_outline;

/// Whether Githeft made the commit or someone by hand, as a word and an
/// icon; manual commits stand out.
InlineSpan commitOrigin(ThemeData theme, Commit c) {
  final manual = c.origin == CommitOrigin.COMMIT_ORIGIN_MANUAL;
  final color = manual ? theme.colorScheme.tertiary : theme.colorScheme.onSurfaceVariant;
  return TextSpan(
    children: [
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.only(right: 3),
          child: Icon(manual ? manualCommitIcon : autoCommitIcon, size: 14, color: color),
        ),
      ),
      TextSpan(
        text: manual ? 'manual' : 'auto',
        style: TextStyle(color: color, fontWeight: manual ? FontWeight.w600 : null),
      ),
    ],
  );
}

/// A commit in a list: its message, author, time and hash, whether Githeft
/// made it, and how many lines it changed.
class CommitTile extends StatelessWidget {
  const CommitTile({
    super.key,
    required this.commit,
    required this.onTap,
    this.onLongPress,
    this.shown = false,
    this.wholeNotebook = true,
    this.expanded,
    this.picked = false,
  });

  final Commit commit;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Picked to compare with another version.
  final bool picked;

  /// The notebook shows this commit right now.
  final bool shown;

  /// In the history of the notebook, not of one file: tells how many files
  /// changed.
  final bool wholeNotebook;

  /// Unfolds to show the changes: whether it is unfolded.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = commit;
    final expanded = this.expanded;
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
      subtitle: Text.rich(
        TextSpan(
          children: [
            if (c.origin != CommitOrigin.COMMIT_ORIGIN_UNSPECIFIED) ...[
              commitOrigin(theme, c),
              const TextSpan(text: ' · '),
            ],
            TextSpan(
              text: [
                c.author.name,
                formatDateTime(fromUnix(c.time)),
                shortHash(c.hash),
                if (wholeNotebook && c.files > 1) '${c.files} files',
                if (shown) 'shown now',
                if (c.local) 'not synced yet',
              ].where((s) => s.isNotEmpty).join(' · '),
            ),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LineCounts(additions: c.additions, deletions: c.deletions),
          if (expanded != null) ...[const SizedBox(width: 4), Icon(expanded ? Icons.expand_less : Icons.expand_more)],
        ],
      ),
      selected: shown || picked,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// How many lines were added and removed, in green and red.
class LineCounts extends StatelessWidget {
  const LineCounts({super.key, required this.additions, required this.deletions});

  final int additions, deletions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          if (additions > 0)
            TextSpan(
              text: '+$additions',
              style: TextStyle(color: _addedText(theme)),
            ),
          if (additions > 0 && deletions > 0) const TextSpan(text: ' '),
          if (deletions > 0)
            TextSpan(
              text: '−$deletions',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }
}

/// A file a commit changed and its changed lines; none for files that are
/// no text, or when there are too many files to show them all.
typedef FileDiff = ({FileChange change, List<DiffLine>? lines, String? error});

/// What unfolding a commit in the history shows of it.
const _inlineFiles = 10, _inlineLines = 200;

/// Loads the changes of a commit to show them unfolded in the history: of
/// [path] only, or of the first files it changed.
Future<List<FileDiff>> loadChanges(BuildContext context, Commit commit, String? path) async {
  final state = AppScope.read(context);
  final id = state.current!.id;
  Future<FileDiff> diff(String file, [FileChange? change]) async {
    try {
      final res = await state.api.getFileDiff(GetFileDiffRequest(notebookId: id, hash: commit.hash, path: file));
      return (change: res.change, lines: res.change.binary ? null : res.lines, error: null);
    } catch (e) {
      return (change: change ?? FileChange(path: file), lines: null, error: errorText(e));
    }
  }

  if (path != null) return [await diff(path)];
  final res = await state.api.getCommit(GetCommitRequest(notebookId: id, hash: commit.hash));
  var shown = 0;
  return Future.wait([
    for (final f in res.files)
      if (!f.binary && !isImageName(f.path) && shown++ < _inlineFiles)
        diff(f.path, f)
      else
        Future.value((change: f, lines: null, error: null)),
  ]);
}

/// The changes of a commit unfolded in the history: each file's changed
/// lines, and a button for the whole commit or change.
class InlineChanges extends StatelessWidget {
  const InlineChanges({
    super.key,
    required this.commit,
    required this.changes,
    required this.onOpen,
    this.oneFile = false,
  });

  final Commit commit;

  /// In the history of one file: shows its lines without its name.
  final bool oneFile;

  final Future<List<FileDiff>> changes;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dim = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return FutureBuilder<List<FileDiff>>(
      future: changes,
      builder: (context, snap) {
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(errorText(snap.error!), style: TextStyle(color: theme.colorScheme.error)),
          );
        }
        final files = snap.data;
        if (files == null) {
          return const Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 12), child: LinearProgressIndicator());
        }
        Widget note(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(text, style: dim),
        );
        return SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in files) ...[
                if (!oneFile)
                  FileChangeTile(
                    change: f.change,
                    dense: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FileChangeScreen(commit: commit, path: f.change.path),
                      ),
                    ),
                  ),
                ?_file(context, f, note),
              ],
              if (files.isEmpty) note('No files changed.'),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                  child: TextButton(onPressed: onOpen, child: Text(oneFile ? 'Open the change' : 'Open the commit')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// What [f] shows below its name: its changed lines, or why there are
  /// none.
  Widget? _file(BuildContext context, FileDiff f, Widget Function(String) note) {
    if (f.error case final error?) return note(error);
    final lines = f.lines;
    if (lines == null) return oneFile && f.change.binary ? note('A file that is not text changed.') : null;
    if (lines.isNotEmpty) return _lines(context, lines);
    return note(
      f.change.type == ChangeType.CHANGE_TYPE_RENAMED ? 'Only moved, not changed.' : 'No changes in the text.',
    );
  }

  Widget _lines(BuildContext context, List<DiffLine> lines) {
    final style = DiffStyle(Theme.of(context));
    final more = lines.length - _inlineLines;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines.take(_inlineLines)) style.line(l),
          if (more > 0)
            InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                child: Text(more == 1 ? '⋯ 1 more line' : '⋯ $more more lines', style: style.dim),
              ),
            ),
        ],
      ),
    );
  }
}

/// How small a commit is to show its changed lines in the history before
/// it is unfolded.
const _previewLines = 8, _previewFiles = 3;

/// Whether a commit shows its changed lines in the history before it is
/// unfolded; in the history of one file, only when lines of it changed.
bool isSmall(Commit c, {bool oneFile = false}) {
  final lines = c.additions + c.deletions;
  return lines <= _previewLines && c.files <= _previewFiles && (lines > 0 || !oneFile);
}

/// The added and removed lines of a diff, with null where unchanged lines
/// between them are left out.
List<DiffLine?> changedLines(List<DiffLine> lines) {
  final out = <DiffLine?>[];
  var gap = false;
  for (final l in lines) {
    if (l.kind != DiffLineKind.DIFF_LINE_KIND_ADDED && l.kind != DiffLineKind.DIFF_LINE_KIND_REMOVED) {
      gap = true;
      continue;
    }
    if (gap && out.isNotEmpty) out.add(null);
    out.add(l);
    gap = false;
  }
  return out;
}

/// The changed lines of a small commit under it in the history, without
/// the unchanged lines around them; tapping them unfolds the commit.
class ChangesPreview extends StatelessWidget {
  const ChangesPreview({super.key, required this.changes, required this.onTap, this.oneFile = false});

  final Future<List<FileDiff>> changes;
  final VoidCallback onTap;

  /// In the history of one file: shows its lines without its name.
  final bool oneFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = DiffStyle(theme);
    return FutureBuilder<List<FileDiff>>(
      future: changes,
      builder: (context, snap) {
        if (snap.hasError) return ShowMore(onPressed: onTap);
        final files = snap.data;
        if (files == null) return const SizedBox(height: 8);
        return InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(56, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final f in files) ...[
                  if (!oneFile) _name(theme, f.change),
                  for (final l in changedLines(f.lines ?? const []))
                    l == null ? Text('⋯', style: style.dim) : style.line(l, numbers: false, maxLines: 3),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _name(ThemeData theme, FileChange f) {
    final (icon, color, _) = changeLook(theme, f);
    final dim = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color ?? dim),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              [
                f.path,
                if (f.type == ChangeType.CHANGE_TYPE_RENAMED) 'moved from ${f.oldPath}',
                if (f.binary) 'binary',
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: dim),
            ),
          ),
        ],
      ),
    );
  }
}

/// Unfolds a commit in the history that is too big to show its lines
/// right away.
class ShowMore extends StatelessWidget {
  const ShowMore({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // The icon lines up with the commit's message.
      padding: const EdgeInsetsDirectional.fromSTEB(44, 0, 16, 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: onPressed,
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
          icon: const Icon(Icons.expand_more, size: 18),
          label: const Text('Show more'),
        ),
      ),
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
                        if (c.origin != CommitOrigin.COMMIT_ORIGIN_UNSPECIFIED)
                          Text.rich(
                            TextSpan(
                              children: [
                                commitOrigin(theme, c),
                                TextSpan(
                                  text: switch (c.origin) {
                                    CommitOrigin.COMMIT_ORIGIN_APP => ': made by Githeft',
                                    _ when c.hasCommitter() => ': made by hand, committed by ${c.committer.name}',
                                    _ => ': made by hand, outside Githeft',
                                  },
                                ),
                              ],
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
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
                      if (c.parents.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => undoCommit(context, c),
                          icon: const Icon(Icons.undo),
                          label: const Text('Undo this commit'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => CompareScreen(from: c.hash))),
                        icon: const Icon(Icons.compare_arrows),
                        label: const Text('Compare with now'),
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

/// The icon, its color and the words for what a commit did to a file.
(IconData, Color?, String) changeLook(ThemeData theme, FileChange f) => switch (f.type) {
  ChangeType.CHANGE_TYPE_ADDED => (Icons.add_circle_outline, _addedText(theme), 'Added'),
  ChangeType.CHANGE_TYPE_DELETED => (Icons.remove_circle_outline, theme.colorScheme.error, 'Deleted'),
  ChangeType.CHANGE_TYPE_RENAMED => (Icons.drive_file_rename_outline, null, 'Moved from ${f.oldPath}'),
  _ => (Icons.edit_outlined, null, 'Changed'),
};

/// A file a commit changed, with how many lines it added and removed.
class FileChangeTile extends StatelessWidget {
  const FileChangeTile({super.key, required this.change, required this.onTap, this.dense = false});

  final FileChange change;
  final VoidCallback onTap;

  /// Smaller, under a commit unfolded in the history.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = change;
    final (icon, color, what) = changeLook(theme, f);
    return ListTile(
      dense: dense,
      visualDensity: dense ? VisualDensity.compact : null,
      leading: Icon(icon, color: color, size: dense ? 20 : null),
      title: Text(f.path, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(what, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: f.binary ? const Text('binary') : LineCounts(additions: f.additions, deletions: f.deletions),
      onTap: onTap,
    );
  }
}

enum _Side { changes, after, before }

/// What a commit did to one file: the changed lines, or the file as it was
/// after and before it.
class FileChangeScreen extends StatefulWidget {
  const FileChangeScreen({super.key, required this.commit, required this.path, this.currentPath});

  final Commit commit;

  /// The file at the commit.
  final String path;

  /// The file's name now, when it is shown from its history: restoring
  /// brings it back under that name.
  final String? currentPath;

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
    final note = isRenderedNote(context, widget.path);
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
                  if (await restoreFile(
                        context,
                        widget.commit.hash,
                        widget.path,
                        when: 'after this commit ($when)',
                        to: widget.currentPath,
                      ) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                case 'restore-before':
                  if (await restoreFile(
                        context,
                        _parent,
                        _oldPath,
                        when: 'before this commit',
                        to: widget.currentPath,
                      ) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                case 'history':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HistoryScreen(path: widget.currentPath ?? widget.path)),
                  );
                case 'compare':
                  await compareWithNow(
                    context,
                    widget.commit,
                    widget.currentPath ?? widget.path,
                    pathThen: widget.path,
                  );
                case 'commit':
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: widget.commit.hash)));
                case 'web':
                  openWeb(change!.webUrl);
              }
            },
            itemBuilder: (context) => [
              if (change != null && !change.binary)
                PopupMenuItem(
                  value: 'whole',
                  child: MenuEntry(Icons.unfold_more, 'Show the whole file', checked: _whole),
                ),
              if (!_deleted)
                const PopupMenuItem(value: 'restore', child: MenuEntry(Icons.restore, 'Restore this version')),
              if (!_added && _parent.isNotEmpty)
                const PopupMenuItem(
                  value: 'restore-before',
                  child: MenuEntry(Icons.settings_backup_restore_outlined, 'Restore the version before'),
                ),
              const PopupMenuItem(value: 'history', child: MenuEntry(Icons.history, 'History of this file')),
              const PopupMenuItem(value: 'compare', child: MenuEntry(Icons.compare_arrows, 'Compare with now')),
              const PopupMenuItem(value: 'commit', child: MenuEntry(Icons.commit, 'Whole commit')),
              if (change != null && change.webUrl.isNotEmpty)
                PopupMenuItem(value: 'web', child: MenuEntry(Icons.public, openOnLabel(context))),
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
    final style = DiffStyle(Theme.of(context));
    return SelectionArea(
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: lines.length,
        itemBuilder: (context, i) => style.line(lines[i], onExpand: onExpand),
      ),
    );
  }
}

/// How a line of a diff looks: monospaced, green or red, with its line
/// numbers before and after.
class DiffStyle {
  DiffStyle(this.theme)
    : mono = theme.textTheme.bodyMedium!.copyWith(
        fontFamily: monoFont,
        fontFamilyFallback: monoFallback,
        fontSize: 13,
        height: 1.4,
      ) {
    dim = mono.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 11);
  }

  final ThemeData theme;
  final TextStyle mono;
  late final TextStyle dim;

  Widget _number(int n) => SizedBox(
    width: 34,
    child: Text(n == 0 ? '' : '$n', style: dim, textAlign: TextAlign.right),
  );

  /// [l] in a row; unchanged lines left out show how many, and [onExpand]
  /// on tapping them. Without [numbers], no line numbers; with [maxLines],
  /// long lines are cut short.
  Widget line(DiffLine l, {VoidCallback? onExpand, bool numbers = true, int? maxLines}) {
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
          if (numbers) ...[_number(l.oldLine), _number(l.newLine)],
          SizedBox(
            width: 20,
            child: Text(sign, style: mono, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text(
              l.text,
              style: mono,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether a file is a note that shows rendered, with a button to see its
/// text instead.
bool isRenderedNote(BuildContext context, String path) {
  final ext = p.posix.extension(path).toLowerCase();
  return AppScope.read(context).current!.noteExtensions.contains(ext) && ext != '.txt';
}

/// A file as it was at a commit: notes rendered or as text, and other
/// files as FileContentView shows them.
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
        final ext = p.posix.extension(path).toLowerCase();
        final isNote = nb.noteExtensions.contains(ext) && ext != '.txt';
        if (!isNote || !looksLikeText(data)) {
          return FileContentView(name: p.posix.basename(path), data: data, mimeType: snap.data!.mimeType);
        }
        final text = utf8.decode(data, allowMalformed: true);
        if (raw) {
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
      final linked = res.path.isNotEmpty ? res.path : res.file;
      if (linked.isEmpty) {
        showError(context, 'No note “${Uri.decodeComponent(target)}”');
        return;
      }
      // The commit shown right now is known in full, with its time.
      final shown = state.checkedOut;
      final commitInfo = shown?.hash == commit ? shown! : Commit(hash: commit);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FileVersionScreen(path: linked, commit: commitInfo),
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
          if (isRenderedNote(context, widget.path))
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
                case 'compare':
                  await compareWithNow(context, c, widget.path);
                case 'restore':
                  if (await restoreFile(context, c.hash, widget.path, when: 'as of $when') && context.mounted) {
                    Navigator.pop(context);
                  }
                case 'web':
                  openWeb(c.webUrl);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'history', child: MenuEntry(Icons.history, 'History of this file')),
              const PopupMenuItem(value: 'compare', child: MenuEntry(Icons.compare_arrows, 'Compare with now')),
              const PopupMenuItem(value: 'restore', child: MenuEntry(Icons.restore, 'Restore this version')),
              if (c.webUrl.isNotEmpty)
                PopupMenuItem(value: 'web', child: MenuEntry(Icons.public, openOnLabel(context, 'the commit'))),
            ],
          ),
        ],
      ),
      body: FileVersionView(path: widget.path, commit: c.hash, raw: _raw),
    );
  }
}
