import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

import 'code_highlight.dart';
import 'syntax.dart';
import 'table_editing.dart' show sortByCell;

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
      _checkbox = widget.checkboxOffset;
      final styleSheet = noteStyleSheet(theme);
      _children = MarkdownBuilder(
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
          _sortTag: _Builder(build: (e, _, _) => _sortButton(e, theme)),
        },
        paddingBuilders: const {},
        fitContent: true,
        listItemCrossAxisAlignment: MarkdownListItemCrossAxisAlignment.baseline,
        onSelectionChanged: null,
        onTapText: null,
        contextMenuBuilder: null,
        softLineBreak: false,
      ).build(parsed.nodes);
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: _children);
  }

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

/// A code block with its language's colours, scrolling sideways, with a
/// button that copies the code.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, required this.language, required this.style});

  final String code;
  final String? language;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = language == null || language!.isEmpty ? null : language;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Scrollbar(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(12, label == null ? 12 : 26, 48, 12),
              child: SelectableText.rich(
                highlightedCode(code, language, style.copyWith(backgroundColor: Colors.transparent), theme.brightness),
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
