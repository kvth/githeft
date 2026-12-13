import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/note_actions.dart';
import 'editor_screen.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;

/// Lines both versions have, or a place where they differ.
class _Segment {
  _Segment.same(this.mine) : theirs = const [], conflict = false;
  _Segment.conflict(this.mine, this.theirs) : conflict = true {
    useMine = List.filled(mine.length, true);
    useTheirs = List.filled(theirs.length, false);
  }

  final List<String> mine, theirs;
  final bool conflict;

  /// Which lines of each side go into the result.
  List<bool> useMine = const [], useTheirs = const [];

  /// Unchanged lines are folded away when there are many.
  bool unfolded = false;

  List<String> get result => conflict
      ? [
          for (var i = 0; i < mine.length; i++)
            if (useMine[i]) mine[i],
          for (var i = 0; i < theirs.length; i++)
            if (useTheirs[i]) theirs[i],
        ]
      : mine;

  void use({required bool mine, required bool theirs}) {
    useMine = List.filled(this.mine.length, mine);
    useTheirs = List.filled(this.theirs.length, theirs);
  }
}

/// Splits a file with git conflict markers into what both sides have and
/// the conflicts (ours <<<<<<< … ======= theirs … >>>>>>>).
List<_Segment> _parseMarkers(List<String> lines) {
  final out = <_Segment>[];
  var same = <String>[];
  var i = 0;
  while (i < lines.length) {
    if (!lines[i].startsWith('<<<<<<<')) {
      same.add(lines[i++]);
      continue;
    }
    // Find the whole block first; an unfinished one stays text.
    final mid = lines.indexWhere((l) => l.startsWith('======='), i + 1);
    final end = mid < 0 ? -1 : lines.indexWhere((l) => l.startsWith('>>>>>>>'), mid + 1);
    if (end < 0) {
      same.add(lines[i++]);
      continue;
    }
    if (same.isNotEmpty) out.add(_Segment.same(same));
    same = [];
    var ours = lines.sublist(i + 1, mid);
    // diff3 style: the base version between ||||||| and =======.
    final base = ours.indexWhere((l) => l.startsWith('|||||||'));
    if (base >= 0) ours = ours.sublist(0, base);
    out.add(_Segment.conflict(ours, lines.sublist(mid + 1, end)));
    i = end + 1;
  }
  if (same.isNotEmpty) out.add(_Segment.same(same));
  return out;
}

/// Compares a note with its conflict copy, or the two sides of the conflict
/// markers in a note, and saves the lines picked from each: the note gets
/// the result and the copy is deleted.
class ConflictScreen extends StatefulWidget {
  const ConflictScreen({super.key, required this.path});

  /// The note, its conflict copy, or a note with conflict markers.
  final String path;

  @override
  State<ConflictScreen> createState() => _ConflictScreenState();
}

class _ConflictScreenState extends State<ConflictScreen> {
  /// The note that keeps the result, and the copy that goes ('' when the
  /// conflict is marked inside the note).
  String _note = '', _copy = '';
  List<_Segment> _segments = [];
  bool _trailingNewline = true;
  bool _loading = true, _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    final id = state.current!.id;
    try {
      final opened = await state.api.getNote(GetNoteRequest(notebookId: id, path: widget.path));
      if (opened.conflictOf.isNotEmpty) {
        _note = opened.conflictOf;
        _copy = opened.summary.path;
      } else if (opened.conflictCopies.isNotEmpty) {
        _note = opened.summary.path;
        _copy = opened.conflictCopies.first;
      } else {
        _note = opened.summary.path;
      }
      if (_copy.isEmpty) {
        _trailingNewline = opened.raw.endsWith('\n');
        final raw = _trailingNewline ? opened.raw.substring(0, opened.raw.length - 1) : opened.raw;
        _segments = _parseMarkers(raw.split('\n'));
      } else {
        final note = _note == opened.summary.path
            ? opened
            : await state.api.getNote(GetNoteRequest(notebookId: id, path: _note));
        _trailingNewline = note.raw.endsWith('\n');
        final res = await state.api.compareNotes(CompareNotesRequest(notebookId: id, path: _note, otherPath: _copy));
        _segments = _group(res.lines);
      }
      if (!_segments.any((s) => s.conflict)) {
        _error = _copy.isEmpty
            ? 'This note has no conflict markers (<<<<<<< … >>>>>>>) left.'
            : 'The note and its conflict copy are the same. Delete the copy to finish.';
      }
    } catch (e) {
      _error = errorText(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  List<_Segment> _group(List<DiffLine> lines) {
    final out = <_Segment>[];
    var same = <String>[], mine = <String>[], theirs = <String>[];
    void flush() {
      if (same.isNotEmpty) out.add(_Segment.same(same));
      if (mine.isNotEmpty || theirs.isNotEmpty) out.add(_Segment.conflict(mine, theirs));
      same = [];
      mine = [];
      theirs = [];
    }

    for (final l in lines) {
      switch (l.kind) {
        case DiffLineKind.DIFF_LINE_KIND_REMOVED:
          if (same.isNotEmpty) flush();
          mine.add(l.text);
        case DiffLineKind.DIFF_LINE_KIND_ADDED:
          if (same.isNotEmpty) flush();
          theirs.add(l.text);
        default:
          if (mine.isNotEmpty || theirs.isNotEmpty) flush();
          same.add(l.text);
      }
    }
    flush();
    return out;
  }

  String get _result {
    final text = [for (final s in _segments) ...s.result].join('\n');
    return _trailingNewline ? '$text\n' : text;
  }

  /// When the conflict copy was made, from its name.
  String get _copyLabel {
    final m = RegExp(r'conflict-(\d{4})(\d\d)(\d\d)-(\d\d)(\d\d)').firstMatch(_copy);
    if (m == null) return 'Conflict copy';
    return 'Conflict copy of ${m[3]}.${m[2]}.${m[1]}, ${m[4]}:${m[5]}';
  }

  Future<void> _save(String content, String done) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await state.api.resolveConflict(
        ResolveConflictRequest(notebookId: state.current!.id, path: _note, copyPath: _copy, content: content),
      );
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showError(context, e);
      }
    }
  }

  void _useAll({required bool mine, required bool theirs}) {
    setState(() {
      for (final s in _segments.where((s) => s.conflict)) {
        s.use(mine: mine, theirs: theirs);
      }
    });
  }

  Future<void> _showResult() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Result'),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: SelectableText(
            _result,
            style: const TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback, fontSize: 13),
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );

  Future<void> _open(String path) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(notebook: AppScope.read(context).current!, path: path, raw: true),
      ),
    );
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final conflicts = _segments.where((s) => s.conflict).length;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Resolve conflict'),
            if (_note.isNotEmpty)
              Text(
                p.posix.basename(_note),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
        actions: [
          if (!_loading && _error == null)
            IconButton(tooltip: 'Show the result', icon: const Icon(Icons.preview_outlined), onPressed: _showResult),
          if (!_loading)
            PopupMenuButton<String>(
              onSelected: (a) => switch (a) {
                'note' => _open(_note),
                'copy' => _open(_copy),
                'mine' => _useAll(mine: true, theirs: false),
                'theirs' => _useAll(mine: false, theirs: true),
                _ => _useAll(mine: true, theirs: true),
              },
              itemBuilder: (_) => [
                if (_error == null) ...[
                  const PopupMenuItem(value: 'mine', child: Text('Pick the note everywhere')),
                  if (_copy.isNotEmpty) const PopupMenuItem(value: 'theirs', child: Text('Pick the copy everywhere')),
                  if (_copy.isEmpty)
                    const PopupMenuItem(value: 'theirs', child: Text('Pick the other side everywhere')),
                  const PopupMenuItem(value: 'both', child: Text('Pick both everywhere')),
                  const PopupMenuDivider(),
                ],
                const PopupMenuItem(value: 'note', child: Text('Edit the note')),
                if (_copy.isNotEmpty) const PopupMenuItem(value: 'copy', child: Text('Edit the conflict copy')),
              ],
            ),
        ],
        bottom: _saving
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    if (_copy.isNotEmpty && _segments.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : () => _save(_result, 'Deleted the conflict copy'),
                        child: const Text('Delete the copy'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, box) => ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(
                      _copy.isEmpty
                          ? '$conflicts ${conflicts == 1 ? 'place' : 'places'} where the merged versions differ. '
                                'Tick the lines to keep; saving removes the conflict markers.'
                          : '$conflicts ${conflicts == 1 ? 'place' : 'places'} where the note and its conflict copy '
                                '(${p.posix.basename(_copy)}) differ. Tick the lines to keep; saving puts them into '
                                'the note and deletes the copy.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  for (final s in _segments) s.conflict ? _hunk(s, wide: box.maxWidth >= 760) : _same(s),
                ],
              ),
            ),
      bottomNavigationBar: _loading || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () {
                              _useAll(mine: true, theirs: false);
                              _save(_result, _copy.isEmpty ? 'Kept your side' : 'Kept the note, deleted the copy');
                            },
                      child: Text(_copy.isEmpty ? 'Keep my side' : 'Keep the note'),
                    ),
                    if (_copy.isNotEmpty)
                      OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () {
                                _useAll(mine: false, theirs: true);
                                _save(_result, 'Took the conflict copy into the note');
                              },
                        child: const Text('Keep the copy'),
                      ),
                    FilledButton(
                      onPressed: _saving ? null : () => _save(_result, 'Saved the merged note'),
                      child: const Text('Save picked lines'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  static const _mono = TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback, fontSize: 13, height: 1.35);

  Widget _same(_Segment s) {
    final theme = Theme.of(context);
    final style = _mono.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget line(String l) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(l.isEmpty ? ' ' : l, style: style),
    );
    if (s.mine.length <= 6 || s.unfolded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final l in s.mine) line(l)]),
      );
    }
    final first = s == _segments.first, last = s == _segments.last;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!first) ...[for (final l in s.mine.take(2)) line(l)],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => s.unfolded = true),
              icon: const Icon(Icons.unfold_more, size: 18),
              label: Text('${s.mine.length - (first ? 0 : 2) - (last ? 0 : 2)} unchanged lines'),
            ),
          ),
          if (!last) ...[for (final l in s.mine.skip(s.mine.length - 2)) line(l)],
        ],
      ),
    );
  }

  Widget _hunk(_Segment s, {required bool wide}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget side({required String title, required List<String> lines, required List<bool> use, required Color tint}) {
      final all = use.isNotEmpty && use.every((u) => u);
      return Container(
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tint.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: theme.textTheme.labelLarge)),
                  if (lines.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => use.fillRange(0, use.length, !all)),
                      child: Text(all ? 'None' : 'All'),
                    ),
                ],
              ),
            ),
            if (lines.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Text('Nothing here', style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
              ),
            for (var i = 0; i < lines.length; i++)
              InkWell(
                onTap: () => setState(() => use[i] = !use[i]),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: use[i],
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) => setState(() => use[i] = v ?? false),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, right: 12, bottom: 6),
                        child: Text(
                          lines[i].isEmpty ? '(empty line)' : lines[i],
                          style: lines[i].isEmpty
                              ? _mono.copyWith(color: colors.onSurfaceVariant, fontStyle: FontStyle.italic)
                              : _mono,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    final mine = side(title: _copy.isEmpty ? 'My side' : 'Note', lines: s.mine, use: s.useMine, tint: colors.primary);
    final theirs = side(
      title: _copy.isEmpty ? 'Other side' : _copyLabel,
      lines: s.theirs,
      use: s.useTheirs,
      tint: colors.tertiary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: wide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: mine),
                  const SizedBox(width: 8),
                  Expanded(child: theirs),
                ],
              ),
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mine, const SizedBox(height: 6), theirs]),
    );
  }
}
