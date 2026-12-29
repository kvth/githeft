import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;

import '../markdown/folding.dart';
import 'markdown_controller.dart';

/// The arrows beside the lines that fold (headings, code blocks, list
/// items with sub-items, …), in the room left of the text, and a ⋯ after
/// the folded ones. A tap folds or unfolds; with Shift or Alt held, or a
/// long press, the regions inside too. List items show their arrow while
/// the mouse is over the text or the cursor is on them, the others always.
class FoldGutter extends StatefulWidget {
  const FoldGutter({
    super.key,
    required this.controller,
    required this.focus,
    required this.scroll,
    required this.hovering,
    required this.width,
  });

  final MarkdownController controller;
  final FocusNode focus;
  final ScrollController scroll;

  /// Whether the mouse is over the text.
  final ValueListenable<bool> hovering;

  /// The room left of the text the arrows go in.
  final double width;

  @override
  State<FoldGutter> createState() => _FoldGutterState();
}

/// A region's first line as laid out: where it is, unscrolled, and where
/// it ends, for the ⋯.
typedef _Placed = ({FoldRegion region, double top, double height, double end, bool folded});

class _FoldGutterState extends State<FoldGutter> {
  Rect? _area;
  List<_Placed> _placed = const [];
  String _measuredText = '';
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_schedule);
    widget.hovering.addListener(_repaint);
    _schedule();
  }

  @override
  void didUpdateWidget(FoldGutter old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_schedule);
      widget.controller.addListener(_schedule);
    }
    if (old.hovering != widget.hovering) {
      old.hovering.removeListener(_repaint);
      widget.hovering.addListener(_repaint);
    }
    _schedule();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_schedule);
    widget.hovering.removeListener(_repaint);
    super.dispose();
  }

  void _repaint() => setState(() {});

  EditableTextState? get _editable => widget.focus.context?.findAncestorStateOfType<EditableTextState>();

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
    final c = widget.controller;
    if (render == null || layer == null || !render.attached || !render.hasSize || !layer.hasSize) {
      if (_placed.isNotEmpty) setState(() => _placed = const []);
      return;
    }
    final scrolled = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
    final text = c.text;
    final starts = c.lineStarts;
    final hidden = c.hiddenLines();
    final placed = <_Placed>[];
    for (final r in c.foldRegions) {
      if (hidden != null && hidden[r.header]) continue;
      final start = starts[r.header];
      final lineEnd = starts[r.first] - 1;
      if (lineEnd <= start || lineEnd > text.length) continue;
      final boxes = render.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + 1));
      if (boxes.isEmpty) continue;
      final folded = c.isFolded(r);
      // Where the line ends: the cursor there, on that line.
      final end = folded
          ? render.getLocalRectForCaret(TextPosition(offset: lineEnd, affinity: TextAffinity.upstream)).left
          : 0.0;
      final b = MarkdownController.withoutImageRoom(boxes.first.toRect());
      placed.add((region: r, top: b.top + scrolled, height: b.bottom - b.top, end: end, folded: folded));
    }
    // Down to the bottom of the editor: the text's box is only as high as
    // the text, which the front matter above it may push down.
    final origin = layer.globalToLocal(render.localToGlobal(Offset.zero));
    setState(() {
      _area = Rect.fromLTRB(origin.dx, origin.dy, origin.dx + render.size.width, max(origin.dy, layer.size.height));
      _placed = placed;
      _measuredText = text;
    });
  }

  void _toggle(FoldRegion r, {bool? recursive}) {
    final keys = HardwareKeyboard.instance;
    widget.controller.toggleFold(r, recursive: recursive ?? (keys.isShiftPressed || keys.isAltPressed));
  }

  @override
  Widget build(BuildContext context) {
    final area = _area;
    final c = widget.controller;
    if (area == null || _placed.isEmpty || _measuredText != c.text) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final sel = c.selection;
    final cursorLine = sel.isValid ? c.lineOf(sel.extentOffset) : -1;
    final hovering = widget.hovering.value;
    final w = widget.width;
    return ClipRect(
      child: ListenableBuilder(
        listenable: widget.scroll,
        builder: (context, _) {
          final scrolled = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
          final top = area.top, bottom = area.bottom;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final p in _placed)
                if (p.top - scrolled + area.top + p.height > top && p.top - scrolled + area.top < bottom) ...[
                  if (p.folded || hovering || p.region.kind != FoldKind.list || p.region.header == cursorLine)
                    Positioned(
                      left: area.left - w,
                      top: area.top + p.top - scrolled,
                      width: w,
                      height: p.height,
                      child: _Arrow(
                        folded: p.folded,
                        faint: !p.folded && !hovering,
                        color: p.folded ? colors.primary : colors.onSurfaceVariant,
                        lines: p.region.last - p.region.first + 1,
                        onTap: () => _toggle(p.region),
                        onLongPress: () => _toggle(p.region, recursive: true),
                      ),
                    ),
                  if (p.folded)
                    Positioned(
                      left: area.left + p.end + 4,
                      top: area.top + p.top - scrolled + (p.height - 18) / 2,
                      height: 18,
                      child: _Folded(
                        lines: p.region.last - p.region.first + 1,
                        colors: colors,
                        onTap: () => _toggle(p.region),
                      ),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.folded,
    required this.faint,
    required this.color,
    required this.lines,
    required this.onTap,
    required this.onLongPress,
  });

  final bool folded, faint;
  final Color color;
  final int lines;
  final VoidCallback onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: Tooltip(
        message: folded
            ? 'Unfold $lines ${lines == 1 ? 'line' : 'lines'} (Shift: and what is inside)'
            : 'Fold (Shift: what is inside too)',
        waitDuration: const Duration(milliseconds: 600),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: Icon(
                folded ? Icons.chevron_right : Icons.expand_more,
                size: 16,
                color: color.withValues(alpha: faint ? 0.45 : 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Folded extends StatelessWidget {
  const _Folded({required this.lines, required this.colors, required this.onTap});

  final int lines;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: Tooltip(
        message: '$lines ${lines == 1 ? 'line' : 'lines'} folded; tap to unfold',
        waitDuration: const Duration(milliseconds: 600),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: BorderRadius.circular(6)),
              child: Text('⋯', style: TextStyle(fontSize: 12, height: 1, color: colors.onSecondaryContainer)),
            ),
          ),
        ),
      ),
    );
  }
}
