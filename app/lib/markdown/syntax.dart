import 'package:markdown/markdown.dart' as md;

import 'pandoc.dart';

/// How notes are parsed, for the preview and for exporting them: GitHub
/// flavoured Markdown plus what other note apps understand, like wiki links,
/// math, ==highlights==, ~sub~ and ^super^scripts, :emoji:, footnotes, a
/// [TOC] and some HTML (<details>, <kbd>, <u>, <br>), and much of Pandoc's
/// Markdown (see pandoc.dart).

/// A heading of the note, for the table of contents and links to it.
class Heading {
  const Heading(this.level, this.text, this.id);

  final int level;
  final String text;

  /// The anchor that links to it: #my-heading.
  final String id;
}

/// A parsed note.
class ParsedNote {
  ParsedNote(this.nodes, this.headings);

  final List<md.Node> nodes;
  final List<Heading> headings;

  /// The id of the heading or footnote [fragment] (without the #) points
  /// to: its id, or its text the way it would be written as an id.
  String? resolve(String fragment) {
    final f = Uri.decodeComponent(fragment);
    for (final h in headings) {
      if (h.id == f) return h.id;
    }
    final slug = slugify(f);
    for (final h in headings) {
      if (h.id == slug || slugify(h.text) == slug) return h.id;
    }
    return f.startsWith('fn') ? f : null;
  }
}

/// Blocks of our own are empty hr elements with their kind in "x-kind":
/// "anchor" (the invisible marker before headings and footnotes that links
/// scroll to), "math", "toc", "details" and "blank". flutter_markdown_plus keeps
/// every other tag it is given a block builder for in a list that only
/// grows.
md.Element customBlock(String kind) => md.Element.empty('hr')..attributes['x-kind'] = kind;

/// The kind of a block of our own, or null.
String? customKind(md.Element e) => e.tag == 'hr' ? e.attributes['x-kind'] : null;

/// Parses Markdown text. [encodeHtml] escapes text for HTML output; the
/// preview takes it as it is. [blankLines] keeps the blank lines beyond the
/// first between blocks (see [BlankLinesSyntax]), which the preview shows.
ParsedNote parseMarkdown(String text, {bool encodeHtml = false, bool blankLines = false}) {
  final doc = md.Document(
    blockSyntaxes: [
      if (blankLines) const BlankLinesSyntax(),
      const DetailsSyntax(),
      const MathBlockSyntax(),
      const TocSyntax(),
      const FencedDivSyntax(),
      const md.FencedCodeBlockSyntax(),
      const GridTableSyntax(),
      const DashTableSyntax(),
      const md.TableSyntax(),
      const LineBlockSyntax(),
      if (blankLines) const _UnorderedListSyntax() else const md.UnorderedListWithCheckboxSyntax(),
      if (blankLines) const _OrderedListSyntax() else const md.OrderedListWithCheckboxSyntax(),
      const md.FootnoteDefSyntax(),
      const DefinitionListSyntax(),
      // HTML output has HTML blocks as they are.
      if (!encodeHtml) const HtmlTextSyntax(),
    ],
    inlineSyntaxes: [
      WikiLinkSyntax(),
      BracketedSpanSyntax(),
      CitationSyntax(),
      InlineMathSyntax(),
      HtmlCommentSyntax(),
      HtmlTagSyntax(),
      HtmlLinkSyntax(),
      HtmlImageSyntax(),
      OtherHtmlSyntax(),
      md.DelimiterSyntax(
        '=+',
        requiresDelimiterRun: true,
        allowIntraWord: true,
        startCharacter: 0x3D, // =
        tags: [md.DelimiterTag('mark', 2)],
      ),
      // ~sub~ and ~~strike~~, as Pandoc has it.
      md.DelimiterSyntax(
        '~+',
        requiresDelimiterRun: true,
        allowIntraWord: true,
        startCharacter: 0x7E, // ~
        tags: [md.DelimiterTag('sub', 1), md.DelimiterTag('del', 2)],
      ),
      md.DelimiterSyntax(
        r'\^+',
        requiresDelimiterRun: true,
        allowIntraWord: true,
        startCharacter: 0x5E, // ^
        tags: [md.DelimiterTag('sup', 1)],
      ),
      md.EmojiSyntax(),
      md.AutolinkExtensionSyntax(),
    ],
    extensionSet: md.ExtensionSet.none,
    encodeHtml: encodeHtml,
  );
  final nodes = doc.parseLines(pandocPreprocess(text.replaceAll('\r\n', '\n')).split('\n'));
  applyPandocAttributes(nodes, encodeHtml: encodeHtml);
  final headings = <Heading>[];
  _prepare(nodes, headings, <String, int>{});
  return ParsedNote(nodes, headings);
}

/// GitHub's anchors for headings: lower case, punctuation dropped, spaces
/// as dashes.
String slugify(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s_-]', unicode: true), '')
    .replaceAll(RegExp(r'\s'), '-');

const _containers = {'blockquote', 'section', 'ol', 'ul', 'li', 'div', 'dl', 'dd'};

/// Gives headings their ids and puts anchors before headings, footnotes and
/// the blocks with footnote references, which links scroll to.
void _prepare(List<md.Node> nodes, List<Heading> headings, Map<String, int> used) {
  for (var i = 0; i < nodes.length; i++) {
    final node = nodes[i];
    if (node is! md.Element) continue;
    final anchors = <String>[];
    if (RegExp(r'^h[1-6]$').hasMatch(node.tag)) {
      final text = node.textContent.trim();
      // An id of its own ({#id}) or one from its text.
      var id = node.attributes['id'] ?? slugify(text);
      final n = used[id];
      used[id] = (n ?? 0) + 1;
      if (n != null) id = '$id-$n';
      node.attributes['id'] = id;
      headings.add(Heading(int.parse(node.tag.substring(1)), text, id));
      anchors.add(id);
    } else if (node.tag == 'li' && (node.attributes['id'] ?? '').startsWith('fn-')) {
      if (node.children case final children?) {
        _prepare(children, headings, used);
        children.insert(0, _anchor(node.attributes['id']!));
      }
      continue;
    } else if (_containers.contains(node.tag)) {
      final children = node.children;
      if (children != null && !((node.tag == 'li' || node.tag == 'dd') && _isTight(children))) {
        _prepare(children, headings, used);
        continue;
      }
    }
    _footnoteRefs(node, anchors);
    for (final id in anchors.reversed) {
      nodes.insert(i, _anchor(id));
    }
    i += anchors.length;
  }
}

/// A list item without paragraphs: its children are text.
bool _isTight(List<md.Node> children) =>
    children.every((c) => c is md.Text || (c is md.Element && !_blockTags.contains(c.tag)));

const _blockTags = {
  'p',
  'ul',
  'ol',
  'blockquote',
  'pre',
  'table',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'hr',
  'div',
  'dl',
};

void _footnoteRefs(md.Node node, List<String> out) {
  if (node is! md.Element) return;
  final id = node.attributes['id'];
  if (node.tag == 'a' && id != null && id.startsWith('fnref-')) out.add(id);
  for (final c in node.children ?? const <md.Node>[]) {
    _footnoteRefs(c, out);
  }
}

md.Element _anchor(String id) => customBlock('anchor')..attributes['id'] = id;

/// [[Target]] and [[Target|label]] become links with the href wiki:Target;
/// [[#Heading]] links to a heading of the note.
class WikiLinkSyntax extends md.InlineSyntax {
  WikiLinkSyntax() : super(r'\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]', startCharacter: 0x5B);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final target = match[1]!.trim();
    final label = (match[2] ?? match[1]!).trim();
    final el = md.Element.text('a', label.startsWith('#') && match[2] == null ? label.substring(1) : label)
      ..attributes['href'] = target.startsWith('#') ? target : 'wiki:${Uri.encodeComponent(target)}';
    parser.addNode(el);
    return true;
  }
}

/// $x^2$ and \(x^2\): math in the text, as an empty "math" element with the
/// TeX in its "tex" attribute. A $ before a digit does not close, so prices
/// stay prices.
class InlineMathSyntax extends md.InlineSyntax {
  InlineMathSyntax() : super(r'\$(?!\s)((?:\\.|[^\\$\n])+?)(?<!\s)\$(?!\d)|\\\((.+?)\\\)');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.empty('math')..attributes['tex'] = (match[1] ?? match[2])!.trim());
    return true;
  }
}

/// A run of blank lines. One only ends the block before, as Markdown has
/// it; the ones beyond that become a "blank" block with their number in
/// "lines". Runs at the start and the end are dropped.
class BlankLinesSyntax extends md.BlockSyntax {
  const BlankLinesSyntax();

  @override
  RegExp get pattern => RegExp(r'^[ \t]*$');

  @override
  md.Node? parse(md.BlockParser parser) {
    final atStart = parser.previousSyntax == null;
    var lines = 0;
    while (!parser.isDone && parser.matches(pattern)) {
      lines++;
      parser.advance();
    }
    // Lists tell loose items from tight ones by this.
    parser.encounteredBlankLine = true;
    if (atStart || parser.isDone || lines < 2) return null;
    return customBlock('blank')..attributes['lines'] = '${lines - 1}';
  }
}

/// Lists eat the blank lines after them; this gives them back to
/// [BlankLinesSyntax].
mixin _GiveBackBlankLines on md.ListSyntax {
  @override
  md.Node parse(md.BlockParser parser) {
    final node = super.parse(parser);
    if (!parser.isDone) {
      do {
        parser.retreat();
      } while (parser.current.isBlankLine);
      parser.advance();
    }
    return node;
  }
}

class _UnorderedListSyntax extends md.UnorderedListWithCheckboxSyntax with _GiveBackBlankLines {
  const _UnorderedListSyntax();
}

class _OrderedListSyntax extends md.OrderedListWithCheckboxSyntax with _GiveBackBlankLines {
  const _OrderedListSyntax();
}

/// $$ … $$ on lines of their own (or on one line): a displayed formula, as
/// a "math" block with the TeX in "tex".
class MathBlockSyntax extends md.BlockSyntax {
  const MathBlockSyntax();

  @override
  RegExp get pattern => RegExp(r'^ {0,3}\$\$');

  @override
  bool canEndBlock(md.BlockParser parser) => true;

  @override
  md.Node? parse(md.BlockParser parser) {
    final first = parser.current.content.trim().substring(2);
    parser.advance();
    final lines = <String>[];
    if (first.trimRight().endsWith(r'$$')) {
      lines.add(first.trimRight().substring(0, first.trimRight().length - 2));
    } else {
      if (first.trim().isNotEmpty) lines.add(first);
      while (!parser.isDone) {
        final line = parser.current.content;
        parser.advance();
        final t = line.trimRight();
        if (t.endsWith(r'$$')) {
          lines.add(t.substring(0, t.length - 2));
          break;
        }
        lines.add(line);
      }
    }
    return customBlock('math')..attributes['tex'] = lines.join('\n').trim();
  }
}

/// [TOC], [[_TOC_]], [[toc]] or ${toc} on a line of its own: the table of
/// contents, as a "toc" block.
class TocSyntax extends md.BlockSyntax {
  const TocSyntax();

  @override
  RegExp get pattern => RegExp(r'^ {0,3}(?:\[TOC\]|\[\[_?TOC_?\]\]|\$\{TOC\})\s*$', caseSensitive: false);

  @override
  md.Node? parse(md.BlockParser parser) {
    parser.advance();
    return customBlock('toc');
  }
}

/// <details><summary>Title</summary> … </details>: a folded section, as a
/// "details" block with the "summary", the Markdown inside as
/// "body", and "open" when it starts unfolded.
class DetailsSyntax extends md.BlockSyntax {
  const DetailsSyntax();

  @override
  RegExp get pattern => RegExp(r'^ {0,3}<details(?:\s[^>]*)?>', caseSensitive: false);

  static final _open = RegExp(r'<details(?:\s[^>]*)?>', caseSensitive: false);
  static final _close = RegExp(r'</details\s*>', caseSensitive: false);

  @override
  bool canEndBlock(md.BlockParser parser) => true;

  @override
  md.Node? parse(md.BlockParser parser) {
    final lines = <String>[];
    var depth = 0;
    while (!parser.isDone) {
      final line = parser.current.content;
      lines.add(line);
      parser.advance();
      depth += _open.allMatches(line).length - _close.allMatches(line).length;
      if (depth <= 0) break;
    }
    var text = lines.join('\n');
    final open = _open.firstMatch(text)!;
    final isOpen = RegExp(r'\sopen\b', caseSensitive: false).hasMatch(open[0]!);
    text = text.substring(open.end);
    final close = _close.allMatches(text).lastOrNull;
    if (close != null) text = text.substring(0, close.start);
    var summary = 'Details';
    final s = RegExp(r'^\s*<summary(?:\s[^>]*)?>([\s\S]*?)</summary\s*>', caseSensitive: false).firstMatch(text);
    if (s != null) {
      summary = s[1]!.replaceAll(RegExp(r'<[^>]+>'), '').trim();
      text = text.substring(s.end);
    }
    return customBlock('details')
      ..attributes['summary'] = summary
      ..attributes['body'] = _dedent(text)
      ..attributes['open'] = isOpen ? 'open' : '';
  }

  /// The body's lines with the indentation they share removed, so an
  /// indented body is no code block.
  static String _dedent(String text) {
    final lines = text.split('\n');
    while (lines.isNotEmpty && lines.first.trim().isEmpty) {
      lines.removeAt(0);
    }
    final indents = [
      for (final l in lines)
        if (l.trim().isNotEmpty) l.length - l.trimLeft().length,
    ];
    final cut = indents.isEmpty ? 0 : indents.reduce((a, b) => a < b ? a : b);
    return [for (final l in lines) l.length >= cut ? l.substring(cut) : l.trimLeft()].join('\n').trim();
  }
}

/// Blocks of HTML (`<p>`, `<ul>`, `<table>`, an `<img>` on a line of its own)
/// as a paragraph of the text and images in them, which would not show at
/// all otherwise: a line for each block in them, list items with a bullet.
/// `<pre>` is a code block and `<hr>` a line.
class HtmlTextSyntax extends md.BlockSyntax {
  const HtmlTextSyntax();

  static const _html = md.HtmlBlockSyntax();

  @override
  RegExp get pattern => _html.pattern;

  @override
  bool canEndBlock(md.BlockParser parser) => _html.canEndBlock(parser);

  /// Comments, scripts and the like, whose text is not for reading.
  static final _unread = RegExp(
    r'<!--[\s\S]*?(?:-->|$)|<(script|style)\b[\s\S]*?(?:</\1\s*>|$)|<\?[\s\S]*?\?>|<![\s\S]*?>',
    caseSensitive: false,
  );
  static final _pre = RegExp(r'^<pre\b[^>]*>\n?([\s\S]*?)</pre\s*>$', caseSensitive: false);
  static final _rule = RegExp(r'^<hr\b[^>]*>$', caseSensitive: false);
  static final _cellEnd = RegExp(r'</t[dh]\s*>', caseSensitive: false);
  static final _item = RegExp(r'<li\b[^>]*>\s*', caseSensitive: false);
  static final _block = RegExp(
    r'</?(?:address|article|aside|blockquote|body|caption|center|dd|div|dl|dt|fieldset|figcaption|figure|footer|form|'
    r'h[1-6]|header|hr|html|legend|li|main|nav|ol|p|section|table|tbody|tfoot|thead|tr|ul)\b[^>]*>',
    caseSensitive: false,
  );
  static final _tag = RegExp(r'<(?!img\b)/?[A-Za-z][^>]*>', caseSensitive: false);

  @override
  md.Node? parse(md.BlockParser parser) {
    final text = _html.parseChildLines(parser).map((l) => l.content).join('\n').replaceAll(_unread, '').trim();
    if (_rule.hasMatch(text)) return md.Element.empty('hr');
    if (_pre.firstMatch(text) case final pre?) {
      final code = pre[1]!
          .replaceAll(_tag, '')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&amp;', '&');
      return md.Element('pre', [md.Element.text('code', '${code.trimRight()}\n')]);
    }
    final lines = [
      for (final part in text.replaceAll(_cellEnd, ' ').replaceAll(_item, '<li>• ').split(_block))
        if (part.replaceAll(_tag, '').trim().isNotEmpty) part.split('\n').map((l) => l.trim()).join('\n').trim(),
    ];
    return lines.isEmpty ? null : md.Element('p', [md.UnparsedContent(lines.join('<br>'))]);
  }
}

/// <!-- comments --> are left out.
class HtmlCommentSyntax extends md.InlineSyntax {
  HtmlCommentSyntax() : super(r'<!--[\s\S]*?-->', startCharacter: 0x3C);

  @override
  bool onMatch(md.InlineParser parser, Match match) => true;
}

/// The HTML tags that format text: <kbd>, <u>, <mark>, <sub>, <sup>, <s>,
/// <b>, <i>, … and <br>.
class HtmlTagSyntax extends md.InlineSyntax {
  HtmlTagSyntax()
    : super(
        r'<(kbd|u|ins|mark|sub|sup|s|del|strike|b|strong|i|em|small|code)(?:\s[^>]*)?>([\s\S]*?)</\1\s*>|<br\s*/?>',
        caseSensitive: false,
        startCharacter: 0x3C,
      );

  static const _same = {'strike': 'del', 'b': 'strong', 'i': 'em', 'ins': 'u', 's': 'del'};

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final tag = match[1]?.toLowerCase();
    if (tag == null) {
      parser.addNode(md.Element.empty('br'));
      return true;
    }
    final children = tag == 'code' || tag == 'kbd'
        ? <md.Node>[md.Text(match[2]!)]
        : parser.document.parseInline(match[2]!);
    parser.addNode(md.Element(_same[tag] ?? tag, children));
    return true;
  }
}

/// <a href="…">text</a> as a link.
class HtmlLinkSyntax extends md.InlineSyntax {
  HtmlLinkSyntax()
    : super(
        r'''<a\s[^>]*?href\s*=\s*["']([^"']*)["'][^>]*>([\s\S]*?)</a\s*>''',
        caseSensitive: false,
        startCharacter: 0x3C,
      );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element('a', parser.document.parseInline(match[2]!))..attributes['href'] = match[1]!);
    return true;
  }
}

/// <img src="…" alt="…"> as an image.
class HtmlImageSyntax extends md.InlineSyntax {
  HtmlImageSyntax() : super(r'<img\s[^>]*>', caseSensitive: false, startCharacter: 0x3C);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    String? attr(String name) =>
        RegExp('\\b$name\\s*=\\s*["\']([^"\']*)["\']', caseSensitive: false).firstMatch(match[0]!)?[1];
    final src = attr('src');
    if (src == null) return true;
    parser.addNode(
      md.Element.empty('img')
        ..attributes['src'] = src
        ..attributes['alt'] = attr('alt') ?? ''
        ..attributes.addAll({if (attr('title') case final t?) 'title': t}),
    );
    return true;
  }
}

/// Other HTML tags are left out; the text between them stays.
class OtherHtmlSyntax extends md.InlineSyntax {
  OtherHtmlSyntax() : super(r'</?[A-Za-z][\w-]*(?:\s[^<>]*)?/?>', startCharacter: 0x3C);

  @override
  bool onMatch(md.InlineParser parser, Match match) => true;
}

/// A front matter entry, for showing it.
typedef FrontMatterEntry = ({String key, String value, List<String> items});

/// Splits text into its front matter (between --- lines at the top) and
/// the rest; the front matter is null when there is none.
(String? frontMatter, String body) splitFrontMatter(String text) {
  final m = RegExp(r'^---[ \t]*\r?\n([\s\S]*?)\r?\n(?:---|\.\.\.)[ \t]*(?:\r?\n|$)').firstMatch(text);
  if (m == null) return (null, text);
  return (m[1], text.substring(m.end));
}

/// The entries of a YAML front matter, read simply: key: value, lists in
/// [brackets] or as "- item" lines; nested values as their text.
List<FrontMatterEntry> parseFrontMatter(String yaml) {
  final out = <FrontMatterEntry>[];
  String? key;
  var value = '';
  var items = <String>[];
  void flush() {
    if (key != null) out.add((key: key!, value: value, items: items));
    key = null;
    value = '';
    items = [];
  }

  String unquote(String s) {
    s = s.trim();
    if (s.length >= 2 && (s[0] == '"' || s[0] == "'") && s[s.length - 1] == s[0]) {
      return s.substring(1, s.length - 1);
    }
    return s;
  }

  for (final line in yaml.split('\n')) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    final top = RegExp(r'^([^\s:#-][^:]*):(?:\s+(.*))?$').firstMatch(line);
    if (top != null) {
      flush();
      key = top[1]!.trim();
      final v = (top[2] ?? '').trim();
      if (v.startsWith('[') && v.endsWith(']')) {
        items = [
          for (final i in v.substring(1, v.length - 1).split(','))
            if (unquote(i).isNotEmpty) unquote(i),
        ];
      } else {
        value = unquote(v);
      }
      continue;
    }
    if (key == null) continue;
    final item = RegExp(r'^\s*-\s+(.*)$').firstMatch(line);
    if (item != null) {
      items.add(unquote(item[1]!));
    } else {
      value = [if (value.isNotEmpty) value, line.trim()].join(' ');
    }
  }
  flush();
  return out;
}

/// The task list items of [text] (- [ ] and 1. [x]) outside code blocks, in
/// the order the preview shows their checkboxes, as the offsets of the
/// character between their brackets.
List<int> taskItems(String text) {
  final out = <int>[];
  String? fence;
  var offset = 0;
  for (final line in text.split('\n')) {
    final f = RegExp(r'^\s{0,3}(`{3,}|~{3,})').firstMatch(line);
    if (f != null && (fence == null || (f[1]![0] == fence[0] && f[1]!.length >= fence.length))) {
      fence = fence == null ? f[1] : null;
    } else if (fence == null) {
      final m = RegExp(r'^(\s*(?:>\s?)*(?:[:~]\s+)?(?:[-*+]|\d+[.)]|\(@[\w-]*\))\s+)\[[ xX]\]').firstMatch(line);
      if (m != null) out.add(offset + m[1]!.length + 1);
    }
    offset += line.length + 1;
  }
  return out;
}
