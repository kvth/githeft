import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import 'editor_screen.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;

/// Who changed a place where the versions differ: nobody (the lines are
/// the same), only the note, only the other version, or both.
enum _Kind { same, mine, theirs, conflict }

/// Lines both versions have, or a place where they differ.
class _Segment {
  _Segment.same(this.mine) : theirs = const [], kind = _Kind.same;
  _Segment(this.kind, this.mine, this.theirs) {
    // What only one side changed is that side's; conflicts start with mine.
    useMine = List.filled(mine.length, kind != _Kind.theirs);
    useTheirs = List.filled(theirs.length, kind == _Kind.theirs);
    final parts = _changedParts(mine, theirs);
    mineChanges = parts.$1;
    theirsChanges = parts.$2;
  }

  final _Kind kind;
  final List<String> mine, theirs;

  bool get conflict => kind == _Kind.conflict;
  bool get differs => kind != _Kind.same;

  /// Which lines of each side go into the result.
  List<bool> useMine = const [], useTheirs = const [];

  /// The parts of each line the other side does not have, as [start, end)
  /// offsets; empty when the sides have too little in common to tell.
  List<List<(int, int)>> mineChanges = const [], theirsChanges = const [];

  /// Unchanged lines are folded away when there are many.
  bool unfolded = false;

  List<String> get result => differs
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

final _token = RegExp(r'\w+|\s+|.', unicode: true);

/// Compares two runs of lines word by word and returns, for each line, the
/// parts the other run does not have. Nothing is marked when one run is
/// empty, they share no word, or they are too long to compare.
(List<List<(int, int)>>, List<List<(int, int)>>) _changedParts(List<String> a, List<String> b) {
  List<List<(int, int)>> none(List<String> lines) => [for (final _ in lines) const []];
  // Tokens with their line and offset; a line break is a token too.
  List<(int, int, String)> tokens(List<String> lines) => [
    for (var i = 0; i < lines.length; i++) ...[
      if (i > 0) (i, -1, '\n'),
      for (final m in _token.allMatches(lines[i])) (i, m.start, m[0]!),
    ],
  ];
  final ta = tokens(a), tb = tokens(b);
  final n = ta.length, m = tb.length;
  if (n == 0 || m == 0 || n * m > 250000) return (none(a), none(b));

  // Longest common subsequence of the tokens.
  final w = m + 1;
  final lcs = Uint32List((n + 1) * w);
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i * w + j] = ta[i].$3 == tb[j].$3
          ? lcs[(i + 1) * w + j + 1] + 1
          : max(lcs[(i + 1) * w + j], lcs[i * w + j + 1]);
    }
  }
  final keptA = List.filled(n, false), keptB = List.filled(m, false);
  var shared = false;
  for (var i = 0, j = 0; i < n && j < m;) {
    if (ta[i].$3 == tb[j].$3) {
      keptA[i] = keptB[j] = true;
      shared |= ta[i].$3.trim().isNotEmpty;
      i++;
      j++;
    } else if (lcs[(i + 1) * w + j] >= lcs[i * w + j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  if (!shared) return (none(a), none(b));

  List<List<(int, int)>> ranges(List<String> lines, List<(int, int, String)> t, List<bool> kept) {
    final out = [for (final _ in lines) <(int, int)>[]];
    for (var k = 0; k < t.length; k++) {
      final (line, start, text) = t[k];
      if (kept[k] || start < 0 || text.trim().isEmpty) continue;
      final r = out[line];
      // Changes only a space apart are one; spaces alone are not marked.
      if (r.isNotEmpty && lines[line].substring(r.last.$2, start).trim().isEmpty) {
        r.last = (r.last.$1, start + text.length);
      } else {
        r.add((start, start + text.length));
      }
    }
    return out;
  }

  return (ranges(a, ta, keptA), ranges(b, tb, keptB));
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
    out.add(_Segment(_Kind.conflict, ours, lines.sublist(mid + 1, end)));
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

  /// Whether the version both were edited from is known, so that what only
  /// one of them changed is told apart from conflicts.
  bool _hasBase = false;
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
        _segments = [for (final c in res.chunks) _segmentOf(c)];
        _hasBase = res.hasBase;
      }
      if (!_segments.any((s) => s.differs)) {
        _error = _copy.isEmpty
            ? 'This note has no conflict markers (<<<<<<< … >>>>>>>) left.'
            : 'The note and its conflict copy are the same. Delete the copy to finish.';
      }
    } catch (e) {
      _error = errorText(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  static _Segment _segmentOf(ConflictChunk c) => switch (c.kind) {
    ConflictChunkKind.CONFLICT_CHUNK_KIND_SAME => _Segment.same(c.ours),
    ConflictChunkKind.CONFLICT_CHUNK_KIND_OURS => _Segment(_Kind.mine, c.ours, c.theirs),
    ConflictChunkKind.CONFLICT_CHUNK_KIND_THEIRS => _Segment(_Kind.theirs, c.ours, c.theirs),
    _ => _Segment(_Kind.conflict, c.ours, c.theirs),
  };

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

  /// Picks the same side in every conflict, or with [onlyConflicts] false
  /// everywhere the versions differ.
  void _useAll({required bool mine, required bool theirs, bool onlyConflicts = true}) {
    setState(() {
      for (final s in _segments.where((s) => onlyConflicts ? s.conflict : s.differs)) {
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
                  if (conflicts > 0) ...[
                    const PopupMenuItem(
                      value: 'mine',
                      child: MenuEntry(Icons.align_horizontal_left, 'Pick the note in every conflict'),
                    ),
                    if (_copy.isNotEmpty)
                      const PopupMenuItem(
                        value: 'theirs',
                        child: MenuEntry(Icons.align_horizontal_right, 'Pick the copy in every conflict'),
                      ),
                    if (_copy.isEmpty)
                      const PopupMenuItem(
                        value: 'theirs',
                        child: MenuEntry(Icons.align_horizontal_right, 'Pick the other side in every conflict'),
                      ),
                    const PopupMenuItem(value: 'both', child: MenuEntry(Icons.merge, 'Pick both in every conflict')),
                    const PopupMenuDivider(),
                  ],
                ],
                const PopupMenuItem(value: 'note', child: MenuEntry(Icons.edit_outlined, 'Edit the note')),
                if (_copy.isNotEmpty)
                  const PopupMenuItem(value: 'copy', child: MenuEntry(Icons.edit_note, 'Edit the conflict copy')),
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
                    child: Text(_intro(conflicts), style: theme.textTheme.bodyMedium),
                  ),
                  for (final s in _segments) s.differs ? _hunk(s, wide: box.maxWidth >= 760) : _same(s),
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
                              _useAll(mine: true, theirs: false, onlyConflicts: false);
                              _save(_result, _copy.isEmpty ? 'Kept your side' : 'Kept the note, deleted the copy');
                            },
                      child: Text(_copy.isEmpty ? 'Keep my side' : 'Keep the note'),
                    ),
                    if (_copy.isNotEmpty)
                      OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () {
                                _useAll(mine: false, theirs: true, onlyConflicts: false);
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

  /// What the screen shows and what saving does.
  String _intro(int conflicts) {
    final merged = _segments.where((s) => s.differs && !s.conflict).length;
    String places(int n, String one, String many) => '$n ${n == 1 ? one : many}';
    final parts = <String>[
      if (_copy.isEmpty)
        '${places(conflicts, 'place', 'places')} where the merged versions differ.'
      else if (conflicts > 0)
        '${places(conflicts, 'conflict', 'conflicts')} between the note and its conflict copy (${p.posix.basename(_copy)}).'
      else
        'No conflicts between the note and its conflict copy (${p.posix.basename(_copy)}).',
      if (merged > 0)
        '${places(merged, 'change', 'changes')} only one of them made ${merged == 1 ? 'is' : 'are'} picked already.'
      else if (_copy.isNotEmpty && !_hasBase)
        'The version both were edited from is unknown, so every difference shows as a conflict.',
      _copy.isEmpty
          ? 'Tick the lines to keep; saving removes the conflict markers.'
          : 'Tick the lines to keep; saving puts them into the note and deletes the copy.',
    ];
    return parts.join(' ');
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
    Widget side({
      required String title,
      required List<String> lines,
      required List<bool> use,
      required List<List<(int, int)>> changes,
      required Color tint,
      bool unchanged = false,
    }) {
      final all = use.isNotEmpty && use.every((u) => u);
      // The side that kept the old lines steps back.
      return Container(
        decoration: BoxDecoration(
          color: tint.withValues(alpha: unchanged ? 0.06 : 0.18),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tint.withValues(alpha: unchanged ? 0.25 : 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: title,
                        children: [
                          if (unchanged)
                            TextSpan(
                              text: ' · unchanged',
                              style: TextStyle(color: colors.onSurfaceVariant, fontWeight: FontWeight.normal),
                            ),
                        ],
                      ),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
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
                        child: lines[i].isEmpty
                            ? Text(
                                '(empty line)',
                                style: _mono.copyWith(color: colors.onSurfaceVariant, fontStyle: FontStyle.italic),
                              )
                            : Text.rich(_marked(lines[i], changes[i], tint), style: _mono),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    final mine = side(
      title: _copy.isEmpty ? 'My side' : 'Note',
      lines: s.mine,
      use: s.useMine,
      changes: s.mineChanges,
      tint: colors.primary,
      unchanged: s.kind == _Kind.theirs,
    );
    final theirs = side(
      title: _copy.isEmpty ? 'Other side' : _copyLabel,
      lines: s.theirs,
      use: s.useTheirs,
      changes: s.theirsChanges,
      tint: colors.tertiary,
      unchanged: s.kind == _Kind.mine,
    );
    final sides = wide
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
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mine, const SizedBox(height: 6), theirs]);
    if (s.conflict) return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: sides);
    // What only one side changed comes with a note that it is picked.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              children: [
                Icon(Icons.call_merge, size: 16, color: colors.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.kind == _Kind.mine
                        ? 'Only the note changed this'
                        : _copy.isEmpty
                        ? 'Only the other side changed this'
                        : 'Only the copy changed this',
                    style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          sides,
        ],
      ),
    );
  }

  /// A line with the parts the other side does not have marked.
  static TextSpan _marked(String line, List<(int, int)> changes, Color tint) {
    if (changes.isEmpty) return TextSpan(text: line);
    final mark = TextStyle(backgroundColor: tint.withValues(alpha: 0.4));
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in changes) {
      if (start > at) spans.add(TextSpan(text: line.substring(at, start)));
      spans.add(TextSpan(text: line.substring(start, end), style: mark));
      at = end;
    }
    if (at < line.length) spans.add(TextSpan(text: line.substring(at)));
    return TextSpan(children: spans);
  }
}
