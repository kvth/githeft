import 'dart:typed_data';

import 'package:flutter/widgets.dart';

class BytesImage extends StatelessWidget {
  const BytesImage(
    this.data, {
    super.key,
    this.mimeType = '',
    this.fit,
    this.cacheWidth,
    this.semanticLabel,
    this.errorBuilder,
  });

  final List<int> data;
  final String mimeType;
  final BoxFit? fit;
  final int? cacheWidth;
  final String? semanticLabel;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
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
