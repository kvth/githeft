import 'package:markdown/markdown.dart' as md;

/// What notes understand of Pandoc's Markdown beyond GitHub's: definition
/// lists, fenced divs (::: note), line blocks (| …), grid, simple and
/// multiline tables with captions, attributes ({#id .class key=value}) on
/// headings, code, links, images and [spans], citations ([@key]), inline
/// footnotes (^[…]) and example lists ((@)).

/// Pandoc's attributes: {#id .class key=value}.
class PandocAttributes {
  const PandocAttributes({this.id, this.classes = const [], this.values = const {}});

  final String? id;
  final List<String> classes;
  final Map<String, String> values;

  /// The attributes written between the braces, or null when [text] is no
  /// such list. A bare word is a class, as {python} is in Quarto, and "-"
  /// is .unnumbered.
  static PandocAttributes? parse(String text) {
    if (!RegExp('^\\s*(?:$_token(?:\\s+$_token)*)?\\s*\$').hasMatch(text)) return null;
    String? id;
    final classes = <String>[];
    final values = <String, String>{};
    for (final m in RegExp(_token).allMatches(text)) {
      final t = m[0]!;
      if (t == '-') {
        classes.add('unnumbered');
      } else if (t.startsWith('#')) {
        id = t.substring(1);
      } else if (t.startsWith('.')) {
        classes.add(t.substring(1));
      } else if (t.indexOf('=') case final eq when eq > 0) {
        var v = t.substring(eq + 1);
        if (v.length >= 2 && (v[0] == '"' || v[0] == "'") && v[v.length - 1] == v[0]) v = v.substring(1, v.length - 1);
        values[t.substring(0, eq)] = v;
      } else {
        classes.add(t);
      }
    }
    return PandocAttributes(id: id, classes: classes, values: values);
  }

  /// Puts them on [e] the way Pandoc writes them in HTML: the id, the
  /// classes, widths and heights of images as their style, keys HTML does
  /// not know with data- before them. [escape] escapes the values, for
  /// HTML output.
  void applyTo(md.Element e, {required bool escape}) {
    String esc(String v) => escape ? v.replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;') : v;
    if (id != null) e.attributes['id'] = esc(id!);
    if (classes.isNotEmpty) {
      e.attributes['class'] = [?e.attributes['class'], ...classes.map(esc)].join(' ');
    }
    final style = <String>[];
    for (final MapEntry(:key, :value) in values.entries) {
      if (e.tag == 'img' && (key == 'width' || key == 'height')) {
        e.attributes[key] = esc(value);
        style.add('$key: ${esc(RegExp(r'^\d+(\.\d+)?$').hasMatch(value) ? '${value}px' : value)}');
      } else {
        e.attributes[_htmlKeys.contains(key) || key.startsWith('data-') ? key : 'data-$key'] = esc(value);
      }
    }
    if (style.isNotEmpty) e.attributes['style'] = [?e.attributes['style'], ...style].join('; ');
  }

  static const _htmlKeys = {'title', 'lang', 'dir', 'style', 'width', 'height', 'alt', 'target', 'rel'};
}

/// One attribute: #id, .class, key=value, key="value", - or a bare word.
const _token = '''(?:#[^\\s{}#.="']+|\\.[^\\s{}#.="']+|[\\w:-]+=(?:"[^"\\n]*"|'[^'\\n]*'|[^\\s{}"']*)|-|[\\w:-]+)''';

/// A heading's text without the attributes at its end and their id:
/// "Intro {#start}" is ("Intro", "start").
(String, String?) headingAttributes(String text) {
  final m = RegExp(r'\s*\{([^{}]*)\}\s*$').firstMatch(text);
  final attrs = m == null ? null : PandocAttributes.parse(m[1]!);
  if (attrs == null) return (text, null);
  return (text.substring(0, m!.start), attrs.id);
}

/// Rewrites what is simplest done to the text before parsing it: example
/// lists, whose (@) and (@label) markers become numbers counting on through
/// the note, with (@label) elsewhere in the text as the number in brackets;
/// and inline footnotes, ^[text], which become footnotes listed at the end.
/// Code blocks and code spans stay as they are.
String pandocPreprocess(String text) {
  if (!text.contains('(@') && !text.contains('^[')) return text;
  final lines = text.split('\n');
  final code = _codeLines(lines);

  final labels = <String, int>{};
  final numbers = <int, int>{};
  var n = 0;
  for (var i = 0; i < lines.length; i++) {
    if (code[i]) continue;
    final m = _example.firstMatch(lines[i]);
    if (m == null) continue;
    numbers[i] = ++n;
    if (m[2]!.isNotEmpty) labels.putIfAbsent(m[2]!, () => n);
  }

  for (var i = 0; i < lines.length; i++) {
    if (code[i]) continue;
    if (numbers[i] case final number?) {
      final m = _example.firstMatch(lines[i])!;
      lines[i] = '${m[1]}$number.${lines[i].substring(m.end)}';
    }
    if (labels.isNotEmpty) {
      lines[i] = _outsideCode(
        lines[i],
        (s) => s.replaceAllMapped(RegExp(r'\(@([\w-]+)\)'), (r) => labels[r[1]] == null ? r[0]! : '(${labels[r[1]]})'),
      );
    }
  }

  final notes = <String>[];
  final out = <String>[];
  for (var i = 0; i < lines.length; i++) {
    if (code[i] || !lines[i].contains('^[')) {
      out.add(lines[i]);
      continue;
    }
    // The paragraph from here on, as a note can go on over its lines.
    var end = i;
    while (end + 1 < lines.length && !code[end + 1] && lines[end + 1].trim().isNotEmpty) {
      end++;
    }
    out.addAll(_inlineNotes(lines.sublist(i, end + 1).join('\n'), notes).split('\n'));
    i = end;
  }
  if (notes.isNotEmpty) {
    out.add('');
    for (var k = 0; k < notes.length; k++) {
      out.add('[^${_noteLabel(k + 1)}]: ${notes[k]}');
    }
  }
  return out.join('\n');
}

final _example = RegExp(r'^( {0,3})\(@([\w-]*)\)(?=[ \t])');

String _noteLabel(int n) => 'inline-note-$n';

/// Which of [lines] are in fenced code blocks (the fences included).
List<bool> _codeLines(List<String> lines) {
  final out = List.filled(lines.length, false);
  String? fence;
  for (var i = 0; i < lines.length; i++) {
    final f = RegExp(r'^\s{0,3}(`{3,}|~{3,})').firstMatch(lines[i]);
    if (f != null && (fence == null || (f[1]![0] == fence[0] && f[1]!.length >= fence.length))) {
      out[i] = true;
      fence = fence == null ? f[1] : null;
    } else {
      out[i] = fence != null;
    }
  }
  return out;
}

/// [change] applied to the parts of [line] outside `code spans`.
String _outsideCode(String line, String Function(String) change) {
  final out = StringBuffer();
  var last = 0;
  for (final m in RegExp(r'(`+)[\s\S]*?(?<!`)\1(?!`)').allMatches(line)) {
    out
      ..write(change(line.substring(last, m.start)))
      ..write(m[0]);
    last = m.end;
  }
  out.write(change(line.substring(last)));
  return out.toString();
}

/// [text] with its ^[notes] as references to footnotes, whose text goes to
/// [notes].
String _inlineNotes(String text, List<String> notes) {
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (c == '\\' && i + 1 < text.length) {
      out.write(text.substring(i, i + 2));
      i += 2;
      continue;
    }
    if (c == '`') {
      final run = RegExp(r'`+').matchAsPrefix(text, i)![0]!;
      final close = RegExp('(?<!`)$run(?!`)').firstMatch(text.substring(i + run.length));
      final end = close == null ? i + run.length : i + run.length + close.end;
      out.write(text.substring(i, end));
      i = end;
      continue;
    }
    if (c == '^' && i + 1 < text.length && text[i + 1] == '[') {
      final end = _closingBracket(text, i + 1);
      if (end != null) {
        notes.add(text.substring(i + 2, end).replaceAll(RegExp(r'\s*\n\s*'), ' ').trim());
        out.write('[^${_noteLabel(notes.length)}]');
        i = end + 1;
        continue;
      }
    }
    out.write(c);
    i++;
  }
  return out.toString();
}

/// The index of the ] that closes the [ at [open], skipping nested brackets,
/// escapes and code spans.
int? _closingBracket(String text, int open) {
  var depth = 0;
  for (var i = open; i < text.length; i++) {
    switch (text[i]) {
      case '\\':
        i++;
      case '`':
        final run = RegExp(r'`+').matchAsPrefix(text, i)![0]!;
        final close = text.indexOf(run, i + run.length);
        if (close >= 0) i = close + run.length - 1;
      case '[':
        depth++;
      case ']':
        if (--depth == 0) return i;
    }
  }
  return null;
}

/// Lines that start blocks of their own, which are no definition terms.
final _otherBlock = RegExp(r'^ {0,3}(?:#{1,6}(?:\s|$)|>|<|(?:[-*_][ \t]*){3,}$|[-*+][ \t]|\d{1,9}[.)][ \t]|\||\+[-=])');

/// Pandoc's definition lists: a term on a line of its own, then one or more
/// definitions that start with ":" or "~" and go on indented. A blank line
/// after the term makes the definitions paragraphs; without one they are
/// plain text.
///
///     Term
///     :   Definition, which goes on
///         on lines indented like this.
class DefinitionListSyntax extends md.BlockSyntax {
  const DefinitionListSyntax();

  static final _marker = RegExp(r'^ {0,2}[:~](?: +|\t)(?=\S)');

  @override
  RegExp get pattern => RegExp(r'^ {0,3}\S');

  @override
  bool canEndBlock(md.BlockParser parser) => false;

  @override
  bool canParse(md.BlockParser parser) => _startsItem(parser, 0);

  /// Whether a term starts [ahead] lines from the current one.
  static bool _startsItem(md.BlockParser parser, int ahead) {
    final term = parser.peek(ahead)?.content;
    if (term == null || term.trim().isEmpty || !RegExp(r'^ {0,3}\S').hasMatch(term)) return false;
    if (_marker.hasMatch(term) || _otherBlock.hasMatch(term)) return false;
    final next = parser.peek(ahead + 1)?.content;
    if (next == null) return false;
    if (_marker.hasMatch(next)) return true;
    return next.trim().isEmpty && (parser.peek(ahead + 2)?.content.contains(_marker) ?? false);
  }

  @override
  md.Node parse(md.BlockParser parser) {
    final items = <md.Node>[];
    while (!parser.isDone && _startsItem(parser, 0)) {
      items.add(md.Element('dt', [md.UnparsedContent(parser.current.content.trim())]));
      parser.advance();
      var loose = false;
      if (parser.current.isBlankLine) {
        loose = true;
        parser.advance();
      }
      while (!parser.isDone && _marker.hasMatch(parser.current.content)) {
        final first = parser.current.content;
        final m = _marker.firstMatch(first)!;
        final cut = m.end < 4 ? m.end : 4;
        final lines = [first.substring(m.end)];
        parser.advance();
        while (!parser.isDone) {
          final line = parser.current.content;
          if (line.trim().isEmpty) {
            var k = 1;
            while (parser.peek(k)?.isBlankLine ?? false) {
              k++;
            }
            final after = parser.peek(k)?.content;
            if (after == null || _indent(after) < cut) break;
            for (var j = 0; j < k; j++) {
              lines.add('');
              parser.advance();
            }
            continue;
          }
          if (_indent(line) >= cut) {
            lines.add(_dedent(line, cut));
          } else if (!_marker.hasMatch(line) && lines.last.trim().isNotEmpty && !_startsItem(parser, 0)) {
            // A lazy continuation of the paragraph.
            lines.add(line);
          } else {
            break;
          }
          parser.advance();
        }
        final body = md.BlockParser(lines.map(md.Line.new).toList(), parser.document).parseLines();
        items.add(
          md.Element(
            'dd',
            !loose && body.length == 1 && body.single is md.Element && (body.single as md.Element).tag == 'p'
                ? (body.single as md.Element).children!
                : body,
          ),
        );
        // Blank lines before the next definition of the same term.
        var k = 0;
        while (parser.peek(k)?.isBlankLine ?? false) {
          k++;
        }
        if (k > 0 && (parser.peek(k)?.content.contains(_marker) ?? false)) {
          loose = true;
          for (var j = 0; j < k; j++) {
            parser.advance();
          }
        }
      }
      // Blank lines before the next term.
      var k = 0;
      while (parser.peek(k)?.isBlankLine ?? false) {
        k++;
      }
      if (!_startsItem(parser, k)) break;
      for (var j = 0; j < k; j++) {
        parser.advance();
      }
    }
    return md.Element('dl', items);
  }

  static int _indent(String line) {
    var n = 0;
    for (final c in line.split('')) {
      if (c == ' ') {
        n++;
      } else if (c == '\t') {
        n += 4 - n % 4;
      } else {
        break;
      }
    }
    return n;
  }

  static String _dedent(String line, int cut) {
    var i = 0, n = 0;
    while (i < line.length && n < cut) {
      n += line[i] == '\t' ? 4 - n % 4 : 1;
      i++;
    }
    return line.substring(i);
  }
}

/// Pandoc's fenced divs: the blocks between ::: lines, the opening one
/// with attributes or a class name, as a div. They nest.
///
///     ::: warning
///     Text.
///     :::
class FencedDivSyntax extends md.BlockSyntax {
  const FencedDivSyntax();

  static final _open = RegExp(r'^ {0,3}:{3,}[ \t]*(\{[^{}]*\}|[^\s{}:][^\s{}]*)[ \t]*:*[ \t]*$');
  static final _close = RegExp(r'^ {0,3}:{3,}[ \t]*$');
  static final _fence = RegExp(r'^ {0,3}(`{3,}|~{3,})');

  @override
  RegExp get pattern => _open;

  @override
  bool canParse(md.BlockParser parser) => parser.matches(_open) && _end(parser) != null;

  /// How many lines after the current one the closing fence is.
  static int? _end(md.BlockParser parser) {
    var depth = 1;
    String? fence;
    for (var i = 1; ; i++) {
      final line = parser.peek(i)?.content;
      if (line == null) return null;
      final f = _fence.firstMatch(line);
      if (f != null && (fence == null || (f[1]![0] == fence[0] && f[1]!.length >= fence.length))) {
        fence = fence == null ? f[1] : null;
      } else if (fence != null) {
        continue;
      } else if (_open.hasMatch(line)) {
        depth++;
      } else if (_close.hasMatch(line) && --depth == 0) {
        return i;
      }
    }
  }

  @override
  md.Node parse(md.BlockParser parser) {
    final end = _end(parser)!;
    final spec = _open.firstMatch(parser.current.content)![1]!;
    final lines = <md.Line>[];
    parser.advance();
    for (var i = 1; i < end; i++) {
      lines.add(parser.current);
      parser.advance();
    }
    parser.advance();
    final div = md.Element('div', md.BlockParser(lines, parser.document).parseLines());
    final attrs = spec.startsWith('{')
        ? PandocAttributes.parse(spec.substring(1, spec.length - 1))
        : PandocAttributes(classes: [spec]);
    attrs?.applyTo(div, escape: parser.document.encodeHtml);
    return div;
  }
}

/// Pandoc's line blocks: lines that start with "| ", kept as they are
/// broken and indented, as for verse and addresses. A line that starts with
/// a space goes on from the one before.
class LineBlockSyntax extends md.BlockSyntax {
  const LineBlockSyntax();

  @override
  RegExp get pattern => RegExp(r'^\|(?: |$)');

  @override
  bool canEndBlock(md.BlockParser parser) => false;

  @override
  md.Node parse(md.BlockParser parser) {
    final lines = <String>[];
    while (!parser.isDone) {
      final line = parser.current.content;
      if (pattern.hasMatch(line)) {
        lines.add(line.length > 2 ? line.substring(2) : '');
      } else if (lines.isNotEmpty && line.startsWith(RegExp(r'[ \t]+\S'))) {
        lines.last = '${lines.last} ${line.trim()}';
      } else {
        break;
      }
      parser.advance();
    }
    final children = <md.Node>[];
    for (final l in lines) {
      if (children.isNotEmpty) children.add(md.Element.empty('br'));
      // The indentation in a span of its own, as HTML output trims the
      // text after a line break.
      final indent = l.length - l.trimLeft().length;
      if (indent > 0) children.add(md.Element('span', [md.Text('\u00a0' * indent)]));
      children.add(md.UnparsedContent(l.trimLeft()));
    }
    return md.Element('p', children)..attributes['class'] = 'line-block';
  }
}

/// A table of [rows] of cells (Markdown text) with the [head] row, if any,
/// and the columns aligned left, right or center (null: as they are).
md.Element _table(List<String>? head, List<List<String>> rows, List<String?> aligns) {
  md.Element row(List<String> cells, String tag) => md.Element('tr', [
    for (var i = 0; i < aligns.length; i++)
      md.Element(tag, [md.UnparsedContent(i < cells.length ? cells[i] : '')])..attributes.addAll({'align': ?aligns[i]}),
  ]);
  return md.Element('table', [
    if (head != null) md.Element('thead', [row(head, 'th')]),
    if (rows.isNotEmpty) md.Element('tbody', [for (final r in rows) row(r, 'td')]),
  ]);
}

String _expandTabs(String line) {
  if (!line.contains('\t')) return line;
  final out = StringBuffer();
  for (final c in line.split('')) {
    if (c == '\t') {
      out.write(' ' * (4 - out.length % 4));
    } else {
      out.write(c);
    }
  }
  return out.toString();
}

String _slice(String line, int start, int? end) {
  if (start >= line.length) return '';
  return line.substring(start, end == null || end > line.length ? line.length : end);
}

/// Pandoc's simple and multiline tables, whose columns a line of dashes
/// under the header marks out:
///
///       Right     Left     Center
///     -------     ------ ----------
///          12     12        12
///
/// Multiline tables start and end with a line of dashes across and have
/// their rows apart by blank lines; both kinds can do without a header.
class DashTableSyntax extends md.BlockSyntax {
  const DashTableSyntax();

  static final _columns = RegExp(r'^ {0,3}-{2,}(?:[ \t]+-{2,})+[ \t]*$');
  static final _across = RegExp(r'^ {0,3}-{3,}[ \t]*$');

  @override
  RegExp get pattern => RegExp(r'^ {0,3}\S');

  @override
  bool canEndBlock(md.BlockParser parser) => false;

  @override
  bool canParse(md.BlockParser parser) => _read(parser) != null;

  @override
  md.Node parse(md.BlockParser parser) {
    final (lines, table) = _read(parser)!;
    for (var i = 0; i < lines; i++) {
      parser.advance();
    }
    return table;
  }

  /// The table at the current line and how many lines it takes, or null
  /// when there is none.
  static (int, md.Element)? _read(md.BlockParser parser) {
    String? at(int i) => parser.peek(i)?.content;
    bool blank(String? l) => l == null || l.trim().isEmpty;
    final first = at(0)!;

    if (_across.hasMatch(first)) {
      // A multiline table with a header.
      final head = <String>[];
      var i = 1;
      while (!blank(at(i)) && !_columns.hasMatch(at(i)!)) {
        head.add(at(i++)!);
      }
      if (head.isEmpty || at(i) == null || !_columns.hasMatch(at(i)!)) return null;
      final columns = _dashes(at(i++)!);
      final rows = _rows(at, i);
      if (rows == null || !rows.$3) return null;
      return (rows.$1, _build(columns, head, rows.$2, multiline: true));
    }

    if (_columns.hasMatch(first)) {
      // A table without a header.
      final columns = _dashes(first);
      final rows = _rows(at, 1);
      if (rows == null || rows.$2.isEmpty) return null;
      final (end, chunks, across) = rows;
      if (!across && chunks.length != 1) return null;
      return (
        end,
        _build(
          columns,
          null,
          across
              ? chunks
              : [
                  for (final l in chunks.single) [l],
                ],
          multiline: across,
        ),
      );
    }

    if (blank(first) || at(1) == null || !_columns.hasMatch(at(1)!) || blank(at(2))) return null;
    if (_otherBlock.hasMatch(first)) return null;
    // A simple table: rows up to a blank line or a closing line of dashes.
    final columns = _dashes(at(1)!);
    final rows = <List<String>>[];
    var i = 2;
    while (!blank(at(i))) {
      final l = at(i++)!;
      if (_columns.hasMatch(l) || _across.hasMatch(l)) break;
      rows.add([l]);
    }
    return (i, _build(columns, [first], rows, multiline: false));
  }

  /// The rows from line [from] on up to a closing line of dashes: how many
  /// lines from the start that is, the chunks of lines between blank lines,
  /// and whether the closing line goes across (a multiline table) or
  /// marks the columns (a simple one). Null without a closing line.
  static (int, List<List<String>>, bool)? _rows(String? Function(int) at, int from) {
    final chunks = <List<String>>[];
    var chunk = <String>[];
    for (var i = from; ; i++) {
      final l = at(i);
      if (l == null) return null;
      if (_across.hasMatch(l) || _columns.hasMatch(l)) {
        if (chunk.isNotEmpty) chunks.add(chunk);
        return (i + 1, chunks, _across.hasMatch(l));
      }
      if (l.trim().isEmpty) {
        // Two blank lines in a row end it without a table.
        if (chunk.isEmpty) return null;
        chunks.add(chunk);
        chunk = [];
      } else {
        chunk.add(l);
      }
    }
  }

  /// The runs of dashes in [line]: where each starts and ends.
  static List<(int, int)> _dashes(String line) => [
    for (final m in RegExp('-+').allMatches(_expandTabs(line))) (m.start, m.end),
  ];

  static md.Element _build(
    List<(int, int)> columns,
    List<String>? head,
    List<List<String>> rows, {
    required bool multiline,
  }) {
    // Each column takes the text from where its dashes start to where the
    // next one's do.
    List<String> cells(List<String> lines) => [
      for (var c = 0; c < columns.length; c++)
        [
          for (final l in lines)
            if (_slice(_expandTabs(l), c == 0 ? 0 : columns[c].$1, c + 1 < columns.length ? columns[c + 1].$1 : null)
                case final s when s.trim().isNotEmpty)
              s.trim(),
        ].join('\n'),
    ];
    // How the header (or the first row) lines up with the dashes.
    final lining = head ?? (rows.isEmpty ? <String>[] : rows.first);
    final aligns = <String?>[];
    for (var c = 0; c < columns.length; c++) {
      final (start, end) = columns[c];
      var left = false, right = false;
      for (final l in lining.map(_expandTabs)) {
        final from = c == 0 ? 0 : start;
        final s = _slice(l, from, c + 1 < columns.length ? columns[c + 1].$1 : null);
        if (s.trim().isEmpty) continue;
        final textStart = from + s.length - s.trimLeft().length;
        final textEnd = from + s.trimRight().length;
        left |= textStart <= start;
        right |= textEnd >= end;
      }
      aligns.add(
        left == right
            ? (left ? null : 'center')
            : left
            ? 'left'
            : 'right',
      );
    }
    return _table(head == null ? null : cells(head), [for (final r in rows) cells(r)], aligns);
  }
}

/// Pandoc's grid tables, drawn with + - = and |; a line of = under the
/// header, colons in it (or in the top line) for the alignment:
///
///     +-------+--------+
///     | Fruit | Price  |
///     +=======+=======:+
///     | Apple | 1.20   |
///     +-------+--------+
///
/// What a cell holds is shown as text, its list items and paragraphs on
/// lines of their own.
class GridTableSyntax extends md.BlockSyntax {
  const GridTableSyntax();

  static final _top = RegExp(r'^ {0,3}\+(?::?-+:?\+)+[ \t]*$');
  static final _border = RegExp(r'^ {0,3}\+(?::?[-=]+:?\+)+[ \t]*$');
  static final _headBorder = RegExp(r'^ {0,3}\+(?::?=+:?\+)+[ \t]*$');
  static final _line = RegExp(r'^ {0,3}[|+]');

  @override
  RegExp get pattern => _top;

  @override
  bool canParse(md.BlockParser parser) => parser.matches(_top) && _length(parser) != null;

  static int? _length(md.BlockParser parser) {
    var i = 1;
    while (_line.hasMatch(parser.peek(i)?.content ?? '')) {
      i++;
    }
    return i >= 3 && _border.hasMatch(parser.peek(i - 1)!.content) ? i : null;
  }

  @override
  md.Node parse(md.BlockParser parser) {
    final lines = <String>[];
    for (var i = _length(parser)!; i > 0; i--) {
      lines.add(_expandTabs(parser.current.content));
      parser.advance();
    }
    final top = lines.first;
    final bounds = [
      for (var i = 0; i < top.length; i++)
        if (top[i] == '+') i,
    ];
    final headAt = lines.indexWhere(_headBorder.hasMatch);
    final alignLine = headAt > 0 ? lines[headAt] : top;
    final aligns = <String?>[
      for (var c = 0; c + 1 < bounds.length; c++)
        switch ((
          _slice(alignLine, bounds[c] + 1, bounds[c + 1]).startsWith(':'),
          _slice(alignLine, bounds[c] + 1, bounds[c + 1]).endsWith(':'),
        )) {
          (true, true) => 'center',
          (true, false) => 'left',
          (false, true) => 'right',
          _ => null,
        },
    ];
    // The rows: the lines between borders.
    final head = <List<String>>[], body = <List<String>>[];
    var rowLines = <String>[];
    for (var i = 1; i < lines.length; i++) {
      if (!_border.hasMatch(lines[i])) {
        rowLines.add(lines[i]);
        continue;
      }
      if (rowLines.isNotEmpty) {
        final cells = [
          for (var c = 0; c + 1 < bounds.length; c++)
            _cell([for (final l in rowLines) _slice(l, bounds[c] + 1, bounds[c + 1])]),
        ];
        (headAt > 0 && i <= headAt ? head : body).add(cells);
      }
      rowLines = [];
    }
    return _table(
      head.isEmpty ? null : [for (var c = 0; c < aligns.length; c++) head.map((r) => r[c]).join('<br>')],
      body,
      aligns,
    );
  }

  /// A cell's lines as one line of Markdown: paragraph lines joined, list
  /// items and paragraphs apart by line breaks.
  static String _cell(List<String> lines) {
    final out = StringBuffer();
    var paragraphEnded = false;
    for (final raw in lines) {
      final l = raw.trim();
      if (l.isEmpty) {
        paragraphEnded = out.isNotEmpty;
        continue;
      }
      if (out.isNotEmpty) out.write(paragraphEnded || RegExp(r'^(?:[-*+]|\d+[.)])\s').hasMatch(l) ? '<br>' : ' ');
      out.write(l);
      paragraphEnded = false;
    }
    return out.toString();
  }
}

/// [text]{.class key=value}: a span with attributes. .underline,
/// .smallcaps and .mark format the text.
class BracketedSpanSyntax extends md.InlineSyntax {
  BracketedSpanSyntax()
    : super(
        '\\[((?:[^\\[\\]\\n]|\\[[^\\[\\]\\n]*\\])*)\\]\\{(\\s*(?:$_token(?:\\s+$_token)*)?\\s*)\\}',
        startCharacter: 0x5B,
      );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final span = md.Element('span', parser.document.parseInline(match[1]!));
    PandocAttributes.parse(match[2]!)!.applyTo(span, escape: parser.document.encodeHtml);
    parser.addNode(span);
    return true;
  }
}

/// [@key], [see @key, p. 12; @other]: citations, kept as they are written
/// (there is no bibliography to look them up in) but marked as such, with
/// their keys.
class CitationSyntax extends md.InlineSyntax {
  CitationSyntax() : super('', startCharacter: 0x5B);

  static final _pattern = RegExp(
    r'\[(?=(?:[^\[\]\n]*[\s;-])?@[\p{L}\p{N}_])([^\[\]\n]+)\](?![(\[{:])',
    unicode: true,
    multiLine: true,
  );

  @override
  RegExp get pattern => _pattern;

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final keys = [
      for (final m in RegExp(r'(?:^|[\s;-])@([\p{L}\p{N}_][\w:.#$%&+?<>~/-]*)', unicode: true).allMatches(match[1]!))
        m[1]!.replaceFirst(RegExp(r'[.:]+$'), ''),
    ];
    parser.addNode(
      md.Element('span', [md.Text('['), ...parser.document.parseInline(match[1]!), md.Text(']')])
        ..attributes['class'] = 'citation'
        ..attributes['data-cites'] = keys.join(' '),
    );
    return true;
  }
}

/// Applies the attributes in the text after the parsing: {…} after links,
/// images and code spans and at the end of headings, and the language of
/// code blocks written {.python}. Also makes paragraphs starting "Table:"
/// or ":" next to a table its caption.
void applyPandocAttributes(List<md.Node> nodes, {required bool encodeHtml}) {
  for (var i = 0; i < nodes.length; i++) {
    final node = nodes[i];
    if (node is! md.Element) continue;
    final children = node.children;
    if (RegExp(r'^h[1-6]$').hasMatch(node.tag) && children != null) {
      _trailingAttributes(children, encodeHtml)?.applyTo(node, escape: encodeHtml);
    } else if (node.tag == 'pre') {
      final code = children?.firstOrNull;
      final cls = code is md.Element ? code.attributes['class'] : null;
      if (code is md.Element && cls != null && cls.startsWith('language-{')) {
        final language = RegExp(r'^\{[.=]?([^\s{}.]+)').firstMatch(cls.substring(9))?[1];
        if (language == null) {
          code.attributes.remove('class');
        } else {
          code.attributes['class'] = 'language-$language';
        }
      }
      continue;
    } else if ((node.tag == 'img' || node.tag == 'a' || node.tag == 'code') && i + 1 < nodes.length) {
      _leadingAttributes(nodes, i + 1, encodeHtml)?.applyTo(node, escape: encodeHtml);
    } else if (node.tag == 'table' && _caption(nodes, i)) {
      i--;
    }
    if (children != null) applyPandocAttributes(children, encodeHtml: encodeHtml);
  }
}

String _unescape(String s) => s
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// The attributes in braces at the start of the text nodes from [start] on,
/// taken out of them; null if there are none.
PandocAttributes? _leadingAttributes(List<md.Node> nodes, int start, bool escaped) {
  var text = '';
  for (var i = start; i < nodes.length && nodes[i] is md.Text; i++) {
    text += (nodes[i] as md.Text).text;
  }
  final m = RegExp(r'^\{([^{}\n]*)\}').firstMatch(text);
  final attrs = m == null ? null : PandocAttributes.parse(escaped ? _unescape(m[1]!) : m[1]!);
  if (attrs == null) return null;
  var left = m!.end;
  while (left > 0) {
    final t = (nodes[start] as md.Text).text;
    if (t.length <= left) {
      nodes.removeAt(start);
      left -= t.length;
    } else {
      nodes[start] = md.Text(t.substring(left));
      left = 0;
    }
  }
  return attrs;
}

/// The attributes in braces at the end of the text nodes ending [nodes],
/// taken out of them; null if there are none.
PandocAttributes? _trailingAttributes(List<md.Node> nodes, bool escaped) {
  var text = '';
  for (var i = nodes.length - 1; i >= 0 && nodes[i] is md.Text; i--) {
    text = (nodes[i] as md.Text).text + text;
  }
  final m = RegExp(r'\s*\{([^{}\n]*)\}\s*$').firstMatch(text);
  final attrs = m == null ? null : PandocAttributes.parse(escaped ? _unescape(m[1]!) : m[1]!);
  if (attrs == null) return null;
  var left = text.length - m!.start;
  while (left > 0) {
    final t = (nodes.last as md.Text).text;
    if (t.length <= left) {
      nodes.removeLast();
      left -= t.length;
    } else {
      nodes.last = md.Text(t.substring(0, t.length - left));
      left = 0;
    }
  }
  return attrs;
}

/// Makes a paragraph right after or before the table at [index] of [nodes]
/// that starts with "Table:" or ":" its caption; returns whether it was the
/// one before.
bool _caption(List<md.Node> nodes, int index) {
  final table = nodes[index] as md.Element;
  for (final at in [index + 1, index - 1]) {
    if (at < 0 || at >= nodes.length) continue;
    final p = nodes[at];
    if (p is! md.Element || p.tag != 'p' || p.children == null || p.children!.isEmpty) continue;
    final first = p.children!.first;
    if (first is! md.Text) continue;
    final m = RegExp(r'^(?:[Tt]able)?:\s*').firstMatch(first.text);
    if (m == null) continue;
    p.children![0] = md.Text(first.text.substring(m.end));
    table.children!.insert(0, md.Element('caption', p.children));
    nodes.removeAt(at);
    return at < index;
  }
  return false;
}
