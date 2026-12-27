import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import 'history_screen.dart';

/// How a version reads in titles: a branch's name, "now" for the latest,
/// else a commit's short hash.
String versionLabel(String rev) => rev.isEmpty
    ? 'now'
    : RegExp(r'^[0-9a-f]{8,40}$').hasMatch(rev)
    ? rev.substring(0, 7)
    : rev;

/// What differs between two versions of the open notebook: commits,
/// branches or the latest version (an empty [to] or [from]).
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, required this.from, this.to = ''});

  final String from, to;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late String _from = widget.from, _to = widget.to;
  CompareVersionsResponse? _res;
  String? _error;

  /// The lists of commits only one side has, unfolded past the first few.
  final _unfolded = <bool>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    setState(() {
      _res = null;
      _error = null;
    });
    try {
      final res = await state.api.compareVersions(
        CompareVersionsRequest(notebookId: state.current!.id, from: _from, to: _to),
        options: state.long,
      );
      if (mounted) setState(() => _res = res);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  /// The commits only [rev] has, the first few until unfolded.
  List<Widget> _onlyIn(ThemeData theme, String rev, List<Commit> commits, bool more, {required bool toSide}) {
    if (commits.isEmpty) return const [];
    const few = 3;
    final unfolded = _unfolded.contains(toSide);
    final shown = unfolded ? commits : commits.take(few);
    final count = more ? '${commits.length}+' : '${commits.length}';
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Text(
          'Only in ${versionLabel(rev)}: $count ${commits.length == 1 && !more ? 'commit' : 'commits'}',
          style: theme.textTheme.titleSmall,
        ),
      ),
      for (final c in shown)
        CommitTile(
          commit: c,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: c.hash))),
        ),
      if (!unfolded && commits.length > few)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton(
              onPressed: () => setState(() => _unfolded.add(toSide)),
              child: Text(more ? 'Show the latest ${commits.length}' : 'Show all ${commits.length}'),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final res = _res;
    Widget version(String label, String rev, Commit c) => ListTile(
      dense: true,
      leading: Text(label, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
      title: Text(
        rev.isNotEmpty && rev != c.hash && !c.hash.startsWith(rev) ? '$rev: ${c.subject}' : c.subject,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text('${shortHash(c.hash)} · ${formatDateTime(fromUnix(c.time))}${rev.isEmpty ? ' · now' : ''}'),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: c.hash))),
    );
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Compare'),
            Text(
              '${versionLabel(_from)} → ${versionLabel(_to)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'The other way round',
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              final from = _from;
              _from = _to;
              _to = from;
              _unfolded.clear();
              _load();
            },
          ),
        ],
      ),
      body: res == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
            )
          : ListView(
              children: [
                version('From', _from, res.from),
                version('To', _to, res.to),
                const Divider(),
                ..._onlyIn(theme, _to, res.onlyTo, res.moreOnlyTo, toSide: true),
                ..._onlyIn(theme, _from, res.onlyFrom, res.moreOnlyFrom, toSide: false),
                if (res.onlyFrom.isNotEmpty || res.onlyTo.isNotEmpty) const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(switch (res.files.length) {
                    0 => 'No differences',
                    1 => '1 file differs',
                    final n => '$n files differ',
                  }, style: theme.textTheme.titleSmall),
                ),
                for (final f in res.files)
                  FileChangeTile(
                    change: f,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FileCompareScreen(from: _from, to: _to, path: f.path, oldPath: f.oldPath),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// One file in two versions, line by line.
class FileCompareScreen extends StatefulWidget {
  const FileCompareScreen({super.key, required this.from, this.to = '', required this.path, this.oldPath = ''});

  /// Versions as for [CompareScreen].
  final String from, to;

  /// The file in [to], and in [from] when it had another path there.
  final String path, oldPath;

  @override
  State<FileCompareScreen> createState() => _FileCompareScreenState();
}

class _FileCompareScreenState extends State<FileCompareScreen> {
  GetFileDiffResponse? _diff;
  String? _error;
  bool _whole = false;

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
          // The latest version is the branch's.
          from: widget.from.isEmpty ? state.branch : widget.from,
          hash: widget.to,
          path: widget.path,
          oldPath: widget.oldPath == widget.path ? '' : widget.oldPath,
          wholeFile: _whole,
        ),
      );
      if (mounted) setState(() => _diff = res);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final diff = _diff;
    final moved = widget.oldPath.isNotEmpty && widget.oldPath != widget.path;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.posix.basename(widget.path), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${versionLabel(widget.from)} → ${versionLabel(widget.to)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _whole ? 'Only the changes' : 'The whole file',
            icon: Icon(_whole ? Icons.unfold_less : Icons.unfold_more),
            onPressed: () {
              setState(() => _whole = !_whole);
              _load();
            },
          ),
        ],
      ),
      body: diff == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (moved)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text('Was ${widget.oldPath}', style: theme.textTheme.bodySmall),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: LineCounts(additions: diff.change.additions, deletions: diff.change.deletions),
                ),
                Expanded(
                  child: diff.change.binary
                      ? const Center(child: Text('No text to compare'))
                      : diff.lines.isEmpty
                      ? const Center(child: Text('The same in both'))
                      : DiffView(
                          lines: diff.lines,
                          onExpand: _whole
                              ? null
                              : () {
                                  setState(() => _whole = true);
                                  _load();
                                },
                        ),
                ),
              ],
            ),
    );
  }
}

/// Compares the file [path] as it was at [commit], where it may have been
/// [pathThen], with its version now.
Future<void> compareWithNow(BuildContext context, Commit commit, String path, {String? pathThen}) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => FileCompareScreen(from: commit.hash, path: path, oldPath: pathThen ?? path),
  ),
);
