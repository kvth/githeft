import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import 'bytes_image.dart';
import 'link_preview.dart';
import 'notebook_files.dart' show showImage;

/// [[Target]] and [[Target|label]] become links with the href wiki:Target.
class WikiLinkSyntax extends md.InlineSyntax {
  WikiLinkSyntax() : super(r'\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final target = match[1]!.trim();
    final el = md.Element.text('a', (match[2] ?? match[1]!).trim())
      ..attributes['href'] = 'wiki:${Uri.encodeComponent(target)}';
    parser.addNode(el);
    return true;
  }
}

/// The rendered note: images from the notebook, links to other notes and
/// the notes that link here.
class NotePreview extends StatelessWidget {
  const NotePreview({
    super.key,
    required this.notebookId,
    required this.folder,
    required this.text,
    required this.backlinks,
    required this.onOpenLink,
    required this.onOpenNote,
    this.onToggleCheckbox,
    this.commit = '',
  });

  final String notebookId;

  /// Shows images as they were at this commit.
  final String commit;

  /// Folder of the note, for relative image paths.
  final String folder;
  final String text;
  final List<NoteSummary> backlinks;

  /// A link to another note: a wiki link target or a relative href.
  final ValueChanged<String> onOpenLink;
  final ValueChanged<NoteSummary> onOpenNote;

  /// Tapping the n-th checkbox of the note.
  final ValueChanged<int>? onToggleCheckbox;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var checkbox = 0;
    final links = AppScope.of(context).linkPreviews ? webLinks(text).take(8).toList() : const <String>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        MarkdownBody(
          data: text,
          selectable: onToggleCheckbox == null,
          inlineSyntaxes: [WikiLinkSyntax()],
          imageBuilder: (uri, title, alt) =>
              PreviewImage(notebookId: notebookId, folder: folder, uri: uri, title: title, alt: alt, commit: commit),
          checkboxBuilder: onToggleCheckbox == null
              ? null
              : (value) {
                  final index = checkbox++;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: SizedBox.square(
                      dimension: 22,
                      child: Checkbox(value: value, onChanged: (_) => onToggleCheckbox!(index)),
                    ),
                  );
                },
          onTapLink: (text, href, title) {
            if (href == null) return;
            if (href.startsWith('wiki:')) {
              onOpenLink(Uri.decodeComponent(href.substring(5)));
              return;
            }
            final uri = Uri.tryParse(href);
            if (uri != null && uri.hasScheme) {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            } else if (!href.startsWith('#')) {
              onOpenLink(href);
            }
          },
        ),
        if (links.isNotEmpty) ...[const SizedBox(height: 16), for (final l in links) LinkPreviewCard(url: l)],
        if (backlinks.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Divider(),
          Text(
            backlinks.length == 1 ? '1 note links here' : '${backlinks.length} notes link here',
            style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
          ),
          for (final n in backlinks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link),
              title: Text(n.title),
              subtitle: n.excerpt.isEmpty ? null : Text(n.excerpt, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => onOpenNote(n),
            ),
        ],
      ],
    );
  }
}

/// Inverts brightness but keeps the hue: black lines on white become light
/// lines on black, a red mark stays red. Inverting, then turning the hue by
/// 180° (the matrix of CSS hue-rotate) folded into one matrix.
const invertBrightness = ColorFilter.matrix([
  0.574, -1.430, -0.144, 0, 255, //
  -0.426, -0.430, -0.144, 0, 255,
  -0.426, -1.430, 0.856, 0, 255,
  0, 0, 0, 1, 0,
]);

/// Words in an image's title that override the image settings for it, as
/// GitJournal has them: ![alt](x.png "notheme").
const _noTheme = {'notheme', '!nt'}, _doTheme = {'dotheme', '!dt'};
const _noCaption = {'nocaption', '!nc'}, _doCaption = {'docaption', '!dc'};

/// An image in the preview: with a caption from its alt text or title, in
/// the dark theme inverted if so set, and full screen when tapped.
class PreviewImage extends StatelessWidget {
  const PreviewImage({
    super.key,
    required this.notebookId,
    required this.folder,
    required this.uri,
    this.title,
    this.alt,
    this.commit = '',
  });

  final String notebookId;
  final String folder;
  final Uri uri;
  final String? title, alt;
  final String commit;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final words = (title ?? '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    bool has(Set<String> tags) => words.any((w) => tags.contains(w.toLowerCase()));
    final cleanTitle = words
        .where((w) => !{..._noTheme, ..._doTheme, ..._noCaption, ..._doCaption}.contains(w.toLowerCase()))
        .join(' ');
    // "Image" is what attaching a file writes; it says nothing.
    final cleanAlt = (alt ?? '').trim().toLowerCase() == 'image' ? '' : (alt ?? '').trim();

    var captions = state.imageCaptions;
    if (has(_noCaption)) captions = ImageCaptions.none;
    if (has(_doCaption)) captions = ImageCaptions.both;
    final caption = switch (captions) {
      ImageCaptions.none => '',
      ImageCaptions.alt => cleanAlt,
      ImageCaptions.title => cleanTitle,
      ImageCaptions.both => {cleanAlt, cleanTitle}.where((t) => t.isNotEmpty).join(' – '),
    };
    final invert =
        theme.brightness == Brightness.dark &&
        !has(_noTheme) &&
        (state.imageTheming == ImageTheming.invert || has(_doTheme));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => showImage(
            context,
            title: caption.isNotEmpty ? caption : p.posix.basename(Uri.decodeComponent(uri.path)),
            image: NoteImage(
              notebookId: notebookId,
              folder: folder,
              uri: uri,
              alt: alt,
              invert: invert,
              commit: commit,
            ),
          ),
          child: MouseRegion(
            cursor: SystemMouseCursors.zoomIn,
            child: Align(
              alignment: Alignment.centerLeft,
              child: NoteImage(
                notebookId: notebookId,
                folder: folder,
                uri: uri,
                alt: alt,
                invert: invert,
                commit: commit,
              ),
            ),
          ),
        ),
        if (caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}

/// An image in a note: from the web, or a file in the notebook relative to
/// the note's folder, fetched through the core.
class NoteImage extends StatelessWidget {
  const NoteImage({
    super.key,
    required this.notebookId,
    required this.folder,
    required this.uri,
    this.alt,
    this.fit,
    this.invert = false,
    this.commit = '',
  });

  final String notebookId;
  final String folder;
  final Uri uri;
  final String? alt;
  final BoxFit? fit;

  /// The image as it was at this commit; empty for now.
  final String commit;

  /// With [invertBrightness], for the dark theme.
  final bool invert;

  static final _cache = <String, Future<GetFileResponse>>{};

  /// Forget cached images, e.g. after a sync changed them.
  static void clearCache() => _cache.clear();

  /// A file of the notebook, now or at a commit, fetched once until
  /// [clearCache].
  static Future<GetFileResponse> fetch(BuildContext context, String notebookId, String path, {String commit = ''}) =>
      _cache.putIfAbsent(
        '$notebookId@$commit/$path',
        () => AppScope.read(context).api.getFile(GetFileRequest(notebookId: notebookId, path: path, commit: commit)),
      );

  /// Forgets a file that could not be fetched, to try again next time.
  static void forget(String notebookId, String path, {String commit = ''}) =>
      _cache.remove('$notebookId@$commit/$path');

  @override
  Widget build(BuildContext context) {
    Widget broken(Object? e) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.broken_image_outlined),
          const SizedBox(width: 8),
          Flexible(child: Text(alt?.isNotEmpty == true ? alt! : uri.toString())),
        ],
      ),
    );
    Widget filtered(Widget image) => invert ? ColorFiltered(colorFilter: invertBrightness, child: image) : image;
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return filtered(Image.network(uri.toString(), fit: fit, errorBuilder: (_, e, _) => broken(e)));
    }
    final rel = p.posix.normalize(p.posix.join(folder, Uri.decodeComponent(uri.path)));
    if (rel.startsWith('..')) return broken(null);
    return FutureBuilder<GetFileResponse>(
      future: fetch(context, notebookId, rel, commit: commit),
      builder: (context, snap) {
        if (snap.hasError) {
          forget(notebookId, rel, commit: commit);
          return broken(snap.error);
        }
        if (!snap.hasData) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: filtered(
            BytesImage(
              snap.data!.data,
              mimeType: snap.data!.mimeType,
              fit: fit,
              semanticLabel: alt,
              errorBuilder: (_, e, _) => broken(e),
              filterable: invert,
            ),
          ),
        );
      },
    );
  }
}
