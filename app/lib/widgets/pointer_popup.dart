import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

/// A small window next to the pointer, above everything else, showing what
/// is behind the link under it: an image, a web page. The pointer passes
/// through it.
class PointerPopup {
  OverlayEntry? _entry;
  Timer? _wait;
  Object? _key;

  /// What it shows or is about to show, as given to [show].
  Object? get key => _key;

  /// Shows [child] next to [at], below it when there is room for [size],
  /// otherwise above; after [delay], so that passing over links shows
  /// nothing. Showing the same [key] again leaves it where it is.
  void show(
    BuildContext context, {
    required Object key,
    required Offset at,
    required Size size,
    required Widget child,
    Duration delay = Duration.zero,
  }) {
    if (key == _key) return;
    hide();
    _key = key;
    void insert() {
      if (!context.mounted) return;
      const gap = 16.0;
      final screen = MediaQuery.sizeOf(context);
      final bottom = screen.height - MediaQuery.viewInsetsOf(context).bottom;
      final left = min(at.dx + gap, max(8.0, screen.width - size.width - 8));
      final top = at.dy + gap + size.height < bottom - 8 ? at.dy + gap : max(8.0, at.dy - gap - size.height);
      final entry = OverlayEntry(
        builder: (context) => Positioned(
          left: left,
          top: top,
          child: IgnorePointer(
            child: ConstrainedBox(constraints: BoxConstraints.loose(size), child: child),
          ),
        ),
      );
      Overlay.of(context).insert(entry);
      _entry = entry;
    }

    if (delay == Duration.zero) {
      insert();
    } else {
      _wait = Timer(delay, insert);
    }
  }

  void hide() {
    _wait?.cancel();
    _wait = null;
    _entry?.remove();
    _entry = null;
    _key = null;
  }
}
