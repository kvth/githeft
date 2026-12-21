import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// On Linux a triple click into a text field selects one line as it shows
/// on screen, so only part of a line that wraps. Around a text field this
/// makes it select the whole line of text, as on the other systems; a
/// triple click and drag selects whole lines of text too.
class ParagraphClicks extends StatefulWidget {
  const ParagraphClicks({super.key, required this.controller, required this.child});

  final TextEditingController controller;
  final Widget child;

  @override
  State<ParagraphClicks> createState() => _ParagraphClicksState();
}

class _ParagraphClicksState extends State<ParagraphClicks> {
  int _clicks = 0;
  Duration? _lastUp;
  Offset _lastDown = Offset.zero;

  void _down(PointerDownEvent e) {
    if (e.kind != PointerDeviceKind.mouse || e.buttons != kPrimaryMouseButton) {
      _clicks = 0;
      return;
    }
    // Counted like the text field counts them.
    final again =
        _lastUp != null &&
        e.timeStamp - _lastUp! <= kDoubleTapTimeout &&
        (e.position - _lastDown).distance <= kDoubleTapSlop;
    _clicks = again ? _clicks + 1 : 1;
    _lastDown = e.position;
  }

  void _up(PointerUpEvent e) {
    if (_clicks == 0) return;
    _lastUp = e.timeStamp;
    // The fourth click starts over, as in GTK.
    if (_clicks % 3 == 0) scheduleMicrotask(_wholeLines);
  }

  void _wholeLines() {
    final c = widget.controller;
    final sel = c.selection;
    if (!mounted || !sel.isValid || sel.isCollapsed) return;
    final text = c.text;
    final paragraphs = ParagraphBoundary(text);
    final start = paragraphs.getLeadingTextBoundaryAt(sel.start) ?? 0;
    final end = paragraphs.getTrailingTextBoundaryAt(sel.end - 1) ?? text.length;
    if (start == sel.start && end == sel.end) return;
    c.selection = sel.isNormalized
        ? TextSelection(baseOffset: start, extentOffset: end)
        : TextSelection(baseOffset: end, extentOffset: start);
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.linux) return widget.child;
    return Listener(onPointerDown: _down, onPointerUp: _up, child: widget.child);
  }
}
