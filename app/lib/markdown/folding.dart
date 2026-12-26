/// The parts of a Markdown text that fold, like a code editor's: the lines
/// under a heading (down to the next heading as high or higher, so folding
/// one hides its subheadings too), code blocks, math blocks, fenced divs,
/// `<details>`, quotes, list items with what is indented below them, and
/// the front matter.
library;

enum FoldKind { heading, code, math, div, details, quote, list, frontMatter }

/// A part that folds: its first line stays, [first] to [last] (lines,
/// from 0) hide.
class FoldRegion {
  const FoldRegion({required this.header, required this.first, required this.last, required this.kind, this.level = 0});

  final int header, first, last;
  final FoldKind kind;

  /// Of a heading, 1 to 6.
  final int level;

  /// Whether the region is inside [other]'s hidden lines.
  bool inside(FoldRegion other) => header >= other.first && header <= other.last;

  @override
  bool operator ==(Object other) =>
      other is FoldRegion && other.header == header && other.first == first && other.last == last && other.kind == kind;

  @override
  int get hashCode => Object.hash(header, first, last, kind);

  @override
  String toString() => '${kind.name} $header: $first-$last';
}

final _atx = RegExp(r'^ {0,3}(#{1,6})(?:[ \t]|$)');
final _fence = RegExp(r'^ {0,3}(`{3,}|~{3,})');
final _listItem = RegExp(r'^(\s*)(?:[-*+]|\d+[.)])(?:[ \t]|$)');
final _divOpen = RegExp(r'^ {0,3}(:{3,})\s*\S');
final _divClose = RegExp(r'^ {0,3}(:{3,})\s*$');

int _indent(String line) {
  var n = 0;
  for (final c in line.codeUnits) {
    if (c == 0x20) {
      n++;
    } else if (c == 0x09) {
      n += 4 - n % 4;
    } else {
      break;
    }
  }
  return n;
}

bool _blank(String line) => line.trim().isEmpty;

/// The regions of [lines], sorted by their first line, outer ones first.
List<FoldRegion> findFoldRegions(List<String> lines) {
  final out = <FoldRegion>[];
  // Lines inside code, math and the front matter, where nothing else is.
  final literal = List<bool>.filled(lines.length, false);
  var i = 0;
  if (lines.isNotEmpty && lines.first.trimRight() == '---') {
    var j = 1;
    while (j < lines.length && lines[j].trimRight() != '---' && lines[j].trimRight() != '...') {
      j++;
    }
    if (j < lines.length) {
      for (var k = 0; k <= j; k++) {
        literal[k] = true;
      }
      if (j > 1) out.add(FoldRegion(header: 0, first: 1, last: j, kind: FoldKind.frontMatter));
      i = j + 1;
    }
  }
  for (; i < lines.length; i++) {
    final line = lines[i];
    final f = _fence.firstMatch(line);
    if (f != null) {
      final open = f.group(1)!;
      var j = i + 1;
      while (j < lines.length) {
        final c = _fence.firstMatch(lines[j]);
        if (c != null &&
            c.group(1)![0] == open[0] &&
            c.group(1)!.length >= open.length &&
            lines[j].trim() == c.group(1)) {
          break;
        }
        j++;
      }
      final last = j < lines.length ? j : lines.length - 1;
      for (var k = i; k <= last; k++) {
        literal[k] = true;
      }
      if (last > i) out.add(FoldRegion(header: i, first: i + 1, last: last, kind: FoldKind.code));
      i = last;
      continue;
    }
    if (line.trim() == r'$$' || (line.trimLeft().startsWith(r'$$') && !line.trim().substring(2).contains(r'$$'))) {
      var j = i + 1;
      while (j < lines.length && !lines[j].trimRight().endsWith(r'$$')) {
        j++;
      }
      if (j < lines.length) {
        for (var k = i; k <= j; k++) {
          literal[k] = true;
        }
        if (j > i) out.add(FoldRegion(header: i, first: i + 1, last: j, kind: FoldKind.math));
        i = j;
      }
    }
  }

  // Fenced divs and <details>, which nest.
  final divs = <int>[];
  final details = <int>[];
  for (var i = 0; i < lines.length; i++) {
    if (literal[i]) continue;
    final line = lines[i];
    if (_divClose.hasMatch(line) && divs.isNotEmpty) {
      final open = divs.removeLast();
      if (i > open) out.add(FoldRegion(header: open, first: open + 1, last: i, kind: FoldKind.div));
    } else if (_divOpen.hasMatch(line)) {
      divs.add(i);
    }
    final t = line.trimLeft().toLowerCase();
    if (t.startsWith('<details')) details.add(i);
    if (t.contains('</details>') && details.isNotEmpty && !t.startsWith('<details')) {
      final open = details.removeLast();
      if (i > open) out.add(FoldRegion(header: open, first: open + 1, last: i, kind: FoldKind.details));
    }
  }

  // Headings: down to the next one as high or higher, without the blank
  // lines before it.
  final headings = <(int, int)>[];
  for (var i = 0; i < lines.length; i++) {
    if (literal[i]) continue;
    final m = _atx.firstMatch(lines[i]);
    if (m != null) headings.add((i, m.group(1)!.length));
  }
  for (var h = 0; h < headings.length; h++) {
    final (line, level) = headings[h];
    var end = lines.length - 1;
    for (var k = h + 1; k < headings.length; k++) {
      if (headings[k].$2 <= level) {
        end = headings[k].$1 - 1;
        break;
      }
    }
    while (end > line && _blank(lines[end])) {
      end--;
    }
    if (end > line) out.add(FoldRegion(header: line, first: line + 1, last: end, kind: FoldKind.heading, level: level));
  }

  // Quotes of more than one line.
  for (var i = 0; i < lines.length; i++) {
    if (literal[i] || !lines[i].trimLeft().startsWith('>')) continue;
    var j = i;
    while (j + 1 < lines.length && !literal[j + 1] && lines[j + 1].trimLeft().startsWith('>')) {
      j++;
    }
    if (j > i) out.add(FoldRegion(header: i, first: i + 1, last: j, kind: FoldKind.quote));
    i = j;
  }

  // List items with lines indented below them.
  for (var i = 0; i < lines.length; i++) {
    if (literal[i]) continue;
    final m = _listItem.firstMatch(lines[i]);
    if (m == null) continue;
    final indent = _indent(m.group(1)!);
    var last = i;
    for (var j = i + 1; j < lines.length; j++) {
      if (_blank(lines[j])) continue;
      if (_indent(lines[j]) <= indent) break;
      last = j;
    }
    if (last > i) out.add(FoldRegion(header: i, first: i + 1, last: last, kind: FoldKind.list));
  }

  out.sort((a, b) => a.header != b.header ? a.header - b.header : b.last - a.last);
  // One region a line: the widest.
  final seen = <int>{};
  return [
    for (final r in out)
      if (seen.add(r.header)) r,
  ];
}
