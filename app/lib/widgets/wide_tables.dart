import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;

import 'markdown_controller.dart';

/// The tables and code blocks too wide for the text, shown over it at their
/// size in strips that scroll sideways, with a scrollbar below them. The
/// text lays them out small and invisible ([MarkdownController.wideTables]),
/// so the cursor and the typing stay in the text field; taps here put its
/// cursor where they are, and the strip paints the cursor and the
/// selection.
class WideTables extends StatefulWidget {
  const WideTables({
    super.key,
    required this.controller,
    required this.focus,
    required this.scroll,
    required this.background,
  });

  final MarkdownController controller;

  /// The text field's focus and its scrolling.
  final FocusNode focus;
  final ScrollController scroll;

  /// Behind the text, to cover the text field's own cursor and selection.
  final Color background;

  @override
  State<WideTables> createState() => _WideTablesState();
}

class _WideTablesState extends State<WideTables> {
  /// Where the text is laid out in this widget, and the tables in it with
  /// their tops in the text (not scrolled).
  Rect? _area;
  List<(WideTable, double)> _tables = const [];
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_schedule);
    widget.focus.addListener(_repaint);
    _schedule();
  }

  @override
  void didUpdateWidget(WideTables old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_schedule);
      widget.controller.addListener(_schedule);
    }
    if (old.focus != widget.focus) {
      old.focus.removeListener(_repaint);
      widget.focus.addListener(_repaint);
    }
    _schedule();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_schedule);
    widget.focus.removeListener(_repaint);
    super.dispose();
  }

  void _repaint() => setState(() {});

  EditableTextState? get _editable => widget.focus.context?.findAncestorStateOfType<EditableTextState>();

  /// Finds the tables in the text once it is laid out.
  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _measure();
    });
  }

  void _measure() {
    final render = _editable?.renderEditable;
    final layer = context.findRenderObject() as RenderBox?;
    final tables = widget.controller.wideTables;
    if (render == null || layer == null || !render.attached || !render.hasSize || !layer.hasSize) {
      if (_tables.isNotEmpty) setState(() => _tables = const []);
      return;
    }
    final scrolled = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
    final length = widget.controller.text.length;
    final found = <(WideTable, double)>[];
    for (final t in tables) {
      if (t.end > length) continue;
      // The first row's glyphs are in the middle of its line.
      final boxes = render.getBoxesForSelection(TextSelection(baseOffset: t.start, extentOffset: t.start + 1));
      if (boxes.isEmpty) continue;
      final middle = (boxes.first.top + boxes.first.bottom) / 2;
      found.add((t, middle - t.rowHeight / 2 + scrolled));
    }
    // Also when only the text in a table changed.
    setState(() {
      // Down to the bottom of the editor: the text's box is only as high
      // as the text, which the front matter above it may push down.
      _area = switch (layer.globalToLocal(render.localToGlobal(Offset.zero))) {
        final o => Rect.fromLTRB(o.dx, o.dy, o.dx + render.size.width, max(o.dy, layer.size.height)),
      };
      _tables = found;
    });
  }

  @override
  Widget build(BuildContext context) {
    final area = _area;
    if (area == null || _tables.isEmpty) return const SizedBox.shrink();
    final text = widget.controller.text;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: area,
          child: ClipRect(
            child: ListenableBuilder(
              listenable: widget.scroll,
              builder: (context, _) {
                final scrolled = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final (i, (t, top)) in _tables.indexed)
                      if (t.end <= text.length)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: top - scrolled,
                          child: TextFieldTapRegion(
                            child: _Strip(
                              key: ValueKey(i),
                              table: t,
                              rows: text.substring(t.start, t.end).split('\n'),
                              controller: widget.controller,
                              focused: widget.focus.hasFocus,
                              background: widget.background,
                              onTap: _place,
                              scroll: widget.scroll,
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Puts the cursor at [offset] in the text, or selects up to [end].
  void _place(int offset, [int? end]) {
    final editable = _editable;
    widget.focus.requestFocus();
    widget.controller.selection = TextSelection(baseOffset: offset, extentOffset: end ?? offset);
    editable?.hideToolbar();
    editable?.requestKeyboard();
  }
}

/// One wide table or code block, scrolling sideways.
class _Strip extends StatefulWidget {
  const _Strip({
    super.key,
    required this.table,
    required this.rows,
    required this.controller,
    required this.focused,
    required this.background,
    required this.onTap,
    required this.scroll,
  });

  final WideTable table;
  final List<String> rows;
  final MarkdownController controller;
  final bool focused;
  final Color background;
  final void Function(int offset, [int? end]) onTap;

  /// The text's own scrolling, which drags and the mouse wheel over the
  /// table go on to.
  final ScrollController scroll;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _sideways = ScrollController();
  List<TextPainter> _painters = const [];
  List<List<InlineSpan>> _spans = const [];
  (TextStyle, TextScaler, ColorScheme)? _laidOut;
  TextSelection? _shownSelection;
  Drag? _drag;
  ({Offset at, Duration time})? _lastTap;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onSelection);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSelection);
    for (final p in _painters) {
      p.dispose();
    }
    _sideways.dispose();
    super.dispose();
  }

  /// Keeps the cursor in sight when it moves in this table.
  void _onSelection() {
    final sel = widget.controller.selection;
    if (sel == _shownSelection) return;
    _shownSelection = sel;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sideways.hasClients) return;
      final caret = _caret(sel.extentOffset);
      if (caret == null) return;
      final x = caret.dx, view = _sideways.position.viewportDimension, at = _sideways.offset;
      const margin = 24.0;
      // Out of sight, the cursor comes into the middle.
      if (x < at + margin || x > at + view - margin) {
        _sideways.jumpTo((x - view / 2).clamp(0, _sideways.position.maxScrollExtent));
      }
    });
  }

  /// Where the cursor is at [offset], in this table's content, or null when
  /// it is not in it.
  Offset? _caret(int offset) {
    var start = widget.table.start;
    for (var r = 0; r < _painters.length; r++) {
      final end = start + widget.rows[r].length;
      if (offset >= start && offset <= end) {
        final p = _painters[r].getOffsetForCaret(TextPosition(offset: offset - start), Rect.zero);
        return Offset(p.dx, r * widget.table.rowHeight);
      }
      start = end + 1;
    }
    return null;
  }

  /// Lays out the rows; those that are as they were keep their layout, as
  /// a code block can have many.
  void _layout(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final colors = Theme.of(context).colorScheme;
    final style = widget.table.style;
    final key = (style, scaler, colors);
    final lines = widget.table.lines;
    final spans = [
      for (final (r, row) in widget.rows.indexed)
        lines != null && r < lines.length ? lines[r] : widget.controller.rowSpans(row, style, colors),
    ];
    final same = _laidOut == key;
    if (same && spans.length == _spans.length) {
      var changed = false;
      for (var r = 0; r < spans.length && !changed; r++) {
        changed = !listEquals(spans[r], _spans[r]);
      }
      if (!changed) return;
    }
    final kept = <TextPainter>{};
    final painters = <TextPainter>[];
    for (var r = 0; r < spans.length; r++) {
      if (same && r < _spans.length && listEquals(spans[r], _spans[r])) {
        kept.add(_painters[r]);
        painters.add(_painters[r]);
        continue;
      }
      painters.add(
        TextPainter(
          text: TextSpan(style: style, children: spans[r]),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout(),
      );
    }
    for (final p in _painters) {
      if (!kept.contains(p)) p.dispose();
    }
    _laidOut = key;
    _spans = spans;
    _painters = painters;
  }

  /// The text offset at [at] in this table's content.
  int _offsetAt(Offset at) {
    final h = widget.table.rowHeight;
    final r = (at.dy / h).floor().clamp(0, _painters.length - 1);
    var start = widget.table.start;
    for (var i = 0; i < r; i++) {
      start += widget.rows[i].length + 1;
    }
    return start + _painters[r].getPositionForOffset(Offset(at.dx, h / 2)).offset;
  }

  void _tapUp(TapUpDetails d) {
    final offset = _offsetAt(d.localPosition);
    final last = _lastTap;
    final now = Duration(microseconds: DateTime.now().microsecondsSinceEpoch);
    _lastTap = (at: d.localPosition, time: now);
    if (last != null && now - last.time < kDoubleTapTimeout && (d.localPosition - last.at).distance < kDoubleTapSlop) {
      _lastTap = null;
      _selectWord(offset);
      return;
    }
    widget.onTap(offset);
  }

  void _selectWord(int offset) {
    final text = widget.controller.text;
    bool word(int i) => i >= 0 && i < text.length && RegExp(r'[\p{L}\p{N}_]', unicode: true).hasMatch(text[i]);
    var a = offset, b = offset;
    while (word(a - 1)) {
      a--;
    }
    while (word(b)) {
      b++;
    }
    widget.onTap(a, b);
  }

  @override
  Widget build(BuildContext context) {
    _layout(context);
    final theme = Theme.of(context);
    final h = widget.table.rowHeight;
    final width = _painters.fold(0.0, (w, p) => max(w, p.width)) + 8;
    final height = h * widget.rows.length + MarkdownController.tableBarSpace;
    return LayoutBuilder(builder: (context, constraints) => _scrolling(theme, constraints.maxWidth, width, height));
  }

  Widget _scrolling(ThemeData theme, double viewport, double width, double height) {
    final h = widget.table.rowHeight;
    final selection = theme.textSelectionTheme;
    return SizedBox(
      height: height,
      child: Listener(
        // Up and down the wheel scrolls the text.
        onPointerSignal: (e) {
          if (e is! PointerScrollEvent || e.scrollDelta.dy == 0 || !widget.scroll.hasClients) return;
          if (HardwareKeyboard.instance.isShiftPressed) return;
          GestureBinding.instance.pointerSignalResolver.register(e, (e) {
            final position = widget.scroll.position;
            position.pointerScroll((e as PointerScrollEvent).scrollDelta.dy);
          });
        },
        // The scrollbar keeps clear of the screen's insets, which would put
        // it over the last row on phones with a gesture bar.
        child: MediaQuery.removePadding(
          context: context,
          removeLeft: true,
          removeTop: true,
          removeRight: true,
          removeBottom: true,
          child: Scrollbar(
            controller: _sideways,
            thumbVisibility: true,
            interactive: true,
            child: SingleChildScrollView(
              controller: _sideways,
              scrollDirection: Axis.horizontal,
              child: MouseRegion(
                cursor: SystemMouseCursors.text,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: _tapUp,
                  onLongPressStart: (d) => _selectWord(_offsetAt(d.localPosition)),
                  // Up and down drags scroll the text.
                  onVerticalDragStart: (d) {
                    if (widget.scroll.hasClients) _drag = widget.scroll.position.drag(d, () => _drag = null);
                  },
                  onVerticalDragUpdate: (d) => _drag?.update(d),
                  onVerticalDragEnd: (d) => _drag?.end(d),
                  onVerticalDragCancel: () => _drag?.cancel(),
                  child: CustomPaint(
                    size: Size(max(width, viewport), height),
                    painter: _StripPainter(
                      painters: _painters,
                      rows: widget.rows,
                      start: widget.table.start,
                      rowHeight: h,
                      selection: widget.controller.selection,
                      focused: widget.focused,
                      background: widget.background,
                      selectionColor: selection.selectionColor ?? theme.colorScheme.primary.withValues(alpha: 0.4),
                      cursorColor: selection.cursorColor ?? theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter({
    required this.painters,
    required this.rows,
    required this.start,
    required this.rowHeight,
    required this.selection,
    required this.focused,
    required this.background,
    required this.selectionColor,
    required this.cursorColor,
  });

  final List<TextPainter> painters;
  final List<String> rows;
  final int start;
  final double rowHeight;
  final TextSelection selection;
  final bool focused;
  final Color background, selectionColor, cursorColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    // Only the rows in sight: a code block can be long.
    final clip = canvas.getLocalClipBounds();
    var at = start;
    for (var r = 0; r < painters.length; r++) {
      final p = painters[r];
      final top = r * rowHeight + (rowHeight - p.height) / 2;
      final end = at + rows[r].length;
      if (top > clip.bottom || top + rowHeight < clip.top) {
        at = end + 1;
        continue;
      }
      if (selection.isValid && !selection.isCollapsed) {
        // The line break at the end counts, as a little room.
        final a = max(selection.start, at), b = min(selection.end, end + 1);
        if (a < b) {
          final paint = Paint()..color = selectionColor;
          for (final box in p.getBoxesForSelection(TextSelection(baseOffset: a - at, extentOffset: min(b, end) - at))) {
            canvas.drawRect(box.toRect().shift(Offset(0, top)), paint);
          }
          if (b > end) {
            final x = p.getOffsetForCaret(TextPosition(offset: rows[r].length), Rect.zero).dx;
            canvas.drawRect(Rect.fromLTWH(x, top, 6, p.height), paint);
          }
        }
      }
      p.paint(canvas, Offset(0, top));
      if (focused &&
          selection.isValid &&
          selection.isCollapsed &&
          selection.baseOffset >= at &&
          selection.baseOffset <= end) {
        final x = p.getOffsetForCaret(TextPosition(offset: selection.baseOffset - at), Rect.zero).dx;
        canvas.drawRect(Rect.fromLTWH(x, top, 2, p.height), Paint()..color = cursorColor);
      }
      at = end + 1;
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.painters != painters ||
      old.selection != selection ||
      old.focused != focused ||
      old.background != background ||
      old.start != start ||
      old.selectionColor != selectionColor ||
      old.cursorColor != cursorColor;
}
