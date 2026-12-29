import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'markdown_controller.dart';

/// The numbers of the lines beside a text field's text, as code editors
/// show them: right aligned in the room left of the text, one per line
/// (not per wrapped row), the cursor's line stronger. Lines [hidden] says
/// are folded get none. It paints from the field's own layout, so it
/// follows scrolling, wrapping and folding as they happen.
class LineNumbers extends LeafRenderObjectWidget {
  const LineNumbers({
    super.key,
    required this.controller,
    required this.focus,
    required this.scroll,
    required this.style,
    required this.right,
    this.hidden,
  });

  final TextEditingController controller;

  /// The field's focus node, to find its text.
  final FocusNode focus;
  final ScrollController? scroll;

  /// The numbers' style: its size and colour.
  final TextStyle style;

  /// How far left of the text the numbers end.
  final double right;

  /// Which lines are folded, or null when none are.
  final List<bool>? Function()? hidden;

  /// The room the numbers need left of the text for a text of [lines]
  /// lines: as wide as its widest number (two digits at least), and a gap.
  static double widthFor(int lines, TextStyle style, TextScaler scaler) {
    final digits = max(2, '$lines'.length);
    final p = TextPainter(
      text: TextSpan(text: '0' * digits, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final w = p.width;
    p.dispose();
    return w + 10;
  }

  @override
  RenderObject createRenderObject(BuildContext context) => RenderLineNumbers(
    controller: controller,
    focus: focus,
    scroll: scroll,
    style: style,
    right: right,
    hidden: hidden,
    scaler: MediaQuery.textScalerOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderLineNumbers renderObject) {
    renderObject
      ..controller = controller
      ..focus = focus
      ..scroll = scroll
      ..style = style
      ..right = right
      ..hidden = hidden
      ..scaler = MediaQuery.textScalerOf(context);
  }
}

/// Paints [LineNumbers].
class RenderLineNumbers extends RenderBox {
  RenderLineNumbers({
    required TextEditingController controller,
    required this.focus,
    required ScrollController? scroll,
    required TextStyle style,
    required double right,
    required this.hidden,
    required TextScaler scaler,
  }) : _controller = controller,
       _scroll = scroll,
       _style = style,
       _right = right,
       _scaler = scaler;

  FocusNode focus;
  List<bool>? Function()? hidden;

  TextEditingController _controller;
  set controller(TextEditingController v) {
    if (v == _controller) return;
    if (attached) _controller.removeListener(markNeedsPaint);
    _controller = v;
    if (attached) _controller.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  ScrollController? _scroll;
  set scroll(ScrollController? v) {
    if (v == _scroll) return;
    if (attached) _scroll?.removeListener(markNeedsPaint);
    _scroll = v;
    if (attached) _scroll?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  TextStyle _style;
  set style(TextStyle v) {
    if (v == _style) return;
    _style = v;
    _painters.clear();
    markNeedsPaint();
  }

  double _right;
  set right(double v) {
    if (v == _right) return;
    _right = v;
    markNeedsPaint();
  }

  TextScaler _scaler;
  set scaler(TextScaler v) {
    if (v == _scaler) return;
    _scaler = v;
    _painters.clear();
    markNeedsPaint();
  }

  bool _retrying = false;

  /// The numbers laid out, by number and whether it is the cursor's line.
  final _painters = <(int, bool), TextPainter>{};

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(markNeedsPaint);
    _scroll?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _controller.removeListener(markNeedsPaint);
    _scroll?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    for (final p in _painters.values) {
      p.dispose();
    }
    super.dispose();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => false;

  RenderEditable? get _editable => focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable;

  TextPainter _painter(int number, bool current) {
    if (_painters.length > 400) {
      for (final p in _painters.values) {
        p.dispose();
      }
      _painters.clear();
    }
    return _painters.putIfAbsent(
      (number, current),
      () => TextPainter(
        text: TextSpan(
          text: '$number',
          style: _style.copyWith(color: current ? _style.color : _style.color?.withValues(alpha: 0.55)),
        ),
        textDirection: TextDirection.ltr,
        textScaler: _scaler,
      )..layout(),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final render = _editable;
    if (render == null || !render.attached || !render.hasSize) {
      // The field is not laid out yet: try again after the frame.
      if (!_retrying) {
        _retrying = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _retrying = false;
          if (attached) markNeedsPaint();
        });
      }
      return;
    }
    final text = _controller.text;
    final origin = globalToLocal(render.localToGlobal(Offset.zero));
    final canvas = context.canvas;
    canvas.save();
    canvas.clipRect(offset & size);
    final hiddenLines = hidden?.call();
    final sel = _controller.selection;
    var cursorLine = -1;
    // Where each line starts, and the cursor's line.
    final starts = <int>[0];
    for (var i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) == 10) {
        if (sel.isValid && sel.extentOffset > i) cursorLine = starts.length;
        starts.add(i + 1);
      }
    }
    if (sel.isValid && cursorLine < 0) cursorLine = 0;
    // The first line in sight: at the top of this box.
    final top = render.getPositionForPoint(render.localToGlobal(Offset(0, max(0, -origin.dy))));
    var first = _lineOf(starts, top.offset);
    first = max(0, first - 1);
    for (var i = first; i < starts.length; i++) {
      if (hiddenLines != null && i < hiddenLines.length && hiddenLines[i]) continue;
      final start = starts[i];
      final end = i + 1 < starts.length ? starts[i + 1] - 1 : text.length;
      Rect line;
      if (end > start) {
        final boxes = render.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + 1));
        if (boxes.isEmpty) continue;
        line = MarkdownController.withoutImageRoom(boxes.first.toRect());
      } else {
        line = render.getLocalRectForCaret(TextPosition(offset: start));
      }
      final y = origin.dy + line.top;
      if (y > size.height) break;
      if (y + line.height < 0) continue;
      final p = _painter(i + 1, i == cursorLine);
      // On the line's baseline, roughly: centred on its first row.
      final dy = y + (line.height - p.height) / 2;
      p.paint(canvas, offset + Offset(origin.dx - _right - p.width, dy));
    }
    canvas.restore();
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
}
