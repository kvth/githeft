import 'dart:math';

import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pb.dart' show MarkdownProblem;
import '../markdown/folding.dart';
import '../markdown/pandoc.dart' show headingAttributes;
import '../markdown/syntax.dart' show slugify, taskItems;
import '../markdown/table_editing.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;

/// A text controller that colours Markdown syntax while keeping the text
/// exactly as typed: the editor works on the raw file content.
class MarkdownController extends TextEditingController {
  MarkdownController({super.text});

  static final _inline = RegExp(
    r'(`[^`\n]+`)' // code
    r'|(\*\*[^*\n]+\*\*|__[^_\n]+__)' // bold
    r'|((?<![\w*])\*[^*\s][^*\n]*\*(?!\w)|(?<!\w)_[^_\s][^_\n]*_(?!\w))' // italic
    r'|(\[\[[^\]\n]+\]\]|\[[^\]\n]*\]\([^)\n]*\)|https?://\S+)', // links
    unicode: true,
  );
  static final _heading = RegExp(r'^#{1,6} ');
  static final _imageLink = RegExp(r'!\[[^\]\n]*\]\([^)\n]*\)');
  static final _listMarker = RegExp(r'^(\s*)([-*+]|\d+[.)])( \[[ xX]\])?(?= )');

  /// Highlighting long texts on every keystroke would lag.
  static const _limit = 60000;

  /// Called when the mouse moves onto or off an image link (![…](target)),
  /// to show the image.
  void Function(String target, Offset position)? onImageEnter;
  VoidCallback? onImageExit;

  /// The same for links to web pages, to show a preview of the page.
  void Function(String url, Offset position)? onLinkEnter;
  VoidCallback? onLinkExit;

  /// Ranges to mark, sorted, like the matches of a search; the one at
  /// [current] stands out.
  List<TextRange> _highlights = const [];
  int _current = -1;

  void highlight(List<TextRange> ranges, int current) {
    _highlights = ranges;
    _current = current;
    notifyListeners();
  }

  /// Links that find nothing, marked with a wavy line, and why.
  List<({TextRange range, String reason})> _broken = const [];

  List<({TextRange range, String reason})> get brokenLinks => _broken;

  void setBrokenLinks(List<({TextRange range, String reason})> broken) {
    _broken = broken;
    notifyListeners();
  }

  /// Why the link around [offset] finds nothing, or null.
  String? brokenAt(int offset) {
    for (final b in _broken) {
      if (offset >= b.range.start && offset <= b.range.end) return b.reason;
    }
    return null;
  }

  /// Markdown mistakes (as markdownlint finds them), marked with a yellow
  /// wavy line, with what is wrong and how to mend it.
  List<({TextRange range, MarkdownProblem problem})> _lint = const [];

  List<({TextRange range, MarkdownProblem problem})> get markdownProblems => _lint;

  void setMarkdownProblems(List<({TextRange range, MarkdownProblem problem})> problems) {
    _lint = problems;
    notifyListeners();
  }

  /// The problems around [offset], the narrowest first.
  List<MarkdownProblem> problemsAt(int offset) {
    final found = [
      for (final l in _lint)
        if (offset >= l.range.start && offset <= l.range.end) l,
    ]..sort((a, b) => (a.range.end - a.range.start) - (b.range.end - b.range.start));
    return [for (final l in found) l.problem];
  }

  /// The colour of the marks of Markdown mistakes.
  static Color lintColor(ColorScheme colors) =>
      colors.brightness == Brightness.dark ? const Color(0xFFE6B422) : const Color(0xFFB57F00);

  /// Words the dictionaries do not know, marked with a dotted line.
  List<TextRange> _misspelled = const [];

  List<TextRange> get misspellings => _misspelled;

  void setMisspellings(List<TextRange> ranges) {
    _misspelled = ranges;
    notifyListeners();
  }

  /// The misspelled word at [offset] (the cursor in it or at its end), or
  /// the one [selection] is.
  TextRange? misspellingAt(TextSelection selection) {
    if (!selection.isValid) return null;
    for (final r in _misspelled) {
      if (selection.isCollapsed
          ? selection.start >= r.start && selection.start <= r.end
          : selection.start == r.start && selection.end == r.end) {
        return r;
      }
    }
    return null;
  }

  /// Keeps the marks of broken links and misspelled words on their text
  /// while it changes from [old] to [now], until they are looked for again:
  /// those after the change move, those it touches go.
  void _moveMarks(String old, String now) {
    if (_broken.isEmpty && _misspelled.isEmpty && _lint.isEmpty) return;
    final n = min(old.length, now.length);
    var p = 0;
    while (p < n && old.codeUnitAt(p) == now.codeUnitAt(p)) {
      p++;
    }
    var s = 0;
    while (s < n - p && old.codeUnitAt(old.length - 1 - s) == now.codeUnitAt(now.length - 1 - s)) {
      s++;
    }
    final end = old.length - s, delta = now.length - old.length;
    TextRange? move(TextRange r) {
      if (r.end < p) return r;
      if (r.start > end) return TextRange(start: r.start + delta, end: r.end + delta);
      return null;
    }

    _broken = [
      for (final b in _broken)
        if (move(b.range) case final r?) (range: r, reason: b.reason),
    ];
    _misspelled = [for (final m in _misspelled) ?move(m)];
    _lint = [
      for (final l in _lint)
        if (move(l.range) case final r?) (range: r, problem: l.problem),
    ];
  }

  /// The search matches marked, for the document map.
  List<TextRange> get highlights => _highlights;

  // Folding: regions of lines that hide behind their first line, as in
  // code editors. A folded region keeps the lines it had when folded, as
  // offsets that edits before it move: where its first line starts, and
  // where the line after it starts (or the end of the text). Text typed
  // after a folded heading's lines stays out of them.

  final _folds = <int, int>{};
  (String, List<FoldRegion>, List<int>)? _regions;

  /// The lines of the text and where each starts.
  List<int> get lineStarts => _layoutOf().$3;

  /// The regions that fold, by their first line.
  List<FoldRegion> get foldRegions => _layoutOf().$2;

  (String, List<FoldRegion>, List<int>) _layoutOf() {
    final t = text;
    if (_regions case final r? when identical(r.$1, t) || r.$1 == t) return r;
    return _regions = _layout(t);
  }

  static (String, List<FoldRegion>, List<int>) _layout(String t) {
    final lines = t.split('\n');
    final starts = <int>[];
    var at = 0;
    for (final l in lines) {
      starts.add(at);
      at += l.length + 1;
    }
    return (t, findFoldRegions(lines), starts);
  }

  bool isFolded(FoldRegion r) => _folds.containsKey(lineStarts[r.header]);

  bool get anyFolded => _folds.isNotEmpty;

  /// Where the line after [r] starts, or the end of the text.
  int _endOf(FoldRegion r) {
    final starts = lineStarts;
    return r.last + 1 < starts.length ? starts[r.last + 1] : text.length;
  }

  /// The folded lines, by the first line (that shows) and the last one
  /// that hides; those inside others left out.
  List<(int header, int last)> _foldedLines() {
    final starts = lineStarts;
    final out = <(int, int)>[];
    for (final e in (_folds.entries.toList()..sort((a, b) => a.key - b.key))) {
      final header = _lineOf(starts, e.key);
      final last = e.value >= text.length ? starts.length - 1 : _lineOf(starts, e.value) - 1;
      if (last <= header || (out.isNotEmpty && header <= out.last.$2)) continue;
      out.add((header, last));
    }
    return out;
  }

  /// Which lines hide, null when none do.
  List<bool>? hiddenLines() {
    if (_folds.isEmpty) return null;
    final hidden = List<bool>.filled(lineStarts.length, false);
    for (final (header, last) in _foldedLines()) {
      for (var i = header + 1; i <= last && i < hidden.length; i++) {
        hidden[i] = true;
      }
    }
    return hidden;
  }

  /// The ranges of text that hide: from the start of a folded region's
  /// first hidden line to the start of the line after it (or the end).
  List<TextRange> hiddenRanges() {
    final starts = lineStarts;
    return [
      for (final (header, last) in _foldedLines())
        TextRange(start: starts[header + 1], end: last + 1 < starts.length ? starts[last + 1] : text.length),
    ];
  }

  /// The region whose first line is the one at [offset], else the
  /// innermost one around it.
  FoldRegion? regionAt(int offset) {
    final starts = lineStarts;
    var line = _lineOf(starts, offset);
    FoldRegion? around;
    for (final r in foldRegions) {
      if (r.header == line) return r;
      if (r.header < line && r.last >= line) around = r;
    }
    return around;
  }

  static int _lineOf(List<int> starts, int offset) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// The line (from 0) the offset is in.
  int lineOf(int offset) => _lineOf(lineStarts, offset);

  /// Folds [r], with [recursive] the regions inside it too. The cursor
  /// leaves what hides.
  void fold(FoldRegion r, {bool recursive = false}) {
    final starts = lineStarts;
    _folds[starts[r.header]] = _endOf(r);
    if (recursive) {
      for (final inner in foldRegions) {
        if (inner.inside(r)) _folds[starts[inner.header]] = _endOf(inner);
      }
    }
    _foldsChanged();
  }

  /// Unfolds [r], with [recursive] the regions inside it too.
  void unfold(FoldRegion r, {bool recursive = false}) {
    final starts = lineStarts;
    _folds.remove(starts[r.header]);
    if (recursive) {
      for (final inner in foldRegions) {
        if (inner.inside(r)) _folds.remove(starts[inner.header]);
      }
    }
    _foldsChanged();
  }

  void toggleFold(FoldRegion r, {bool recursive = false}) =>
      isFolded(r) ? unfold(r, recursive: recursive) : fold(r, recursive: recursive);

  /// Folds every region, or with [kinds] those of these kinds.
  void foldAll([Set<FoldKind>? kinds]) {
    final starts = lineStarts;
    for (final r in foldRegions) {
      if (kinds == null || kinds.contains(r.kind)) _folds[starts[r.header]] = _endOf(r);
    }
    _foldsChanged();
  }

  /// Folds the sections without subheadings, leaving every heading in
  /// sight, like an outline.
  void foldSections() {
    final starts = lineStarts;
    final headings = [
      for (final r in foldRegions)
        if (r.kind == FoldKind.heading) r,
    ];
    for (final r in headings) {
      if (!headings.any((o) => o.inside(r))) _folds[starts[r.header]] = _endOf(r);
    }
    _foldsChanged();
  }

  void unfoldAll() {
    if (_folds.isEmpty) return;
    _folds.clear();
    _foldsChanged();
  }

  /// Unfolds what hides [offset].
  void reveal(int offset) {
    final starts = lineStarts;
    final before = _folds.length;
    _folds.removeWhere((header, end) {
      final first = _lineOf(starts, header) + 1;
      if (first >= starts.length) return false;
      return offset >= starts[first] && (offset < end || end >= text.length);
    });
    if (_folds.length != before) _foldsChanged();
  }

  /// The first lines of the folded regions, to fold them again next time.
  List<int> get foldedLines {
    final starts = lineStarts;
    return [for (final h in _folds.keys.toList()..sort()) _lineOf(starts, h)];
  }

  /// Folds the regions starting at these lines, where there still are.
  void restoreFolds(Iterable<int> lines) {
    final starts = lineStarts;
    final at = {for (final r in foldRegions) r.header: r};
    _folds.clear();
    for (final l in lines) {
      if (at[l] case final r?) _folds[starts[l]] = _endOf(r);
    }
    _foldsChanged();
  }

  void _foldsChanged() {
    final sel = selection;
    if (sel.isValid) {
      final moved = _outOfHidden(sel, null);
      if (moved != sel) {
        super.value = value.copyWith(selection: moved);
        return;
      }
    }
    notifyListeners();
  }

  /// [sel] with its ends out of what hides: past it when the cursor came
  /// from the line before ([from]), before it (at the end of the folded
  /// region's first line) otherwise.
  TextSelection _outOfHidden(TextSelection sel, TextSelection? from) {
    final hidden = hiddenRanges();
    if (hidden.isEmpty) return sel;
    int place(int offset, int? was) {
      for (final r in hidden) {
        final inside = offset >= r.start && (offset < r.end || (r.end == text.length && offset <= r.end));
        if (!inside) continue;
        final after = r.end == text.length ? null : r.end;
        if (was != null && was < r.start && after != null) return after;
        return r.start - 1;
      }
      return offset;
    }

    final extent = place(sel.extentOffset, from?.extentOffset);
    final base = sel.isCollapsed ? extent : place(sel.baseOffset, from?.baseOffset);
    if (extent == sel.extentOffset && base == sel.baseOffset) return sel;
    return TextSelection(baseOffset: base, extentOffset: extent);
  }

  @override
  set value(TextEditingValue newValue) {
    if (newValue.text != text) _moveMarks(text, newValue.text);
    if (_folds.isEmpty) {
      super.value = newValue;
      return;
    }
    final old = value;
    if (newValue.text != old.text) {
      _moveFolds(old.text, newValue.text);
      super.value = newValue;
      return;
    }
    if (newValue.selection != old.selection && newValue.selection.isValid) {
      final sel = newValue.selection;
      // Moving onto hidden lines from the line next to them steps over
      // them; getting there otherwise (a search, a jump) unfolds them.
      final hidden = hiddenRanges();
      bool adjacent(int was, TextRange r) {
        final starts = lineStarts;
        final line = _lineOf(starts, was);
        final before = _lineOf(starts, r.start) - 1, after = r.end >= text.length ? -1 : _lineOf(starts, r.end);
        return line == before || line == after;
      }

      final ext = sel.extentOffset;
      final inHidden = hidden
          .where((r) => ext >= r.start && (ext < r.end || (r.end == text.length && ext <= r.end)))
          .firstOrNull;
      if (inHidden != null && old.selection.isValid && !adjacent(old.selection.extentOffset, inHidden)) {
        super.value = newValue;
        reveal(ext);
        return;
      }
      super.value = newValue.copyWith(selection: _outOfHidden(sel, old.selection.isValid ? old.selection : null));
      return;
    }
    super.value = newValue;
  }

  /// Keeps the folded regions where they are after the text changed from
  /// [old] to [now]: edits before one move it, edits after it and in its
  /// first line leave its lines as they are; edits of what it hides, or of
  /// the end of its first line, unfold it.
  void _moveFolds(String old, String now) {
    final n = min(old.length, now.length);
    var p = 0;
    while (p < n && old.codeUnitAt(p) == now.codeUnitAt(p)) {
      p++;
    }
    var s = 0;
    while (s < n - p && old.codeUnitAt(old.length - 1 - s) == now.codeUnitAt(now.length - 1 - s)) {
      s++;
    }
    final oldEnd = old.length - s;
    final inserted = now.substring(p, now.length - s);
    final delta = now.length - old.length;
    final starts = lineStarts; // still the old text's
    final kept = <int, int>{};
    for (final MapEntry(key: h, value: end) in _folds.entries) {
      final headerLine = _lineOf(starts, h);
      if (headerLine + 1 >= starts.length) continue;
      final headerEnd = starts[headerLine + 1] - 1;
      if (p >= end && end < old.length) {
        kept[h] = end; // after it
      } else if (oldEnd <= h) {
        kept[h + delta] = end + delta; // before it
      } else if (p >= h && oldEnd <= headerEnd && !inserted.contains('\n')) {
        kept[h] = end + delta; // in its first line
      }
    }
    // Only where regions still start, and lines start.
    final layout = _regions = _layout(now);
    final newStarts = layout.$3.toSet();
    final headers = {for (final r in layout.$2) layout.$3[r.header]};
    _folds
      ..clear()
      ..addEntries(
        kept.entries.where(
          (e) => headers.contains(e.key) && (e.value >= now.length || newStarts.contains(e.value)) && e.value > e.key,
        ),
      );
  }

  /// The width the text is laid out in. Tables wider than it are laid out
  /// small and invisible, one line a row, and the editor shows them over
  /// that at their size, in strips that scroll sideways ([wideTables]).
  double? wrapWidth;

  /// The tables of the last layout wider than [wrapWidth].
  List<WideTable> wideTables = const [];

  /// Room below a wide table for its scrollbar.
  static const tableBarSpace = 14.0;

  /// The widths of table rows, measured for [_measured].
  final _widths = <String, double>{};
  (TextStyle, TextScaler)? _measured;

  /// The style of tables and code, which are in monospace so that lined up
  /// pipes look lined up; with a fixed line height, which wide tables
  /// keep: the text's, as the lines' heights are their own (the editor
  /// has no strut, so folded lines can take no room).
  static TextStyle tableStyle(TextStyle base) {
    final size = (base.fontSize ?? 16) * 0.92;
    return base.copyWith(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: size,
      height: base.height == null ? 1.4 : base.height! * (base.fontSize ?? 16) / size,
    );
  }

  /// The spans of a table row in [style], coloured as in the text.
  List<InlineSpan> rowSpans(String row, TextStyle style, ColorScheme colors) {
    final spans = <InlineSpan>[];
    _inlineSpans(row, style, style, colors, spans);
    return spans;
  }

  /// How folded lines are laid out: too small to see or to take room.
  static const hiddenStyle = TextStyle(
    fontSize: 0.1,
    height: 0.1,
    color: Color(0x00000000),
    letterSpacing: 0,
    wordSpacing: 0,
    decoration: TextDecoration.none,
    backgroundColor: Color(0x00000000),
  );

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final base = style ?? const TextStyle();
    final hidden = hiddenLines();
    if (text.length > _limit) {
      wideTables = const [];
      if (hidden == null) return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
      // Unhighlighted, the folded lines hidden.
      final lines = text.split('\n');
      return TextSpan(
        style: base,
        children: [
          for (var i = 0; i < lines.length; i++)
            TextSpan(text: i < lines.length - 1 ? '${lines[i]}\n' : lines[i], style: hidden[i] ? hiddenStyle : null),
        ],
      );
    }
    final colors = Theme.of(context).colorScheme;
    final muted = base.copyWith(color: colors.onSurfaceVariant);
    final mono = tableStyle(base);
    final spans = <InlineSpan>[];

    final lines = text.split('\n');
    final tables = _tableLines(lines);
    final small = _wideTables(lines, tables, mono, MediaQuery.textScalerOf(context), hidden);
    var inFence = false;
    var inFront = lines.isNotEmpty && lines.first.trimRight() == '---';
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final nl = i < lines.length - 1 ? '\n' : '';
      if (hidden != null && hidden[i]) {
        // Still followed, for where code blocks and the front matter end.
        if (inFront && i > 0 && (line.trimRight() == '---' || line.trimRight() == '...')) {
          inFront = false;
        } else if (!inFront && (line.trimLeft().startsWith('```') || line.trimLeft().startsWith('~~~'))) {
          inFence = !inFence;
        }
        spans.add(TextSpan(text: line + nl, style: hiddenStyle));
        continue;
      }
      if (inFront) {
        spans.add(TextSpan(text: line + nl, style: muted));
        if (i > 0 && (line.trimRight() == '---' || line.trimRight() == '...')) inFront = false;
        continue;
      }
      if (line.trimLeft().startsWith('```') || line.trimLeft().startsWith('~~~')) {
        inFence = !inFence;
        spans.add(
          TextSpan(
            text: line + nl,
            style: mono.copyWith(color: colors.onSurfaceVariant),
          ),
        );
        continue;
      }
      if (inFence) {
        spans.add(TextSpan(text: line + nl, style: mono));
        continue;
      }
      if (small[i] case final style?) {
        spans.add(TextSpan(text: line + nl, style: style));
        continue;
      }
      if (tables.contains(i)) {
        _inlineSpans(line, mono, mono, colors, spans);
        if (nl.isNotEmpty) spans.add(TextSpan(text: nl, style: base));
        continue;
      }
      if (_heading.hasMatch(line)) {
        spans.add(
          TextSpan(
            text: line + nl,
            style: base.copyWith(fontWeight: FontWeight.bold, color: colors.primary),
          ),
        );
        continue;
      }
      var lineStyle = base;
      var rest = line;
      if (line.startsWith('>')) {
        lineStyle = base.copyWith(color: colors.onSurfaceVariant, fontStyle: FontStyle.italic);
      }
      final marker = _listMarker.firstMatch(line);
      if (marker != null) {
        spans.add(
          TextSpan(
            text: marker.group(0),
            style: base.copyWith(color: colors.primary, fontWeight: FontWeight.bold),
          ),
        );
        rest = line.substring(marker.end);
        if ((marker.group(3) ?? '').toLowerCase().contains('x')) {
          lineStyle = lineStyle.copyWith(color: colors.onSurfaceVariant, decoration: TextDecoration.lineThrough);
        }
      }
      _inlineSpans(rest, lineStyle, mono, colors, spans);
      if (nl.isNotEmpty) spans.add(TextSpan(text: nl, style: base));
    }
    var marked = _highlights.isEmpty ? spans : _marked(spans, base);
    if (_lint.isNotEmpty) {
      marked = _underline(marked, base, [for (final l in _lint) l.range], TextDecorationStyle.wavy, lintColor(colors));
    }
    if (_broken.isNotEmpty) {
      marked = _underline(marked, base, [for (final b in _broken) b.range], TextDecorationStyle.wavy, colors.error);
    }
    if (_misspelled.isNotEmpty) {
      marked = _underline(marked, base, _misspelled, TextDecorationStyle.dotted, colors.error);
    }
    return TextSpan(style: base, children: marked);
  }

  /// Splits [spans] (flat, with text only) at [ranges] and underlines those
  /// in [lineStyle], like broken links with a wavy line.
  List<InlineSpan> _underline(
    List<InlineSpan> spans,
    TextStyle base,
    List<TextRange> marks,
    TextDecorationStyle lineStyle,
    Color color,
  ) {
    final ranges = [...marks]..sort((a, b) => a.start - b.start);
    final out = <InlineSpan>[];
    var pos = 0, r = 0;
    for (final span in spans.cast<TextSpan>()) {
      final t = span.text ?? '';
      final start = pos, end = pos + t.length;
      pos = end;
      while (r < ranges.length && ranges[r].end <= start) {
        r++;
      }
      if (r >= ranges.length || ranges[r].start >= end || identical(span.style, hiddenStyle)) {
        out.add(span);
        continue;
      }
      TextSpan part(int from, int to, bool wavy) => TextSpan(
        text: t.substring(from - start, to - start),
        style: wavy
            ? (span.style ?? base).copyWith(
                decoration: TextDecoration.underline,
                decorationStyle: lineStyle,
                decorationColor: color,
                decorationThickness: lineStyle == TextDecorationStyle.dotted ? 2 : null,
              )
            : span.style,
        onEnter: span.onEnter,
        onExit: span.onExit,
      );
      var cut = start;
      for (var k = r; k < ranges.length && ranges[k].start < end; k++) {
        final a = max(ranges[k].start, cut), b = min(ranges[k].end, end);
        if (a > cut) out.add(part(cut, a, false));
        if (b > a) out.add(part(a, b, true));
        cut = max(cut, b);
      }
      if (cut < end) out.add(part(cut, end, false));
    }
    return out;
  }

  /// Finds the tables wider than [wrapWidth] for [wideTables], and returns
  /// the styles their lines are laid out in, by line.
  Map<int, TextStyle> _wideTables(
    List<String> lines,
    Set<int> tables,
    TextStyle mono,
    TextScaler scaler,
    List<bool>? hidden,
  ) {
    final width = wrapWidth;
    final found = <WideTable>[];
    final styles = <int, TextStyle>{};
    if (width == null || width <= 0 || tables.isEmpty) {
      wideTables = const [];
      return styles;
    }
    if (_measured != (mono, scaler)) {
      _measured = (mono, scaler);
      _widths.clear();
    }
    if (_widths.length > 2000) _widths.clear();
    double measure(String line) => _widths[line] ??= (TextPainter(
      text: TextSpan(text: line, style: mono),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout()).width;
    final rowHeight = scaler.scale(mono.fontSize!) * mono.height!;
    var offset = 0, i = 0;
    final starts = <int>[];
    for (final l in lines) {
      starts.add(offset);
      offset += l.length + 1;
    }
    bool shown(int i) => tables.contains(i) && (hidden == null || !hidden[i]);
    while (i < lines.length) {
      if (!shown(i)) {
        i++;
        continue;
      }
      var last = i;
      while (shown(last + 1)) {
        last++;
      }
      var widest = 0.0;
      for (var j = i; j <= last; j++) {
        widest = max(widest, measure(lines[j]));
      }
      if (widest > width) {
        // Small enough for the rows to fit, with room for rounding.
        final size = mono.fontSize! * width / widest * 0.9;
        final scaled = scaler.scale(size);
        final small = mono.copyWith(
          fontSize: size,
          letterSpacing: (mono.letterSpacing ?? 0) * size / mono.fontSize!,
          color: const Color(0x00000000),
          leadingDistribution: TextLeadingDistribution.even,
        );
        for (var j = i; j <= last; j++) {
          final height = j == last ? rowHeight + tableBarSpace : rowHeight;
          styles[j] = small.copyWith(height: height / scaled);
        }
        found.add(
          WideTable(start: starts[i], end: starts[last] + lines[last].length, rowHeight: rowHeight, style: mono),
        );
      }
      i = last + 1;
    }
    wideTables = found;
    return styles;
  }

  static final _delimiterRow = RegExp(r'^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$');

  /// The indexes of the lines that are rows of tables: the delimiter row,
  /// the header above it and the rows with pipes below it.
  static Set<int> _tableLines(List<String> lines) {
    final rows = <int>{};
    for (var i = 1; i < lines.length; i++) {
      final l = lines[i];
      if (!l.contains('|') || !l.contains('-') || !_delimiterRow.hasMatch(l) || !lines[i - 1].contains('|')) continue;
      rows.addAll([i - 1, i]);
      for (var j = i + 1; j < lines.length && lines[j].contains('|') && lines[j].trim().isNotEmpty; j++) {
        rows.add(j);
      }
    }
    return rows;
  }

  /// Splits [spans] (flat, with text only) at the highlights and gives
  /// those parts a background.
  List<InlineSpan> _marked(List<InlineSpan> spans, TextStyle base) {
    final out = <InlineSpan>[];
    var pos = 0, h = 0;
    for (final span in spans.cast<TextSpan>()) {
      final t = span.text ?? '';
      final start = pos, end = pos + t.length;
      TextSpan part(int from, int to, [Color? background]) => TextSpan(
        text: t.substring(from - start, to - start),
        style: background == null ? span.style : (span.style ?? base).copyWith(backgroundColor: background),
        onEnter: span.onEnter,
        onExit: span.onExit,
      );
      var cut = start;
      while (h < _highlights.length && _highlights[h].start < end) {
        final r = _highlights[h];
        final a = max(r.start, cut), b = min(r.end, end);
        if (a > cut) out.add(part(cut, a));
        if (b > a) {
          out.add(
            part(a, b, h == _current ? Colors.orange.withValues(alpha: 0.8) : Colors.amber.withValues(alpha: 0.35)),
          );
        }
        cut = max(cut, b);
        if (r.end > end) break;
        h++;
      }
      if (cut < end) out.add(part(cut, end));
      pos = end;
    }
    return out;
  }

  void _inlineSpans(String s, TextStyle style, TextStyle mono, ColorScheme colors, List<InlineSpan> out) {
    var pos = 0;
    for (final m in _inline.allMatches(s)) {
      if (m.start > pos) out.add(TextSpan(text: s.substring(pos, m.start), style: style));
      final t = m.group(0)!;
      final TextStyle st;
      if (m.group(1) != null) {
        // As high as before the lines kept their own heights.
        st = mono.copyWith(height: style.height ?? mono.height, backgroundColor: colors.surfaceContainerHighest);
      } else if (m.group(2) != null) {
        st = style.copyWith(fontWeight: FontWeight.bold);
      } else if (m.group(3) != null) {
        st = style.copyWith(fontStyle: FontStyle.italic);
      } else {
        st = style.copyWith(color: colors.primary, decoration: TextDecoration.underline);
        final image = m.start > 0 && s[m.start - 1] == '!';
        final target = image
            ? _imageTarget(t)
            : t.startsWith('http')
            ? t.replaceFirst(RegExp(r'[.,;:!?)>*_~]+$'), '')
            : t.startsWith('[[')
            ? null
            : _imageTarget(t);
        if (image && target != null) {
          out.add(
            TextSpan(
              text: t,
              style: st,
              onEnter: (e) => onImageEnter?.call(target, e.position),
              onExit: (_) => onImageExit?.call(),
            ),
          );
          pos = m.end;
          continue;
        }
        if (target != null && RegExp(r'^https?://').hasMatch(target)) {
          out.add(
            TextSpan(
              text: t,
              style: st,
              onEnter: (e) => onLinkEnter?.call(target, e.position),
              onExit: (_) => onLinkExit?.call(),
            ),
          );
          pos = m.end;
          continue;
        }
      }
      out.add(TextSpan(text: t, style: st));
      pos = m.end;
    }
    if (pos < s.length) out.add(TextSpan(text: s.substring(pos), style: style));
  }

  /// The path or URL of the image link around [offset], if there is one.
  String? imageLinkAt(int offset) {
    for (final m in _imageLink.allMatches(text)) {
      if (m.start > offset) break;
      if (offset <= m.end) return _imageTarget(m.group(0)!.substring(1));
    }
    return null;
  }

  /// The path or URL of an image link's "[alt](target "title")" part.
  static String? _imageTarget(String link) {
    final open = link.indexOf('](');
    if (open < 0 || !link.endsWith(')')) return null;
    var target = link.substring(open + 2, link.length - 1).trim().split(RegExp(r'\s+')).first;
    if (target.startsWith('<') && target.endsWith('>')) target = target.substring(1, target.length - 1);
    return target.isEmpty ? null : target;
  }

  /// Wraps the selection in [before] and [after], or inserts both with the
  /// cursor between them.
  void wrap(String before, [String? after]) {
    after ??= before;
    final sel = selection.isValid ? selection : TextSelection.collapsed(offset: text.length);
    final selected = sel.textInside(text);
    final replaced = text.replaceRange(sel.start, sel.end, '$before$selected$after');
    value = TextEditingValue(
      text: replaced,
      selection: selected.isEmpty
          ? TextSelection.collapsed(offset: sel.start + before.length)
          : TextSelection(
              baseOffset: sel.start + before.length,
              extentOffset: sel.start + before.length + selected.length,
            ),
    );
  }

  /// Inserts [s] at the cursor, replacing a selection.
  void insert(String s) {
    final sel = selection.isValid ? selection : TextSelection.collapsed(offset: text.length);
    value = TextEditingValue(
      text: text.replaceRange(sel.start, sel.end, s),
      selection: TextSelection.collapsed(offset: sel.start + s.length),
    );
  }

  /// Ticks or unticks the [index]-th "- [ ]" item of the text, counted as
  /// the preview counts them.
  void toggleCheckbox(int index) {
    final at = taskItems(text).elementAtOrNull(index);
    if (at == null) return;
    final checked = text[at].trim().isNotEmpty;
    value = value.copyWith(text: text.replaceRange(at, at + 1, checked ? ' ' : 'x'));
  }

  TextSelection get _sel => selection.isValid ? selection : TextSelection.collapsed(offset: text.length);

  int _lineStart(int offset) => offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;

  int _lineEnd(int offset) {
    final i = text.indexOf('\n', offset);
    return i < 0 ? text.length : i;
  }

  /// Replaces [length] characters at the start of the line at [lineStart]
  /// with [prefix], keeping the selection where it was in the text.
  void _setLinePrefix(int lineStart, int length, String prefix) {
    final sel = _sel;
    final delta = prefix.length - length;
    int move(int o) => o <= lineStart ? o : max(lineStart + prefix.length, o + delta);
    value = TextEditingValue(
      text: text.replaceRange(lineStart, lineStart + length, prefix),
      selection: TextSelection(baseOffset: move(sel.baseOffset), extentOffset: move(sel.extentOffset)),
    );
  }

  /// Makes the line a heading, then one level smaller up to ###, then
  /// plain text again.
  void cycleHeading() {
    final start = _lineStart(_sel.start);
    final m = RegExp(r'^(#{1,6})[ \t]+').firstMatch(text.substring(start, _lineEnd(start)));
    final level = m == null ? 0 : m.group(1)!.length;
    _setLinePrefix(start, m?.end ?? 0, level >= 3 ? '' : '${'#' * (level + 1)} ');
  }

  /// Inserts [block] as a paragraph of its own at the cursor: in place of
  /// an empty line, or after the cursor's line. Selects [select] of it, or
  /// puts the cursor after it.
  void insertBlock(String block, {TextRange? select}) {
    final sel = _sel;
    var from = _lineStart(sel.start), to = _lineEnd(sel.end);
    if (text.substring(from, to).trim().isNotEmpty) from = to;
    final before = text.substring(0, from), after = text.substring(to);
    final lead = before.isEmpty || before.endsWith('\n\n')
        ? ''
        : before.endsWith('\n')
        ? '\n'
        : '\n\n';
    final trail = after.startsWith('\n\n')
        ? ''
        : after.startsWith('\n') || after.isEmpty
        ? '\n'
        : '\n\n';
    final at = from + lead.length;
    value = TextEditingValue(
      text: text.replaceRange(from, to, '$lead$block$trail'),
      selection: select == null
          ? TextSelection.collapsed(offset: at + block.length + (trail.isEmpty ? 0 : 1))
          : TextSelection(baseOffset: at + select.start, extentOffset: at + select.end),
    );
  }

  /// Puts the selected lines into a fenced code block, or starts an empty
  /// one.
  void codeBlock() {
    final sel = _sel;
    if (sel.isCollapsed) {
      insertBlock('```\n\n```', select: const TextRange(start: 4, end: 4));
      return;
    }
    final from = _lineStart(sel.start), to = _lineEnd(sel.end);
    final code = text.substring(from, to);
    value = TextEditingValue(
      text: text.replaceRange(from, to, '```\n$code\n```'),
      selection: TextSelection(baseOffset: from + 4, extentOffset: from + 4 + code.length),
    );
  }

  /// Inserts a new table with its first header cell selected.
  void insertTable() => insertBlock(newTable(), select: const TextRange(start: 2, end: 10));

  /// The table the cursor is in.
  MarkdownTable? get table => MarkdownTable.at(text, _sel.baseOffset);

  /// Changes the cursor's table with [edit], lines it up and selects the
  /// cell [edit] moved to. Returns false when the cursor is in no table.
  bool editTable(void Function(MarkdownTable table) edit) {
    final t = table;
    if (t == null) return false;
    edit(t);
    value = t.applyTo(text);
    return true;
  }

  static final _listItem = RegExp(r'^(\s*)([-*+]|\d+[.)])( +)');

  /// Indents the list items of the selection, or of the cursor's line with
  /// the lines below it that belong to it, under the item above; or with
  /// [out] back to the level of their parent. Returns false when the cursor
  /// is on no list item.
  bool indentList({bool out = false}) {
    final sel = _sel;
    final first = _lineStart(sel.start);
    var last = _lineEnd(sel.end);
    final firstLine = text.substring(first, _lineEnd(first));
    final m = _listItem.firstMatch(firstLine);
    if (m == null) return false;
    final indent = m.group(1)!.length;
    if (sel.isCollapsed) {
      // Sub-items and continued lines move along.
      while (last < text.length) {
        final next = text.substring(last + 1, _lineEnd(last + 1));
        if (next.trim().isEmpty || next.length - next.trimLeft().length <= indent) break;
        last = _lineEnd(last + 1);
      }
    }
    // The item above at the same level (indenting) or one level up
    // (outdenting).
    RegExpMatch? other;
    for (var at = first; at > 0;) {
      at = _lineStart(at - 1);
      final line = text.substring(at, _lineEnd(at));
      if (line.trim().isEmpty) continue;
      final o = _listItem.firstMatch(line);
      final i = line.length - line.trimLeft().length;
      if (o == null) {
        if (i <= indent) break;
        continue;
      }
      if (out ? i < indent : i == indent) {
        other = o;
        break;
      }
      if (i < indent) break;
    }
    final int delta;
    if (out) {
      if (indent == 0) return true;
      delta = (other?.group(1)!.length ?? 0) - indent;
    } else {
      if (other == null) return true;
      delta = other.group(1)!.length + other.group(2)!.length + other.group(3)!.length - indent;
    }
    if (delta == 0) return true;
    final lines = text.substring(first, last).split('\n');
    final changed = [
      for (final l in lines)
        if (delta > 0)
          l.trim().isEmpty ? l : '${' ' * delta}$l'
        else
          l.substring(min(-delta, l.length - l.trimLeft().length)),
    ];
    final replaced = changed.join('\n');
    final from = _lineIndex(first), to = _lineIndex(last);
    value = _renumbered(
      text.split('\n'),
      TextEditingValue(
        text: text.replaceRange(first, last, replaced),
        selection: sel.isCollapsed
            ? TextSelection.collapsed(offset: (sel.baseOffset + delta).clamp(first, first + changed.first.length))
            : TextSelection(baseOffset: first, extentOffset: first + replaced.length),
      ),
      from - 1,
      to + 1,
      to + 1,
      origin: from,
    );
    return true;
  }

  /// The line [offset] is in, counted from 0.
  int _lineIndex(int offset) => '\n'.allMatches(text.substring(0, offset)).length;

  /// Moves the selected lines, or the cursor's line, one line up or down,
  /// or with [copy] puts a copy of them above or below. In a table it moves
  /// the cursor's row. A list item takes its sub-items along and moves past
  /// the whole item next to it; numbered lists are numbered again
  /// ([_renumbered]). The
  /// front matter's dashes stay, and no line moves into or out of it.
  void moveLines({bool up = false, bool copy = false}) {
    if (table case final t?) {
      if (!copy) {
        editTable((table) => table.moveRow(up: up));
        return;
      }
      // A copy of the header would break the table.
      if (t.row == 0) return;
    }
    final sel = _sel;
    final lines = text.split('\n');
    final lineOf = _lineIndex;
    int indentOf(String l) => l.length - l.trimLeft().length;
    final first = lineOf(sel.start);
    var last = lineOf(sel.end);
    // A selection up to the start of a line leaves that line out.
    if (last > first && sel.end == _lineStart(sel.end)) last--;
    final item = _listItem.firstMatch(lines[first]);
    final indent = item?.group(1)!.length ?? 0;
    // The lines below the item that belong to it.
    int itemEnd(int i) {
      while (i + 1 < lines.length && lines[i + 1].trim().isNotEmpty && indentOf(lines[i + 1]) > indent) {
        i++;
      }
      return i;
    }

    if (item != null) last = itemEnd(last);
    // The lines to move past: the next one, or the whole item next to a
    // list item.
    var from = 0, to = -1;
    if (!copy && up) {
      if (first == 0) return;
      from = to = first - 1;
      for (var i = first - 1; item != null && i >= 0; i--) {
        final l = lines[i];
        if (l.trim().isEmpty) break;
        if (indentOf(l) > indent) continue;
        if (indentOf(l) == indent && _listItem.hasMatch(l)) from = i;
        break;
      }
    } else if (!copy) {
      if (last == lines.length - 1) return;
      from = to = last + 1;
      if (item != null && _listItem.hasMatch(lines[from]) && indentOf(lines[from]) == indent) to = itemEnd(from);
    }
    final lo = copy ? first : min(first, from), hi = copy ? last : max(last, to);
    var close = -1;
    if (lines.first.trimRight() == '---') {
      close = lines.indexWhere((l) => l.trimRight() == '---' || l.trimRight() == '...', 1);
    }
    // Before the front matter, in it, or after it.
    int part(int i) => close < 0 ? 0 : (i == 0 || i == close ? -1 : (i < close ? 1 : 2));
    if (part(lo) < 0 || part(lo) != part(hi)) return;

    final block = lines.sublist(first, last + 1);
    final List<String> out;
    final int shift;
    if (copy) {
      out = [...lines.sublist(0, last + 1), ...block, ...lines.sublist(last + 1)];
      shift = up ? 0 : block.length;
    } else if (up) {
      out = [...lines.sublist(0, from), ...block, ...lines.sublist(from, first), ...lines.sublist(last + 1)];
      shift = from - first;
    } else {
      out = [...lines.sublist(0, first), ...lines.sublist(from, to + 1), ...block, ...lines.sublist(to + 1)];
      shift = to - last;
    }

    // The selection's ends as line and column, where the lines went.
    (int, int) place(int offset) {
      final line = lineOf(offset);
      // The start of the line after the lines, which may have moved.
      if (line > last) return (last + shift, block.last.length + 1);
      return (line + shift, offset - _lineStart(offset));
    }

    final (baseLine, baseColumn) = place(sel.baseOffset);
    final (extentLine, extentColumn) = place(sel.extentOffset);
    final starting = [0];
    for (final l in out) {
      starting.add(starting.last + l.length + 1);
    }
    int offset(int line, int column) => min(starting[line] + column, starting.last - 1);
    value = _renumbered(
      lines,
      TextEditingValue(
        text: out.join('\n'),
        selection: TextSelection(
          baseOffset: offset(baseLine, baseColumn),
          extentOffset: offset(extentLine, extentColumn),
        ),
      ),
      lo - 1,
      hi + 1,
      (copy ? hi + block.length : hi) + 1,
    );
  }

  /// [after] with the numbered lists that have items in its lines [from] to
  /// [to] numbered again, each from where it started in [before] (lines
  /// [from] to [beforeTo] there); a new list from 1, unless the items came
  /// from the list at line [origin] of [before] and it was not in order.
  /// Only lists numbered in order before (3. 4. 5.) are, not those numbered
  /// otherwise on purpose (1. 1. 1. or 2019. 2024.). The selection keeps its
  /// place.
  static TextEditingValue _renumbered(
    List<String> before,
    TextEditingValue after,
    int from,
    int beforeTo,
    int to, {
    int? origin,
  }) {
    // Where each list started, null for one not numbered in order.
    int? start(List<int> l) {
      final first = _number(before[l.first]);
      for (var k = 1; k < l.length; k++) {
        if (_number(before[l[k]]) != first + k) return null;
      }
      return first;
    }

    final starts = <String, int?>{
      for (final l in _numberedLists(before, from, beforeTo).reversed) _listKey(before[l.first]): start(l),
    };
    final fresh = origin == null || _numberedLists(before, origin, origin).every((l) => start(l) != null) ? 1 : null;
    final lines = after.text.split('\n');
    // How much longer each changed line got.
    final grown = <int, int>{};
    for (final l in _numberedLists(lines, from, to)) {
      final key = _listKey(lines[l.first]);
      if ((starts.containsKey(key) ? starts[key] : fresh) case var n?) {
        for (final i in l) {
          final length = lines[i].length;
          lines[i] = lines[i].replaceFirstMapped(_ordered, (m) => '${m[1]}${n++}${m[3]}${m[4]}');
          grown[i] = lines[i].length - length;
        }
      }
    }
    int place(int offset) {
      var was = 0, now = 0;
      for (var i = 0; i < lines.length; i++) {
        final d = grown[i] ?? 0, length = lines[i].length - d;
        if (offset <= was + length) {
          final column = offset - was, indent = lines[i].length - lines[i].trimLeft().length;
          return now + (column <= indent ? column : max(indent, column + d));
        }
        was += length + 1;
        now += lines[i].length + 1;
      }
      return now - 1;
    }

    final sel = after.selection;
    return TextEditingValue(
      text: lines.join('\n'),
      selection: sel.copyWith(baseOffset: place(sel.baseOffset), extentOffset: place(sel.extentOffset)),
    );
  }

  static final _ordered = RegExp(r'^(\s*)(\d{1,9})([.)])( +)');

  static int _number(String line) => int.parse(_ordered.firstMatch(line)![2]!);

  /// Which list a numbered item is of: its indent and "." or ")".
  static String _listKey(String line) {
    final m = _ordered.firstMatch(line)!;
    return '${m[1]!.length}${m[3]}';
  }

  /// The numbered lists with items in [lines] [from] to [to]: the lines of
  /// each one's items.
  static List<List<int>> _numberedLists(List<String> lines, int from, int to) {
    final lists = <List<int>>[];
    final seen = <int>{};
    for (var i = max(0, from); i <= min(to, lines.length - 1); i++) {
      final m = _ordered.firstMatch(lines[i]);
      if (m == null || seen.contains(i)) continue;
      final indent = m[1]!.length, delimiter = m[3];
      // 1 for an item of the list, 0 for a blank line or one further in,
      // -1 where the list ends.
      int kind(int j) {
        final l = lines[j];
        if (l.trim().isEmpty) return 0;
        final o = _ordered.firstMatch(l);
        if (o != null && o[1]!.length == indent && o[3] == delimiter) return 1;
        return l.length - l.trimLeft().length > indent ? 0 : -1;
      }

      var start = i;
      for (var j = i - 1; j >= 0 && kind(j) >= 0; j--) {
        if (kind(j) == 1) start = j;
      }
      final items = [
        for (var j = start; j < lines.length && kind(j) >= 0; j++)
          if (kind(j) == 1) j,
      ];
      seen.addAll(items);
      lists.add(items);
    }
    return lists;
  }

  static const _closing = {'(': ')', '[': ']', '`': '`'};
  static const _wrapping = {'(': ')', '[': ']', '`': '`', '*': '*', '_': '_', '~': '~', '=': '=', '"': '"', '\'': '\''};

  /// After a change from [old]: closes the bracket or backtick just typed,
  /// steps over a closing one typed before an automatically closed one,
  /// deletes the closing one with the opening one, and wraps a selection
  /// in what was typed over it. Returns whether it changed something.
  bool autoPair(TextEditingValue old) {
    final v = value;
    final sel = old.selection;
    if (!sel.isValid || !v.selection.isValid || !v.selection.isCollapsed) return false;
    if (v.composing.isValid && !v.composing.isCollapsed) return false;
    final pos = v.selection.baseOffset;
    final removed = sel.end - sel.start;
    // Backspace right after an opening bracket that has its closing one
    // after the cursor.
    if (sel.isCollapsed && v.text.length == old.text.length - 1 && pos == sel.start - 1 && pos < old.text.length - 1) {
      final opening = old.text[pos];
      if (_closing[opening] == old.text[pos + 1] && v.text.startsWith(old.text.substring(pos + 1), pos)) {
        value = TextEditingValue(
          text: v.text.replaceRange(pos, pos + 1, ''),
          selection: TextSelection.collapsed(offset: pos),
        );
        return true;
      }
      return false;
    }
    if (v.text.length != old.text.length - removed + 1 || pos != sel.start + 1) return false;
    final c = v.text[pos - 1];
    if (removed > 0) {
      final close = _wrapping[c];
      final selected = old.text.substring(sel.start, sel.end);
      if (close == null || selected.contains('\n') && c != '`') return false;
      value = TextEditingValue(
        text: old.text.replaceRange(sel.start, sel.end, '$c$selected$close'),
        selection: TextSelection(baseOffset: sel.start + 1, extentOffset: sel.start + 1 + selected.length),
      );
      return true;
    }
    final next = pos < v.text.length ? v.text[pos] : '';
    final prev = pos >= 2 ? v.text[pos - 2] : '';
    final line = v.text.substring(_lineStartIn(v.text, pos - 1), _lineEndIn(v.text, pos));
    int count(String ch) => ch.allMatches(line).length;
    // Typed the closing one before the one that closed automatically.
    if (next == c && (c == ')' || c == ']' || c == '`')) {
      final unbalanced = c == '`' ? count('`').isOdd : count(c) > count(c == ')' ? '(' : '[');
      if (unbalanced) {
        value = TextEditingValue(
          text: v.text.replaceRange(pos, pos + 1, ''),
          selection: TextSelection.collapsed(offset: pos),
        );
        return true;
      }
      return false;
    }
    final close = _closing[c];
    if (close == null) return false;
    if (next.isNotEmpty && !RegExp(r'[\s)\]}.,;:!?]').hasMatch(next)) return false;
    // Not in the middle of a word, nor the third backtick of a fence.
    if (c == '`' && (prev == '`' || RegExp(r'\w').hasMatch(prev))) return false;
    if (c == '(' && prev.isNotEmpty && prev != ']' && RegExp(r'\w').hasMatch(prev)) return false;
    value = TextEditingValue(
      text: v.text.replaceRange(pos, pos, close),
      selection: TextSelection.collapsed(offset: pos),
    );
    return true;
  }

  static int _lineStartIn(String t, int offset) => offset <= 0 ? 0 : t.lastIndexOf('\n', offset - 1) + 1;

  static int _lineEndIn(String t, int offset) {
    final i = t.indexOf('\n', offset);
    return i < 0 ? t.length : i;
  }

  static final _url = RegExp(r'^https?://\S+$');

  /// After a change from [old]: a web address pasted over selected text
  /// makes it a link, [text](address). Returns whether it did.
  bool linkPastedUrl(TextEditingValue old) {
    final sel = old.selection;
    if (!sel.isValid || sel.isCollapsed || !selection.isValid) return false;
    final selected = old.text.substring(sel.start, sel.end);
    if (selected.contains('\n') || selected.trim().isEmpty || _url.hasMatch(selected.trim())) return false;
    final inserted = text.length - (old.text.length - selected.length);
    if (inserted <= 0 || selection.baseOffset != sel.start + inserted) return false;
    final pasted = text.substring(sel.start, sel.start + inserted);
    if (!_url.hasMatch(pasted) || !text.startsWith(old.text.substring(sel.end), sel.start + inserted)) return false;
    final link = '[$selected]($pasted)';
    value = TextEditingValue(
      text: old.text.replaceRange(sel.start, sel.end, link),
      selection: TextSelection.collapsed(offset: sel.start + link.length),
    );
    return true;
  }

  static final _links = RegExp(
    r'\[\[([^\]|\n]+)(?:\|[^\]\n]+)?\]\]'
    r'|(!?)\[[^\]\n]*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"\n]*")?\s*\)'
    r'|<(https?://[^>\s]+)>'
    r'|(https?://[^\s<>()\]]+)',
  );

  /// The link around [offset], as the preview's links have it: a web
  /// address, a relative path, wiki:Target for [[Target]] and #id for a
  /// heading of the note. Image links are left out.
  String? linkAt(int offset) {
    final start = _lineStart(offset), end = _lineEnd(offset);
    final line = text.substring(start, end);
    for (final m in _links.allMatches(line)) {
      if (m.start > offset - start) break;
      if (offset - start > m.end) continue;
      if (m.group(1) != null) {
        final target = m.group(1)!.trim();
        return target.startsWith('#') ? target : 'wiki:${Uri.encodeComponent(target)}';
      }
      if (m.group(3) != null) return m.group(2)!.isEmpty ? m.group(3) : null;
      return (m.group(4) ?? m.group(5))!.replaceFirst(RegExp(r'[.,;:!?]+$'), '');
    }
    return null;
  }

  /// The headings of the text outside code blocks: level, text, the id
  /// the preview gives them and where they start.
  List<({int level, String text, String id, int offset})> outline() {
    final out = <({int level, String text, String id, int offset})>[];
    final used = <String, int>{};
    var offset = 0;
    String? fence;
    for (final line in text.split('\n')) {
      final f = RegExp(r'^\s{0,3}(`{3,}|~{3,})').firstMatch(line);
      if (f != null && (fence == null || (f.group(1)![0] == fence[0] && f.group(1)!.length >= fence.length))) {
        fence = fence == null ? f.group(1) : null;
      } else if (fence == null) {
        final h = RegExp(r'^ {0,3}(#{1,6})[ \t]+(.*?)[ \t#]*$').firstMatch(line);
        if (h != null) {
          final (heading, ownId) = headingAttributes(h.group(2)!);
          final title = heading.replaceAll(RegExp(r'[*_`~=]|\[\[|\]\]'), '').trim();
          var id = ownId ?? slugify(title);
          final n = used[id];
          used[id] = (n ?? 0) + 1;
          if (n != null) id = '$id-$n';
          out.add((level: h.group(1)!.length, text: title, id: id, offset: offset));
        }
      }
      offset += line.length + 1;
    }
    return out;
  }

  /// Where the heading of [fragment] (an id or its text) starts, or null.
  int? headingOffset(String fragment) {
    final want = slugify(Uri.decodeComponent(fragment));
    for (final h in outline()) {
      if (h.id == want || slugify(h.text) == want) return h.offset;
    }
    return null;
  }

  /// Puts [prefix] in front of the current line, or removes it if it is
  /// there already (for headings, lists and checkboxes).
  void toggleLinePrefix(String prefix) {
    final sel = selection.isValid ? selection : TextSelection.collapsed(offset: text.length);
    final start = sel.start == 0 ? 0 : text.lastIndexOf('\n', sel.start - 1) + 1;
    final line = text.substring(start);
    String replaced;
    int delta;
    if (line.startsWith(prefix)) {
      replaced = text.replaceRange(start, start + prefix.length, '');
      delta = -prefix.length;
    } else {
      replaced = text.replaceRange(start, start, prefix);
      delta = prefix.length;
    }
    value = TextEditingValue(
      text: replaced,
      selection: TextSelection(
        baseOffset: (sel.baseOffset + delta).clamp(start, replaced.length),
        extentOffset: (sel.extentOffset + delta).clamp(start, replaced.length),
      ),
    );
  }

  /// Continues a list when Enter is pressed at the end of a list item, and
  /// ends it on an empty item. Returns whether it handled the change.
  bool continueList(TextEditingValue old) {
    final v = value;
    if (v.text.length != old.text.length + 1 || !v.selection.isCollapsed) return false;
    final pos = v.selection.baseOffset;
    if (pos == 0 || v.text[pos - 1] != '\n') return false;
    final lineStart = pos - 1 == 0 ? 0 : v.text.lastIndexOf('\n', pos - 2) + 1;
    final prev = v.text.substring(lineStart, pos - 1);
    final m = _listMarker.firstMatch(prev);
    if (m == null) return false;
    if (prev.substring(m.end).trim().isEmpty) {
      // Enter on an empty item ends the list.
      final t = v.text.replaceRange(lineStart, pos, '');
      value = TextEditingValue(
        text: t,
        selection: TextSelection.collapsed(offset: lineStart),
      );
      return true;
    }
    var marker = m.group(2)!;
    final number = int.tryParse(marker.substring(0, marker.length - 1));
    if (number != null) marker = '${number + 1}${marker[marker.length - 1]}';
    final next = '${m.group(1)}$marker${m.group(3) != null ? ' [ ]' : ''} ';
    final t = v.text.replaceRange(pos, pos, next);
    value = TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: pos + next.length),
    );
    return true;
  }
}

/// A table wider than the text, from [start] to [end] in it, with rows
/// [rowHeight] high, to show in [style].
class WideTable {
  const WideTable({required this.start, required this.end, required this.rowHeight, required this.style});

  final int start, end;
  final double rowHeight;
  final TextStyle style;
}
