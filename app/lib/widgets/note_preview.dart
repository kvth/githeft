import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/note_markdown.dart';
import '../markdown/syntax.dart';
import '../state.dart';
import 'bytes_image.dart';
import 'link_preview.dart';
import 'note_views.dart' show formatDateTime;
import 'notebook_files.dart' show showImage;

/// The rendered note: its front matter as a small table, images from the
/// notebook, links to other notes and the notes that link here.
class NotePreview extends StatelessWidget {
  const NotePreview({
    super.key,
    required this.notebookId,
    required this.folder,
    required this.text,
    required this.backlinks,
    required this.onOpenLink,
    required this.onOpenNote,
    this.frontMatter,
    this.onToggleCheckbox,
    this.markdownKey,
    this.commit = '',
  });

  final String notebookId;

  /// Shows images as they were at this commit.
  final String commit;

  /// Folder of the note, for relative image paths.
  final String folder;

  /// The note's text; front matter at its start is shown as a table.
  final String text;

  /// The front matter, when [text] is without it.
  final String? frontMatter;
  final List<NoteSummary> backlinks;

  /// A link to another note: a wiki link target or a relative href.
  final ValueChanged<String> onOpenLink;
  final ValueChanged<NoteSummary> onOpenNote;

  /// Tapping the n-th checkbox of the note.
  final ValueChanged<int>? onToggleCheckbox;

  /// For scrolling to the note's headings from outside.
  final GlobalKey<NoteMarkdownState>? markdownKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (ownFront, body) = splitFrontMatter(text);
    final front = ownFront ?? frontMatter;
    final links = AppScope.of(context).linkPreviews ? webLinks(body).take(8).toList() : const <String>[];
    Widget markdown = NoteMarkdown(
      key: markdownKey,
      data: body,
      imageBuilder: (uri, title, alt) =>
          PreviewImage(notebookId: notebookId, folder: folder, uri: uri, title: title, alt: alt, commit: commit),
      onToggleCheckbox: onToggleCheckbox,
      onTapLink: (href) {
        if (href.startsWith('wiki:')) {
          onOpenLink(Uri.decodeComponent(href.substring(5)));
          return;
        }
        final uri = Uri.tryParse(href);
        if (uri != null && uri.hasScheme) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          onOpenLink(href);
        }
      },
    );
    // Without checkboxes to tick, the text can be selected.
    if (onToggleCheckbox == null) markdown = SelectionArea(child: markdown);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        if (front != null) FrontMatterTable(yaml: front),
        markdown,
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

/// The front matter of a note as a small table of its keys and values,
/// lists as chips.
class FrontMatterTable extends StatelessWidget {
  const FrontMatterTable({super.key, required this.yaml});

  final String yaml;

  /// Dates the way the app shows them; other values as they are.
  static String _value(String v) {
    final date = RegExp(r'^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2})').hasMatch(v) ? DateTime.tryParse(v) : null;
    return date == null ? v : formatDateTime(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final entries = parseFrontMatter(yaml);
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final keyStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final valueStyle = theme.textTheme.bodySmall;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Table(
        columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final e in entries)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 3, 16, 3),
                  child: Text(e.key, style: keyStyle),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: e.items.isEmpty
                      ? Text(_value(e.value), style: valueStyle)
                      : Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final i in e.items)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  i,
                                  style: valueStyle?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
        ],
      ),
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
