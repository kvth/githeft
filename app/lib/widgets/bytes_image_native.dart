import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'svg_image.dart';

class BytesImage extends StatelessWidget {
  const BytesImage(
    this.data, {
    super.key,
    this.mimeType = '',
    this.fit,
    this.cacheWidth,
    this.semanticLabel,
    this.errorBuilder,
    this.filterable = false,
  });

  final List<int> data;
  final String mimeType;
  final BoxFit? fit;
  final int? cacheWidth;
  final String? semanticLabel;
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Drawn by Flutter on the web too instead of as an <img>, so that a
  /// ColorFiltered around it applies. That needs WebGL.
  final bool filterable;

  @override
  Widget build(BuildContext context) {
    if (isSvg(data, mimeType)) {
      return svgImage(data, fit: fit, semanticLabel: semanticLabel, errorBuilder: errorBuilder);
    }
    final bytes = data is Uint8List ? data as Uint8List : Uint8List.fromList(data);
    return Image.memory(
      bytes,
      fit: fit,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      errorBuilder: errorBuilder,
    );
  }
}
