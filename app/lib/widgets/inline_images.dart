import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'markdown_controller.dart';
import 'note_preview.dart' show NoteImage, PreviewImage;
import 'notebook_files.dart' show showImage;

/// The images of image links, shown below their lines in the room the
/// text leaves for them ([MarkdownController.inlineImages]), and beside
/// each link's line, in the room left of the text, an arrow that folds or
/// unfolds its image. A tap on an image shows it full screen.
class InlineImages extends StatefulWidget {
  const InlineImages({
    super.key,
    required this.controller,
    required this.focus,
    required this.scroll,
    required this.hovering,
    required this.gutter,
    required this.background,
    required this.notebookId,
    required this.folder,
  });

  final MarkdownController controller;

  /// The text field's focus and its scrolling.
  final FocusNode focus;
  final ScrollController scroll;

  /// Whether the mouse is over the text, which shows the arrows in full.
  final ValueListenable<bool> hovering;

  /// The room left of the text the arrows go in.
  final double gutter;

  /// Behind the text, to cover the selection of the room's "[".
  final Color background;

  /// Where relative image paths are found.
  final String notebookId, folder;

  @override
  State<InlineImages> createState() => _InlineImagesState();
}

/// An image link as laid out, unscrolled: its "!", and the top of the room
/// below its line when its image shows.
typedef _Placed = ({InlineImage image, double left, double top, double height, double? room});

class _InlineImagesState extends State<InlineImages> {
  Rect? _area;
  List<_Placed> _placed = const [];
  String _measuredText = '';
  bool _scheduled = false;

  /// The cursor, unscrolled, when it is on a line with images below it:
  /// the text field draws it in the middle of the line and the room, as
  /// all the text on the line has boxes that high, so it is drawn here,
  /// blinking like the text field's.
  Rect? _caret;
  Timer? _blink;
  bool _blinkOn = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_schedule);
    widget.focus.addListener(_schedule);
    widget.hovering.addListener(_repaint);
    _schedule();
  }

  @override
  void didUpdateWidget(InlineImages old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_schedule);
      widget.controller.addListener(_schedule);
    }
    if (old.focus != widget.focus) {
      old.focus.removeListener(_schedule);
      widget.focus.addListener(_schedule);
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
    widget.focus.removeListener(_schedule);
    widget.hovering.removeListener(_repaint);
    _blink?.cancel();
    super.dispose();
  }

  void _repaint() => setState(() {});

  EditableTextState? get _editable => widget.focus.context?.findAncestorStateOfType<EditableTextState>();

  /// Finds the image links once the text is laid out.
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
    final length = c.text.length;
    final placed = <_Placed>[];
    for (final image in c.inlineImages) {
      if (image.end > length) continue;
      final bang = render.getBoxesForSelection(TextSelection(baseOffset: image.start, extentOffset: image.start + 1));
      if (bang.isEmpty) continue;
      final b = MarkdownController.withoutImageRoom(bang.first.toRect());
      double? room;
      if (image.shown) {
        // The "[" goes down to the bottom of the room.
        final bracket = render.getBoxesForSelection(
          TextSelection(baseOffset: image.start + 1, extentOffset: image.start + 2),
        );
        if (bracket.isNotEmpty) room = bracket.first.bottom - MarkdownController.imageRoom + scrolled;
      }
      placed.add((image: image, left: b.left, top: b.top + scrolled, height: b.bottom - b.top, room: room));
    }
    Rect? caret;
    final sel = c.selection;
    if (sel.isValid && sel.isCollapsed && widget.focus.hasFocus) {
      final r = render.getLocalRectForCaret(sel.extent).shift(Offset(0, scrolled));
      for (final p in placed) {
        if (p.room case final room? when r.center.dy > p.top && r.center.dy < room + MarkdownController.imageRoom) {
          caret = Rect.fromLTWH(r.left, p.top + (p.height - r.height) / 2, r.width, r.height);
          break;
        }
      }
    }
    if (caret != _caret) {
      _blink?.cancel();
      _blinkOn = true;
      _blink = caret == null
          ? null
          : Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() => _blinkOn = !_blinkOn));
    }
    // Down to the bottom of the editor: the text's box is only as high as
    // the text, which the front matter above it may push down.
    final origin = layer.globalToLocal(render.localToGlobal(Offset.zero));
    setState(() {
      _area = Rect.fromLTRB(origin.dx, origin.dy, origin.dx + render.size.width, max(origin.dy, layer.size.height));
      _placed = placed;
      _measuredText = c.text;
      _caret = caret;
    });
  }

  @override
  Widget build(BuildContext context) {
    final area = _area;
    final c = widget.controller;
    if (area == null || _placed.isEmpty || _measuredText != c.text) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final hovering = widget.hovering.value;
    final caret = _caret;
    // The lines with a fold arrow keep it; their images fold from the
    // setting only.
    final folding = {for (final r in c.foldRegions) r.header};
    // One arrow a line, for all of its images; one row of images below
    // each line.
    final arrows = <double, List<_Placed>>{};
    final rows = <double, List<_Placed>>{};
    for (final p in _placed) {
      if (!folding.contains(c.lineOf(p.image.start))) (arrows[p.top] ??= []).add(p);
      if (p.room case final room?) (rows[room] ??= []).add(p);
    }
    final w = widget.gutter;
    return ClipRect(
      child: ListenableBuilder(
        listenable: widget.scroll,
        builder: (context, _) {
          final scrolled = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
          bool visible(double top, double height) =>
              area.top + top - scrolled + height > area.top && area.top + top - scrolled < area.bottom;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final MapEntry(key: room, value: images) in rows.entries)
                if (visible(room, MarkdownController.imageRoom)) ...[
                  Positioned(
                    left: area.left,
                    width: area.width,
                    top: area.top + room - scrolled,
                    height: MarkdownController.imageRoom,
                    child: IgnorePointer(child: ColoredBox(color: widget.background)),
                  ),
                  Positioned(
                    left: area.left + images.first.left,
                    width: max(0, area.width - images.first.left),
                    top: area.top + room - scrolled + MarkdownController.imageGap,
                    height: MarkdownController.imageHeight,
                    child: TextFieldTapRegion(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          for (final p in images)
                            Flexible(
                              child: _Image(
                                key: ValueKey(p.image.target),
                                link: p.image.link,
                                target: p.image.target,
                                notebookId: widget.notebookId,
                                folder: widget.folder,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              if (caret != null && _blinkOn && widget.focus.hasFocus)
                Positioned(
                  left: area.left + caret.left,
                  top: area.top + caret.top - scrolled,
                  width: 2,
                  height: caret.height,
                  child: IgnorePointer(
                    child: ColoredBox(color: TextSelectionTheme.of(context).cursorColor ?? colors.primary),
                  ),
                ),
              for (final MapEntry(key: top, value: images) in arrows.entries)
                if (visible(top, images.first.height))
                  Positioned(
                    left: area.left - w,
                    top: area.top + top - scrolled,
                    width: w,
                    height: images.first.height,
                    child: _Arrow(
                      shown: images.first.image.shown,
                      faint: !hovering,
                      colors: colors,
                      onTap: () => c.showImages([for (final p in images) p.image.start], !images.first.image.shown),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// An image in its room, as high as the room at most; a box as large
/// while it loads.
class _Image extends StatelessWidget {
  const _Image({super.key, required this.link, required this.target, required this.notebookId, required this.folder});

  /// The link's "[alt](target "title")".
  final String link;
  final String target;
  final String notebookId, folder;

  static final _title = RegExp(r'''\s+(?:"([^"]*)"|'([^']*)')\s*\)$''');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final uri = Uri.tryParse(target);
    final alt = link.substring(1, max(1, link.indexOf('](')));
    final title = switch (_title.firstMatch(link)) {
      final m? => m.group(1) ?? m.group(2),
      null => null,
    };
    final loading = Container(
      width: MarkdownController.imageHeight * 4 / 3,
      height: MarkdownController.imageHeight,
      decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
      child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
    );
    if (uri == null) return Align(alignment: Alignment.topLeft, child: loading);
    final invert = PreviewImage.inverted(context, title);
    NoteImage image({BoxFit? fit, Widget? loading}) => NoteImage(
      notebookId: notebookId,
      folder: folder,
      uri: uri,
      alt: alt,
      fit: fit,
      invert: invert,
      loading: loading,
    );
    return Align(
      alignment: Alignment.topLeft,
      child: Tooltip(
        message: alt.isNotEmpty ? alt : p.posix.basename(Uri.decodeComponent(uri.path)),
        waitDuration: const Duration(milliseconds: 600),
        child: MouseRegion(
          cursor: SystemMouseCursors.zoomIn,
          child: GestureDetector(
            onTap: () => showImage(
              context,
              title: alt.isNotEmpty ? alt : p.posix.basename(Uri.decodeComponent(uri.path)),
              image: image(),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: image(fit: BoxFit.contain, loading: loading),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.shown, required this.faint, required this.colors, required this.onTap});

  final bool shown, faint;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: Tooltip(
        message: shown ? 'Hide the image' : 'Show the image',
        waitDuration: const Duration(milliseconds: 600),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Center(
              child: shown
                  ? Icon(
                      Icons.expand_more,
                      size: 16,
                      color: colors.onSurfaceVariant.withValues(alpha: faint ? 0.45 : 1),
                    )
                  : Icon(Icons.image_outlined, size: 14, color: colors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
