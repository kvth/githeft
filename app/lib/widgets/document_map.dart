import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/material.dart';

import 'markdown_controller.dart';

/// The whole note in small beside the text, as code editors show it in
/// place of the scroll bar: each line as bars where its words are,
/// headings and code in their colours, search matches and broken links
/// marked, and the part that shows on screen as a slider to drag. A tap
/// scrolls to that place. Folded lines take no room here either.
class DocumentMap extends StatefulWidget {
  const DocumentMap({super.key, required this.controller, required this.focus, required this.scroll});

  final MarkdownController controller;

  /// The text field's focus and scrolling.
  final FocusNode focus;
  final ScrollController scroll;

  @override
  State<DocumentMap> createState() => _DocumentMapState();
}

/// What a line is, for its colour.
enum _Kind { text, heading, code, quote, list, table, front }

class _Line {
  _Line(this.text, this.kind, this.firstRow, this.rows);
  final String text;
  final _Kind kind;
  final int firstRow, rows;
}

class _DocumentMapState extends State<DocumentMap> {
  static const _rowHeight = 2.0;

  List<_Line> _lines = const [];
  int _rows = 0;
  int _charsPerRow = 80;
  String _laidOut = '';
  double _laidOutWidth = 0;

  /// The lines shown on screen, first and last.
  int _firstShown = 0, _lastShown = 0;
  Timer? _later;
  bool _hover = false;

  /// While the slider is dragged: where the drag started and the scroll
  /// then.
  double? _dragStart, _scrollStart;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    widget.scroll.addListener(_scrolled);
    WidgetsBinding.instance.addPostFrameCallback((_) => _layout());
  }

  @override
  void didUpdateWidget(DocumentMap old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_scrolled);
      widget.scroll.addListener(_scrolled);
    }
  }

  @override
  void dispose() {
    _later?.cancel();
    widget.controller.removeListener(_changed);
    widget.scroll.removeListener(_scrolled);
    super.dispose();
  }

  RenderEditable? get _render {
    final r = widget.focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable;
    return r != null && r.attached && r.hasSize ? r : null;
  }

  /// Typing lays the map out again a moment later; the slider follows
  /// the text right away.
  void _changed() {
    if (widget.controller.text == _laidOut) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _layout());
      return;
    }
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _layout();
    });
  }

  void _scrolled() {
    if (mounted) _findShown();
  }

  void _layout() {
    if (!mounted) return;
    final render = _render;
    final c = widget.controller;
    final text = c.text;
    var charsPerRow = _charsPerRow;
    if (render != null) {
      // About as many letters as fit on a line of the text.
      final size = DefaultTextStyle.of(context).style.fontSize ?? 16;
      charsPerRow = max(20, (render.size.width / (size * 0.5)).round());
    }
    final hidden = c.hiddenLines();
    final raw = text.split('\n');
    final lines = <_Line>[];
    var row = 0;
    var fence = false;
    var front = raw.isNotEmpty && raw.first.trimRight() == '---';
    for (var i = 0; i < raw.length; i++) {
      final l = raw[i];
      final t = l.trimLeft();
      var kind = _Kind.text;
      if (front) {
        kind = _Kind.front;
        if (i > 0 && (l.trimRight() == '---' || l.trimRight() == '...')) front = false;
      } else if (t.startsWith('```') || t.startsWith('~~~')) {
        fence = !fence;
        kind = _Kind.code;
      } else if (fence) {
        kind = _Kind.code;
      } else if (RegExp(r'^#{1,6}( |$)').hasMatch(t)) {
        kind = _Kind.heading;
      } else if (t.startsWith('>')) {
        kind = _Kind.quote;
      } else if (t.startsWith('|')) {
        kind = _Kind.table;
      } else if (RegExp(r'^([-*+]|\d+[.)])\s').hasMatch(t)) {
        kind = _Kind.list;
      }
      final rows = hidden != null && hidden[i] ? 0 : max(1, (l.length / charsPerRow).ceil());
      lines.add(_Line(l, kind, row, rows));
      row += rows;
    }
    setState(() {
      _lines = lines;
      _rows = row;
      _charsPerRow = charsPerRow;
      _laidOut = text;
      _laidOutWidth = render?.size.width ?? 0;
    });
    _findShown();
  }

  /// Finds the lines at the top and the bottom of the text on screen.
  void _findShown() {
    final render = _render;
    if (render == null || _lines.isEmpty) return;
    if (render.size.width != _laidOutWidth) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _layout());
    }
    final view = widget.scroll.hasClients ? widget.scroll.position.viewportDimension : render.size.height;
    final origin = render.localToGlobal(Offset.zero);
    final top = render.getPositionForPoint(origin + const Offset(1, 1)).offset;
    final bottom = render.getPositionForPoint(origin + Offset(1, max(1, view - 1))).offset;
    final first = widget.controller.lineOf(top), last = widget.controller.lineOf(bottom);
    if (first != _firstShown || last != _lastShown) {
      setState(() {
        _firstShown = first;
        _lastShown = last;
      });
    }
  }

  /// How far the map is scrolled when it is taller than its room: as far
  /// through it as the text is.
  double _mapOffset(double height) {
    final total = _rows * _rowHeight;
    if (total <= height || !widget.scroll.hasClients) return 0;
    final p = widget.scroll.position;
    final fraction = p.maxScrollExtent <= p.minScrollExtent
        ? 0.0
        : ((p.pixels - p.minScrollExtent) / (p.maxScrollExtent - p.minScrollExtent)).clamp(0.0, 1.0);
    return fraction * (total - height);
  }

  (double, double) _slider(double offset) {
    if (_lines.isEmpty) return (0, 0);
    final first = _lines[_firstShown.clamp(0, _lines.length - 1)];
    final last = _lines[_lastShown.clamp(0, _lines.length - 1)];
    final top = first.firstRow * _rowHeight - offset;
    final bottom = (last.firstRow + max(1, last.rows)) * _rowHeight - offset;
    return (top, max(bottom, top + 8));
  }

  /// Scrolls the text so the line at [y] in the map is in the middle.
  void _jumpTo(double y, double height) {
    final render = _render;
    if (render == null || _lines.isEmpty || !widget.scroll.hasClients) return;
    final row = ((y + _mapOffset(height)) / _rowHeight).floor();
    var line = _lines.length - 1;
    for (var i = 0; i < _lines.length; i++) {
      if (_lines[i].rows > 0 && _lines[i].firstRow + _lines[i].rows > row) {
        line = i;
        break;
      }
    }
    final starts = widget.controller.lineStarts;
    final offset = starts[min(line, starts.length - 1)];
    final rect = render.getLocalRectForCaret(TextPosition(offset: offset));
    final p = widget.scroll.position;
    final to = (p.pixels + rect.top - p.viewportDimension / 2).clamp(p.minScrollExtent, p.maxScrollExtent);
    widget.scroll.jumpTo(to);
  }

  void _drag(double y, double height) {
    final start = _dragStart, scroll = _scrollStart;
    if (start == null || scroll == null || !widget.scroll.hasClients) return;
    final p = widget.scroll.position;
    final total = _rows * _rowHeight;
    final (top, bottom) = _slider(_mapOffset(height));
    final slider = bottom - top;
    // Moving the slider a whole free height scrolls the whole text.
    final room = total <= height ? total - slider : height - slider;
    if (room <= 0) return;
    final range = p.maxScrollExtent - p.minScrollExtent;
    widget.scroll.jumpTo((scroll + (y - start) / room * range).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _jumpTo(d.localPosition.dy, height),
            onVerticalDragStart: (d) {
              final (top, bottom) = _slider(_mapOffset(height));
              final y = d.localPosition.dy;
              if (y < top || y > bottom) _jumpTo(y, height);
              _dragStart = y;
              _scrollStart = widget.scroll.hasClients ? widget.scroll.offset : 0;
            },
            onVerticalDragUpdate: (d) => _drag(d.localPosition.dy, height),
            onVerticalDragEnd: (_) => _dragStart = _scrollStart = null,
            child: ListenableBuilder(
              listenable: widget.scroll,
              builder: (context, _) {
                final offset = _mapOffset(height);
                return CustomPaint(
                  size: Size(constraints.maxWidth, height),
                  painter: _MapPainter(
                    lines: _lines,
                    rowHeight: _rowHeight,
                    charsPerRow: _charsPerRow,
                    offset: offset,
                    slider: _slider(offset),
                    hover: _hover || _dragStart != null,
                    colors: colors,
                    marks: [
                      for (final l in widget.controller.markdownProblems)
                        (widget.controller.lineOf(l.range.start), MarkdownController.lintColor(colors)),
                      for (final h in widget.controller.highlights) (widget.controller.lineOf(h.start), Colors.orange),
                      for (final b in widget.controller.brokenLinks)
                        (widget.controller.lineOf(b.range.start), colors.error),
                    ],
                    text: _laidOut,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.lines,
    required this.rowHeight,
    required this.charsPerRow,
    required this.offset,
    required this.slider,
    required this.hover,
    required this.colors,
    required this.marks,
    required this.text,
  });

  final List<_Line> lines;
  final double rowHeight;
  final int charsPerRow;
  final double offset;
  final (double, double) slider;
  final bool hover;
  final ColorScheme colors;
  final List<(int, Color)> marks;
  final String text;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final perChar = (size.width - 6) / charsPerRow;
    final paints = {
      _Kind.text: Paint()..color = colors.onSurface.withValues(alpha: 0.35),
      _Kind.heading: Paint()..color = colors.primary.withValues(alpha: 0.9),
      _Kind.code: Paint()..color = colors.tertiary.withValues(alpha: 0.5),
      _Kind.quote: Paint()..color = colors.onSurfaceVariant.withValues(alpha: 0.35),
      _Kind.list: Paint()..color = colors.onSurface.withValues(alpha: 0.35),
      _Kind.table: Paint()..color = colors.secondary.withValues(alpha: 0.45),
      _Kind.front: Paint()..color = colors.onSurfaceVariant.withValues(alpha: 0.3),
    };
    final firstRow = (offset / rowHeight).floor(), lastRow = ((offset + size.height) / rowHeight).ceil();
    for (final line in lines) {
      if (line.rows == 0 || line.firstRow + line.rows < firstRow) continue;
      if (line.firstRow > lastRow) break;
      final paint = paints[line.kind]!;
      final h = line.kind == _Kind.heading ? rowHeight : rowHeight * 0.75;
      final t = line.text;
      // Bars where the words are, wrapped as the text wraps.
      for (var r = 0; r < line.rows; r++) {
        final y = (line.firstRow + r) * rowHeight - offset;
        final from = r * charsPerRow, to = min(t.length, from + charsPerRow);
        var i = from;
        while (i < to) {
          while (i < to && (t.codeUnitAt(i) == 0x20 || t.codeUnitAt(i) == 0x09)) {
            i++;
          }
          final start = i;
          while (i < to && t.codeUnitAt(i) != 0x20 && t.codeUnitAt(i) != 0x09) {
            i++;
          }
          if (i > start) {
            canvas.drawRect(Rect.fromLTWH(3 + (start - from) * perChar, y, (i - start) * perChar, h), paint);
          }
        }
      }
    }
    // Matches and broken links, at the edge.
    for (final (line, color) in marks) {
      if (line >= lines.length || lines[line].rows == 0) continue;
      final y = lines[line].firstRow * rowHeight - offset;
      canvas.drawRect(Rect.fromLTWH(size.width - 4, y - 1, 4, max(3, rowHeight * 1.5)), Paint()..color = color);
    }
    final (top, bottom) = slider;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, bottom),
      Paint()..color = colors.onSurface.withValues(alpha: hover ? 0.14 : 0.08),
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.offset != offset ||
      old.slider != slider ||
      old.hover != hover ||
      !identical(old.lines, lines) ||
      old.colors != colors ||
      !listEquals(old.marks, marks) ||
      old.text != text;
}
