import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class BytesImage extends StatefulWidget {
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

  /// Only used natively; the browser scales the <img> itself.
  final int? cacheWidth;
  final String? semanticLabel;
  final ImageErrorWidgetBuilder? errorBuilder;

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
    return Image.network(
      _url,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      errorBuilder: widget.errorBuilder,
    );
  }
}
