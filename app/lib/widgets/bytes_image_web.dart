import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'svg_image.dart';

class BytesImage extends StatefulWidget {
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

  /// Only used natively; the browser scales the <img> itself.
  final int? cacheWidth;
  final String? semanticLabel;
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Drawn by Flutter on the web too instead of as an <img>, so that a
  /// ColorFiltered around it applies. That needs WebGL.
  final bool filterable;

  @override
  State<BytesImage> createState() => _BytesImageState();
}

class _BytesImageState extends State<BytesImage> {
  late String _url;

  void _createUrl() {
    final bytes = widget.data is Uint8List ? widget.data as Uint8List : Uint8List.fromList(widget.data);
    _url = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: widget.mimeType)));
  }

  @override
  void initState() {
    super.initState();
    _createUrl();
  }

  @override
  void didUpdateWidget(BytesImage old) {
    super.didUpdateWidget(old);
    if (!identical(old.data, widget.data) || old.mimeType != widget.mimeType) {
      web.URL.revokeObjectURL(_url);
      _createUrl();
    }
  }

  @override
  void dispose() {
    web.URL.revokeObjectURL(_url);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The browser draws SVGs as <img>, but Flutter cannot decode them for
    // a filter.
    if (widget.filterable && isSvg(widget.data, widget.mimeType)) {
      return svgImage(
        widget.data,
        fit: widget.fit,
        semanticLabel: widget.semanticLabel,
        errorBuilder: widget.errorBuilder,
      );
    }
    return Image.network(
      _url,
      webHtmlElementStrategy: widget.filterable ? WebHtmlElementStrategy.never : WebHtmlElementStrategy.prefer,
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      errorBuilder: widget.errorBuilder,
    );
  }
}
