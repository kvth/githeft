import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import 'bytes_image.dart';
import 'pointer_popup.dart';

final _url = RegExp(r'''https?://[^\s<>()\[\]{}"'`|]+(?:\([^\s<>()]*\)[^\s<>()\[\]{}"'`|]*)*''');
final _image = RegExp(r'!\[[^\]]*\]\(\s*<?(https?://[^)\s>]+)');

/// The web addresses in a note's text, each once, in order; images left
/// out. Punctuation after an address ends it.
List<String> webLinks(String text) {
  final images = {for (final m in _image.allMatches(text)) m[1]!};
  final out = <String>[];
  for (final m in _url.allMatches(text)) {
    final u = m[0]!.replaceFirst(RegExp(r'[.,;:!?*_~>]+$'), '');
    if (u.length > 10 && !images.contains(u) && !out.contains(u)) out.add(u);
  }
  return out;
}

/// Whether [href] is a web address, which has a preview.
bool isWebLink(String href) => href.startsWith('https://') || href.startsWith('http://');

/// Shows the preview of the web page [url] in [popup], next to [at]; a
/// moment later with [delay], as for the mouse passing over links.
void showLinkPopup(PointerPopup popup, BuildContext context, String url, Offset at, {Duration delay = Duration.zero}) {
  const width = 360.0;
  popup.show(
    context,
    key: 'link $url',
    at: at,
    size: const Size(width, 104),
    delay: delay,
    child: SizedBox(
      width: width,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: LinkPreviewCard(url: url, margin: EdgeInsets.zero),
      ),
    ),
  );
}

/// What the core fetched for each address; null when it has no preview.
final _previews = <String, Future<LinkPreview?>>{};

Future<LinkPreview?> _fetch(AppState state, String url) => _previews.putIfAbsent(
  url,
  () => state.api.getLinkPreview(GetLinkPreviewRequest(url: url)).then<LinkPreview?>((p) => p, onError: (_) => null),
);

/// A web page linked from a note, with its title, description and image.
/// [compact] is the small version for the strip below the editor.
class LinkPreviewCard extends StatelessWidget {
  const LinkPreviewCard({super.key, required this.url, this.compact = false, this.margin});

  final String url;
  final bool compact;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uri = Uri.tryParse(url);
    return FutureBuilder<LinkPreview?>(
      future: _fetch(AppScope.read(context), url),
      builder: (context, snap) {
        final p = snap.data;
        final title = p?.title.isNotEmpty == true ? p!.title : (uri?.host ?? url);
        final site = p?.siteName.isNotEmpty == true ? p!.siteName : (uri?.host ?? '');
        final image = p != null && p.image.isNotEmpty
            ? BytesImage(
                p.image,
                mimeType: p.imageMimeType,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _blank(context),
              )
            : snap.connectionState == ConnectionState.done
            ? _blank(context)
            : const Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)));
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: compact ? theme.textTheme.labelLarge : theme.textTheme.titleSmall,
            ),
            if (!compact && p != null && p.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 2),
            Text(
              site,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        );
        final side = compact ? 56.0 : 88.0;
        return Card.outlined(
          margin: margin ?? (compact ? const EdgeInsets.only(right: 8) : const EdgeInsets.symmetric(vertical: 4)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: uri == null ? null : () => launchUrl(uri, mode: LaunchMode.externalApplication),
            child: Row(
              children: [
                SizedBox(width: side, height: side, child: image),
                Expanded(
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: text),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _blank(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Icon(Icons.link, color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

/// Previews of the links in the text of [controller], in a row that
/// scrolls sideways. It follows the text a moment after typing stops, so
/// half-typed addresses are not fetched.
class LinkPreviewStrip extends StatefulWidget {
  const LinkPreviewStrip({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<LinkPreviewStrip> createState() => _LinkPreviewStripState();
}

class _LinkPreviewStripState extends State<LinkPreviewStrip> {
  List<String> _links = const [];
  String _text = '';
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    _text = widget.controller.text;
    _links = webLinks(_text);
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _wait?.cancel();
    super.dispose();
  }

  void _changed() {
    if (widget.controller.text == _text) return;
    _text = widget.controller.text;
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 1500), () {
      final links = webLinks(_text);
      if (mounted && links.join('\n') != _links.join('\n')) setState(() => _links = links);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_links.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 72,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
        children: [for (final l in _links) SizedBox(width: 280, child: LinkPreviewCard(url: l, compact: true))],
      ),
    );
  }
}
