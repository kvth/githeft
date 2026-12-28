import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

import 'code_highlight.dart';
import 'syntax.dart';
import 'table_editing.dart' show sortByCell;

/// Places in a note's text or its preview, for scrolling the one with the
/// other: how far down each heading shows at the top, by their ids, and the
/// note's end at the bottom.
typedef ScrollMarks = ({Map<String, double> headings, double end});

/// Where to scroll [to] to show what shows when [from] is scrolled to
/// [pixels]: as far between the headings around there, or the top and the
/// end, in both. [limit] is how far [to] scrolls.
double scrollAlong(ScrollMarks from, ScrollMarks to, double pixels, double limit) {
  final toEnd = to.end.clamp(0.0, limit);
  if (from.end <= 0) return 0;
  final pairs = [(0.0, 0.0)];
  final ordered = from.headings.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
  for (final MapEntry(key: id, value: x) in ordered) {
    final y = to.headings[id];
    // Headings out of order in the other, or past the end, are no help.
    if (y != null && x > pairs.last.$1 && y > pairs.last.$2 && x < from.end && y < toEnd) pairs.add((x, y));
  }
  pairs.add((from.end, toEnd));
  for (var i = 1; i < pairs.length; i++) {
    final (x0, y0) = pairs[i - 1];
    final (x1, y1) = pairs[i];
    if (pixels <= x1) return (y0 + (y1 - y0) * ((pixels - x0) / (x1 - x0)).clamp(0.0, 1.0)).clamp(0.0, limit);
  }
  return toEnd;
}

/// A note rendered: what flutter_markdown_plus shows, plus code blocks with
/// highlighting and a copy button, math, a table of contents, folded
/// <details>, links to headings and footnotes, and tables that scroll and
/// sort by a column when its header is tapped (only as shown, the text
/// stays).
class NoteMarkdown extends StatefulWidget {
  const NoteMarkdown({
    super.key,
    required this.data,
    this.imageBuilder,
    this.onTapLink,
    this.onToggleCheckbox,
    this.checkboxOffset = 0,
  });

  final String data;
  final MarkdownImageBuilder? imageBuilder;

  /// Links other than those to headings and footnotes of the note itself.
  final ValueChanged<String>? onTapLink;

  /// Tapping the n-th checkbox of the note, counted as [taskItems] counts
  /// them; without it the checkboxes cannot be changed.
  final ValueChanged<int>? onToggleCheckbox;

  /// How many checkboxes come before [data] in the note, for the folded
  /// sections, which are notes of their own.
  final int checkboxOffset;

  /// The links' targets, by the recognizers of their text.
  static final _hrefs = Expando<String>();

  /// The target of the link in a note's text at [position] on the screen,
  /// as [onTapLink] gets it.
  static String? linkAt(BuildContext context, Offset position) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, position, View.of(context).viewId);
    for (final entry in result.path) {
      if (entry.target case TextSpan(:final recognizer?)) return _hrefs[recognizer];
    }
    return null;
  }

  @override
  State<NoteMarkdown> createState() => NoteMarkdownState();
}

class NoteMarkdownState extends State<NoteMarkdown> implements MarkdownBuilderDelegate {
  final _recognizers = <GestureRecognizer>[];
  final _anchors = <String, GlobalKey>{};
  ParsedNote? _parsed;
  List<Widget> _children = const [];
  (String, ThemeData, int)? _builtFor;
  int _checkbox = 0;

  /// How the tables are shown sorted, by their place in the note: by the
  /// column with which header (so that it follows the column when it
  /// moves), and whether descending.
  final _sorts = <int, (String, bool)>{};

  /// The headings of the note.
  List<Heading> get headings => _parsed?.headings ?? const [];

  /// Scrolls to a heading or footnote by its id or text; returns whether it
  /// found it.
  bool scrollTo(String fragment) {
    final id = _parsed?.resolve(fragment);
    final target = id == null ? null : _anchors[id]?.currentContext;
    if (target == null) return false;
    Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    return true;
  }

  /// How far the scrolling around the note goes to show each heading shown
  /// at the top, by their ids, and to show the end of the note at the
  /// bottom; null before it is laid out.
  ScrollMarks? scrollMarks() {
    final box = context.findRenderObject();
    final viewport = box == null || !box.attached ? null : RenderAbstractViewport.maybeOf(box);
    if (box == null || viewport == null) return null;
    double at(RenderObject o, double alignment) => viewport.getOffsetToReveal(o, alignment).offset;
    return (
      headings: {
        for (final h in headings)
          if (_anchors[h.id]?.currentContext?.findRenderObject() case final o? when o.attached) h.id: at(o, 0),
      },
      end: at(box, 1),
    );
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  GestureRecognizer createLink(String text, String? href, String title) {
    final r = TapGestureRecognizer()..onTap = () => _tap(href);
    _recognizers.add(r);
    if (href != null) NoteMarkdown._hrefs[r] = href;
    return r;
  }

  void _tap(String? href) {
    if (href == null || href.isEmpty) return;
    if (href.startsWith('#')) {
      scrollTo(href.substring(1));
      return;
    }
    widget.onTapLink?.call(href);
  }

  @override
  TextSpan formatText(MarkdownStyleSheet styleSheet, String code) => TextSpan(style: styleSheet.code, text: code);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final key = (widget.data, theme, widget.checkboxOffset);
    if (_builtFor != key) {
      _builtFor = key;
      _disposeRecognizers();
      final parsed = _parsed = parseMarkdown(widget.data, blankLines: true);
      _sortTables(parsed.nodes, 0);
      _adapt(parsed.nodes, null);
      _checkbox = widget.checkboxOffset;
      _children = _build(parsed.nodes, parsed, noteStyleSheet(theme));
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: _children);
  }

  /// The widgets of [nodes], a part of [parsed]; the divs and definition
  /// lists in them build their insides by this too.
  List<Widget> _build(List<md.Node> nodes, ParsedNote parsed, MarkdownStyleSheet styleSheet) {
    final theme = Theme.of(context);
    return MarkdownBuilder(
      delegate: this,
      selectable: false,
      styleSheet: styleSheet,
      imageDirectory: null,
      imageBuilder: widget.imageBuilder,
      checkboxBuilder: _checkboxWidget,
      bulletBuilder: null,
      builders: {
        'hr': _Builder(build: (e, _, _) => _customBlock(e, parsed, styleSheet)),
        'pre': _Builder(build: (e, _, _) => _codeBlock(e, styleSheet)),
        'math': _Builder(build: (e, _, parent) => _inlineMath(e.attributes['tex']!, parent ?? styleSheet.p)),
        'sup': _Builder(build: (e, _, parent) => _script(e, parent ?? styleSheet.p, up: true)),
        'sub': _Builder(build: (e, _, parent) => _script(e, parent ?? styleSheet.p, up: false)),
        'kbd': _Builder(build: (e, _, parent) => _key(e.textContent, parent ?? styleSheet.p, theme)),
        _smallCapsTag: _Builder(build: (e, _, parent) => _smallCaps(e.textContent, parent ?? styleSheet.p)),
        _sizedImageTag: _Builder(build: (e, _, _) => _sizedImage(e)),
        _sortTag: _Builder(build: (e, _, _) => _sortButton(e, theme)),
      },
      paddingBuilders: const {},
      fitContent: true,
      listItemCrossAxisAlignment: MarkdownListItemCrossAxisAlignment.baseline,
      onSelectionChanged: null,
      onTapText: null,
      contextMenuBuilder: null,
      softLineBreak: false,
    ).build(nodes);
  }

  static const _smallCapsTag = 'x-smallcaps', _sizedImageTag = 'x-img';

  /// The elements of Pandoc's that flutter_markdown_plus does not know,
  /// changed into what it shows: divs, definition lists and table captions
  /// into blocks of our own (see [customBlock]) whose elements [_inside]
  /// keeps, spans into the formatting their classes stand for, and images
  /// with a width or height into [_sizedImageTag], with the [link] they
  /// are in.
  void _adapt(List<md.Node> nodes, String? link) {
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      if (node is! md.Element) continue;
      final children = node.children;
      if (children != null) _adapt(children, node.tag == 'a' ? node.attributes['href'] : link);
      switch (node.tag) {
        case 'div' || 'dl':
          nodes[i] = customBlock(node.tag);
          _inside[nodes[i] as md.Element] = node;
        case 'table':
          if (children?.firstOrNull case md.Element(tag: 'caption') && final caption) {
            children!.removeAt(0);
            final block = customBlock('caption');
            _inside[block] = md.Element('p', caption.children);
            nodes.insert(i++, block);
          }
        case 'span':
          final classes = (node.attributes['class'] ?? '').split(' ');
          final tag = classes.contains('underline')
              ? 'u'
              : classes.contains('mark') || classes.contains('highlight')
              ? 'mark'
              : classes.contains('smallcaps')
              ? _smallCapsTag
              : classes.contains('citation')
              ? 'x-cite'
              : null;
          if (tag != null) nodes[i] = md.Element(tag, children)..attributes.addAll(node.attributes);
        case 'img' when node.attributes.containsKey('width') || node.attributes.containsKey('height'):
          nodes[i] = md.Element.empty(_sizedImageTag)
            ..attributes.addAll(node.attributes)
            ..attributes.addAll({'x-href': ?link});
      }
    }
  }

  /// The elements that blocks of our own stand for.
  static final _inside = Expando<md.Element>();

  static const _sortTag = 'x-sort';

  /// Sorts the rows of the tables in [nodes] as [_sorts] says and gives
  /// their headers buttons to sort by them; [index] is the number of tables
  /// before. Returns that number after them.
  int _sortTables(List<md.Node> nodes, int index) {
    for (final node in nodes) {
      if (node is! md.Element) continue;
      if (node.tag != 'table') {
        index = _sortTables(node.children ?? const [], index);
        continue;
      }
      final table = index++;
      final sort = _sorts[table];
      int? column;
      for (final part in node.children ?? const <md.Node>[]) {
        if (part is! md.Element) continue;
        final rows = part.children?.whereType<md.Element>().toList() ?? const [];
        if (part.tag == 'thead') {
          for (final row in rows) {
            final cells = row.children?.whereType<md.Element>().toList() ?? const [];
            for (var c = 0; c < cells.length; c++) {
              final header = cells[c].textContent;
              if (column == null && header == sort?.$1) column = c;
              cells[c].children?.add(
                md.Element.empty(_sortTag)
                  ..attributes['table'] = '$table'
                  ..attributes['header'] = header
                  ..attributes['sorted'] = column != c
                      ? ''
                      : sort!.$2
                      ? 'down'
                      : 'up',
              );
            }
          }
        } else if (part.tag == 'tbody' && column != null) {
          final c = column;
          String cell(md.Element row) => row.children?.whereType<md.Element>().elementAtOrNull(c)?.textContent ?? '';
          part.children!
            ..clear()
            ..addAll(sortByCell<md.Element>(rows, cell, descending: sort!.$2));
        }
      }
    }
    return index;
  }

  /// The button in a table header that sorts the table by its column:
  /// ascending, descending, then as written.
  Widget _sortButton(md.Element e, ThemeData theme) {
    final table = int.parse(e.attributes['table']!), header = e.attributes['header']!;
    final sorted = e.attributes['sorted']!;
    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Tooltip(
          message: switch (sorted) {
            'up' => 'Sort descending',
            'down' => 'Unsort',
            _ => 'Sort ascending',
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              if (sorted == 'down') {
                _sorts.remove(table);
              } else {
                _sorts[table] = (header, sorted == 'up');
              }
              _builtFor = null;
            }),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                switch (sorted) {
                  'up' => Icons.arrow_upward,
                  'down' => Icons.arrow_downward,
                  _ => Icons.unfold_more,
                },
                size: 16,
                color: sorted.isEmpty ? theme.colorScheme.outline : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _customBlock(md.Element e, ParsedNote parsed, MarkdownStyleSheet styleSheet) => switch (customKind(e)) {
    'anchor' => SizedBox.shrink(key: _anchors.putIfAbsent(e.attributes['id']!, GlobalKey.new)),
    'math' => _DisplayMath(tex: e.attributes['tex']!, style: styleSheet.p),
    'toc' => _Toc(headings: parsed.headings, onTap: scrollTo),
    'details' => _details(e),
    'div' => _div(_inside[e]!, parsed, styleSheet),
    'dl' => _definitions(_inside[e]!, parsed, styleSheet),
    'caption' => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _build(
        [_inside[e]!],
        parsed,
        styleSheet.copyWith(
          p: styleSheet.p?.copyWith(fontStyle: FontStyle.italic, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    ),
    'blank' => SizedBox(height: _blankHeight(int.parse(e.attributes['lines']!), styleSheet)),
    _ => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(decoration: styleSheet.horizontalRuleDecoration),
    ),
  };

  /// The height of [lines] blank lines beyond the first: an empty
  /// paragraph each.
  double _blankHeight(int lines, MarkdownStyleSheet styleSheet) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: styleSheet.p),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final line = painter.height;
    painter.dispose();
    return lines * line + (lines - 1) * styleSheet.blockSpacing!;
  }

  /// A fenced div: a callout for the classes that stand for one (note,
  /// tip, warning, …, also as Quarto's callout-note), columns side by side
  /// for .columns, else just what is in it.
  Widget _div(md.Element div, ParsedNote parsed, MarkdownStyleSheet styleSheet) {
    final classes = (div.attributes['class'] ?? '').split(' ');
    final inside = div.children ?? const <md.Node>[];
    if (classes.contains('columns')) {
      final columns = [
        for (final c in inside)
          if (c is md.Element && customKind(c) == 'div') _inside[c]!,
      ];
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, c) in columns.indexed) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(
              flex: double.tryParse((c.attributes['width'] ?? '').replaceAll('%', ''))?.round() ?? 1,
              child: _div(c, parsed, styleSheet),
            ),
          ],
        ],
      );
    }
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _build(inside, parsed, styleSheet),
    );
    final kind = classes.map((c) => c.replaceFirst('callout-', '')).where(_callouts.containsKey).firstOrNull;
    if (kind == null) return body;
    final theme = Theme.of(context);
    final (icon, light, dark) = _callouts[kind]!;
    final color = theme.brightness == Brightness.dark ? dark : light;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  div.attributes['title'] ?? '${kind[0].toUpperCase()}${kind.substring(1)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          body,
        ],
      ),
    );
  }

  /// The classes of divs shown as callouts: their icon and colour in the
  /// light and the dark theme.
  static const _callouts = {
    'note': (Icons.info_outline, Color(0xFF0969DA), Color(0xFF4493F8)),
    'info': (Icons.info_outline, Color(0xFF0969DA), Color(0xFF4493F8)),
    'tip': (Icons.lightbulb_outline, Color(0xFF1A7F37), Color(0xFF3FB950)),
    'hint': (Icons.lightbulb_outline, Color(0xFF1A7F37), Color(0xFF3FB950)),
    'important': (Icons.feedback_outlined, Color(0xFF8250DF), Color(0xFFAB7DF8)),
    'warning': (Icons.warning_amber, Color(0xFF9A6700), Color(0xFFD29922)),
    'attention': (Icons.warning_amber, Color(0xFF9A6700), Color(0xFFD29922)),
    'caution': (Icons.report_outlined, Color(0xFFCF222E), Color(0xFFF85149)),
    'danger': (Icons.report_outlined, Color(0xFFCF222E), Color(0xFFF85149)),
    'error': (Icons.report_outlined, Color(0xFFCF222E), Color(0xFFF85149)),
  };

  /// A definition list: the terms in bold, their definitions indented
  /// below them.
  Widget _definitions(md.Element dl, ParsedNote parsed, MarkdownStyleSheet styleSheet) {
    final children = <Widget>[];
    for (final node in dl.children ?? const <md.Node>[]) {
      if (node is md.Element && node.tag == 'dt') {
        if (children.isNotEmpty) children.add(SizedBox(height: styleSheet.blockSpacing));
        children.addAll(
          _build(
            [
              md.Element('p', [md.Element('strong', node.children)]),
            ],
            parsed,
            styleSheet,
          ),
        );
      } else if (node is md.Element && node.tag == 'dd') {
        final inside = node.children ?? const <md.Node>[];
        final blocks = inside.every((c) => c is md.Text || (c is md.Element && !_isBlock(c)))
            ? [md.Element('p', inside)]
            : inside;
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 24, top: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _build(blocks, parsed, styleSheet),
            ),
          ),
        );
      } else {
        children.addAll(_build([node], parsed, styleSheet));
      }
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  static bool _isBlock(md.Element e) =>
      const {'p', 'ul', 'ol', 'blockquote', 'pre', 'table', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'hr'}.contains(e.tag);

  /// An image with the width or height its attributes give: in pixels (or
  /// other units) or as a share of the width.
  Widget _sizedImage(md.Element e) {
    final uri = Uri.tryParse(e.attributes['src'] ?? '');
    final builder = widget.imageBuilder;
    if (uri == null || builder == null) return const SizedBox.shrink();
    Widget child = builder(uri, e.attributes['title'], e.attributes['alt']);
    final width = _length(e.attributes['width']), height = _length(e.attributes['height']);
    if (width case (final w, true)) {
      child = FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: (w / 100).clamp(0.01, 1),
        child: child,
      );
    } else if (width case (final w, false)) {
      child = Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: w, child: child),
      );
    }
    if (height case (final h, false)) {
      child = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: h),
        child: child,
      );
    }
    if (e.attributes['x-href'] case final href?) {
      child = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: () => _tap(href), child: child),
      );
    }
    return child;
  }

  /// A CSS length as logical pixels, or as a percentage when it ends in %.
  static (double, bool)? _length(String? value) {
    final m = RegExp(r'^\s*(\d+(?:\.\d+)?)\s*(px|%|in|cm|mm|em|pt)?\s*$').firstMatch(value ?? '');
    if (m == null) return null;
    final n = double.parse(m[1]!);
    return switch (m[2]) {
      '%' => (n, true),
      'in' => (n * 96, false),
      'cm' => (n * 96 / 2.54, false),
      'mm' => (n * 96 / 25.4, false),
      'em' => (n * 16, false),
      'pt' => (n * 4 / 3, false),
      _ => (n, false),
    };
  }

  Widget _checkboxWidget(bool value) {
    final index = _checkbox++;
    final toggle = widget.onToggleCheckbox;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: SizedBox.square(
        dimension: 22,
        child: Checkbox(value: value, onChanged: toggle == null ? null : (_) => toggle(index)),
      ),
    );
  }

  Widget _codeBlock(md.Element pre, MarkdownStyleSheet styleSheet) {
    final code = pre.children?.firstOrNull;
    final cls = code is md.Element ? code.attributes['class'] ?? '' : '';
    final language = cls.startsWith('language-') ? cls.substring(9) : null;
    final text = pre.textContent.replaceFirst(RegExp(r'\n$'), '');
    if (language == 'math' || language == 'latex' && text.trimLeft().startsWith(r'\begin')) {
      return _DisplayMath(tex: text, style: styleSheet.p);
    }
    return CodeBlock(code: text, language: language, style: styleSheet.code!);
  }

  Widget _details(md.Element e) {
    final body = e.attributes['body'] ?? '';
    final offset = _checkbox;
    _checkbox += taskItems(body).length;
    return _Details(
      summary: e.attributes['summary'] ?? 'Details',
      open: e.attributes['open'] == 'open',
      child: NoteMarkdown(
        data: body,
        imageBuilder: widget.imageBuilder,
        onTapLink: _tap,
        onToggleCheckbox: widget.onToggleCheckbox,
        checkboxOffset: offset,
      ),
    );
  }

  /// A superscript or subscript, keeping a link (footnote references are
  /// superscript links).
  Widget _script(md.Element e, TextStyle? parent, {required bool up}) {
    final style = parent ?? const TextStyle();
    final size = (style.fontSize ?? 14) * 0.7;
    final link = _firstLink(e);
    Widget child = Text(
      e.textContent,
      style: style.copyWith(fontSize: size, color: link == null ? null : Theme.of(context).colorScheme.primary),
    );
    if (link != null) {
      child = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: () => _tap(link), child: child),
      );
    }
    return Text.rich(
      WidgetSpan(
        alignment: up ? PlaceholderAlignment.top : PlaceholderAlignment.bottom,
        child: Transform.translate(offset: Offset(0, up ? -size * 0.3 : size * 0.3), child: child),
      ),
    );
  }

  String? _firstLink(md.Node node) {
    if (node is! md.Element) return null;
    if (node.tag == 'a') return node.attributes['href'];
    for (final c in node.children ?? const <md.Node>[]) {
      if (_firstLink(c) case final href?) return href;
    }
    return null;
  }
}

/// The note's text styles: the theme's, with tables, code, highlights and
/// underlines added.
MarkdownStyleSheet noteStyleSheet(ThemeData theme) {
  final colors = theme.colorScheme;
  final dark = theme.brightness == Brightness.dark;
  final base = MarkdownStyleSheet.fromTheme(theme);
  final body = theme.textTheme.bodyMedium!;
  final sheet = base.copyWith(
    a: TextStyle(color: colors.primary, decoration: TextDecoration.underline, decorationColor: colors.primary),
    code: body.copyWith(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: body.fontSize! * 0.9,
      backgroundColor: colors.surfaceContainerHighest,
    ),
    codeblockDecoration: BoxDecoration(color: colors.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
    tableBorder: TableBorder.all(color: colors.outlineVariant, borderRadius: BorderRadius.circular(6)),
    tableHead: body.copyWith(fontWeight: FontWeight.bold),
    tableHeadCellsDecoration: BoxDecoration(color: colors.surfaceContainerHighest),
    tableCellsDecoration: BoxDecoration(color: colors.surfaceContainerLow),
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    tableColumnWidth: const _CappedColumnWidth(),
    tableVerticalAlignment: TableCellVerticalAlignment.top,
    tablePadding: const EdgeInsets.only(bottom: 8),
    blockquoteDecoration: BoxDecoration(
      color: colors.surfaceContainerLow,
      border: Border(left: BorderSide(color: colors.outlineVariant, width: 4)),
    ),
    blockquotePadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
  );
  sheet.styles['mark'] = TextStyle(
    backgroundColor: dark ? const Color(0xFF6B5B00) : const Color(0xFFFFF176),
    color: dark ? Colors.white : Colors.black,
  );
  sheet.styles['u'] = const TextStyle(decoration: TextDecoration.underline);
  sheet.styles['small'] = TextStyle(fontSize: body.fontSize! * 0.85);
  sheet.styles['x-cite'] = TextStyle(color: colors.secondary);
  return sheet;
}

/// Columns as wide as their text, up to a limit at which the text wraps;
/// being intrinsic, wider tables scroll sideways.
class _CappedColumnWidth extends IntrinsicColumnWidth {
  const _CappedColumnWidth();

  static const _max = 320.0;

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      super.maxIntrinsicWidth(cells, containerWidth).clamp(0, _max);
}

/// Builds elements. None of them is a block element of its own (see
/// [customBlock]).
class _Builder extends MarkdownElementBuilder {
  _Builder({required this.build});

  final Widget? Function(md.Element element, TextStyle? preferred, TextStyle? parent) build;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) => build(element, preferredStyle, parentStyle);
}

Widget _inlineMath(String tex, TextStyle? style) => Text.rich(
  WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Math.tex(
      tex,
      mathStyle: MathStyle.text,
      textStyle: style,
      onErrorFallback: (e) => Text('\$$tex\$', style: style?.copyWith(color: Colors.red)),
    ),
  ),
);

/// Small capitals: the lower case letters as smaller capitals.
Widget _smallCaps(String text, TextStyle? style) {
  final small = (style ?? const TextStyle()).copyWith(fontSize: (style?.fontSize ?? 14) * 0.8);
  return Text.rich(
    TextSpan(
      style: style,
      children: [
        for (final m in RegExp(r'\p{Ll}+|\P{Ll}+', unicode: true).allMatches(text))
          m[0]!.toUpperCase() != m[0] ? TextSpan(text: m[0]!.toUpperCase(), style: small) : TextSpan(text: m[0]),
      ],
    ),
  );
}

Widget _key(String text, TextStyle? style, ThemeData theme) => Text.rich(
  WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline),
          left: BorderSide(color: theme.colorScheme.outline),
          right: BorderSide(color: theme.colorScheme.outline),
          bottom: BorderSide(color: theme.colorScheme.outline, width: 2),
        ),
      ),
      child: Text(
        text,
        style: (style ?? const TextStyle()).copyWith(
          fontFamily: monoFont,
          fontFamilyFallback: monoFallback,
          fontSize: (style?.fontSize ?? 14) * 0.85,
        ),
      ),
    ),
  ),
);

/// A formula on a line of its own; wide ones scroll sideways.
class _DisplayMath extends StatelessWidget {
  const _DisplayMath({required this.tex, this.style});

  final String tex;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Align(child: _formula(context)),
          ),
        ),
      ),
    );
  }

  Widget _formula(BuildContext context) => Math.tex(
    tex,
    mathStyle: MathStyle.display,
    textStyle: style,
    onErrorFallback: (e) => Text(
      '$tex\n${e.message}',
      style: style?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontFamily: monoFont,
        fontFamilyFallback: monoFallback,
      ),
    ),
  );
}

/// A code block with its language's colours, scrolling sideways with a
/// scrollbar when its lines are too long, with a button that copies the
/// code.
class CodeBlock extends StatefulWidget {
  const CodeBlock({super.key, required this.code, required this.language, required this.style});

  final String code;
  final String? language;
  final TextStyle style;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock> {
  final _sideways = ScrollController();

  @override
  void dispose() {
    _sideways.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CodeBlock(:code, :language, :style) = widget;
    final theme = Theme.of(context);
    final label = language == null || language.isEmpty ? null : language;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Without the screen's insets, which would lift the scrollbar
          // into the code on phones with a gesture bar.
          MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            removeTop: true,
            removeRight: true,
            removeBottom: true,
            child: Scrollbar(
              controller: _sideways,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _sideways,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.fromLTRB(12, label == null ? 12 : 26, 48, 12),
                child: SelectableText.rich(
                  highlightedCode(
                    code,
                    language,
                    style.copyWith(backgroundColor: Colors.transparent),
                    theme.brightness,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Row(
              children: [
                if (label != null)
                  Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                IconButton(
                  tooltip: 'Copy',
                  icon: const Icon(Icons.copy, size: 18),
                  visualDensity: VisualDensity.compact,
                  color: theme.colorScheme.onSurfaceVariant,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) {
                      ScaffoldMessenger.maybeOf(
                        context,
                      )?.showSnackBar(const SnackBar(content: Text('Copied the code'), duration: Duration(seconds: 2)));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The table of contents: the note's headings, indented by level.
class _Toc extends StatelessWidget {
  const _Toc({required this.headings, required this.onTap});

  final List<Heading> headings;
  final bool Function(String id) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (headings.isEmpty) return const SizedBox.shrink();
    final top = headings.map((h) => h.level).reduce((a, b) => a < b ? a : b);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contents', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final h in headings)
            InkWell(
              onTap: () => onTap(h.id),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.0 * (h.level - top), 3, 0, 3),
                child: Text(h.text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
              ),
            ),
        ],
      ),
    );
  }
}

/// A folded section of <details>.
class _Details extends StatefulWidget {
  const _Details({required this.summary, required this.open, required this.child});

  final String summary;
  final bool open;
  final Widget child;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  late bool _open = widget.open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
              child: Row(
                children: [
                  Icon(_open ? Icons.arrow_drop_down : Icons.arrow_right),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.summary,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_open) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: widget.child),
        ],
      ),
    );
  }
}
