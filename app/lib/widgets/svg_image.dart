import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Whether a file is an SVG drawing: by its type, or by its start for files
/// served without one.
bool isSvg(List<int> data, String mimeType) {
  if (mimeType.contains('svg')) return true;
  if (mimeType.isNotEmpty && !mimeType.contains('xml') && !mimeType.startsWith('text/')) return false;
  final start = utf8.decode(data.take(1024).toList(), allowMalformed: true).trimLeft();
  return start.startsWith('<') && start.contains('<svg');
}

/// An SVG drawing from bytes, which Flutter's Image cannot decode.
Widget svgImage(List<int> data, {BoxFit? fit, String? semanticLabel, ImageErrorWidgetBuilder? errorBuilder}) {
  return SvgPicture.memory(
    data is Uint8List ? data : Uint8List.fromList(data),
    fit: fit ?? BoxFit.contain,
    semanticsLabel: semanticLabel,
    errorBuilder: errorBuilder == null ? null : (context, error, stack) => errorBuilder(context, error, stack),
  );
}
