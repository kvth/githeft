import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/note_markdown.dart';
import '../markdown/syntax.dart';
import '../platform/platform.dart' show isAudioName;
import '../state.dart';
import 'audio_player.dart';
import 'bytes_image.dart';
import 'link_preview.dart';
import 'note_views.dart' show formatDateTime;
import 'notebook_files.dart' show showImage;
import 'pointer_popup.dart';

/// The rendered note: its front matter as a small table, images from the
/// notebook, links to other notes and the notes that link here. The mouse
/// over a link to a web page shows a preview of the page.
class NotePreview extends StatefulWidget {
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
    this.scrollController,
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

  final ScrollController? scrollController;

  @override
  State<NotePreview> createState() => _NotePreviewState();
}

class _NotePreviewState extends State<NotePreview> {
  final _popup = PointerPopup();

  @override
  void dispose() {
    _popup.hide();
    super.dispose();
  }

  void _hover(PointerHoverEvent e) {
    final link = NoteMarkdown.linkAt(context, e.position);
    if (link != null && isWebLink(link) && AppScope.read(context).linkPreviews) {
      showLinkPopup(_popup, context, link, e.position, delay: const Duration(milliseconds: 400));
    } else {
      _popup.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotePreview(
      :notebookId,
      :folder,
      :text,
      :frontMatter,
      :backlinks,
      :onOpenLink,
      :onOpenNote,
      :onToggleCheckbox,
      :markdownKey,
      :scrollController,
      :commit,
    ) = widget;
    final theme = Theme.of(context);
    final (ownFront, body) = splitFrontMatter(text);
    final front = ownFront ?? frontMatter;
    final links = AppScope.of(context).linkPreviews ? webLinks(body).take(8).toList() : const <String>[];
    Widget markdown = NoteMarkdown(
      key: markdownKey,
      data: body,
      imageBuilder: (uri, title, alt) => !uri.hasScheme && isAudioName(uri.path)
          // ![Voice note](voice.m4a) plays.
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: AudioPlayerView(
                notebookId: notebookId,
                path: p.posix.normalize(p.posix.join(folder, Uri.decodeComponent(uri.path))),
                label: alt,
                commit: commit,
              ),
            )
          : PreviewImage(notebookId: notebookId, folder: folder, uri: uri, title: title, alt: alt, commit: commit),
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
    final list = ListView(
      controller: scrollController,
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
    return MouseRegion(
      onHover: _hover,
      onExit: (_) => _popup.hide(),
      child: Listener(
        onPointerDown: (_) => _popup.hide(),
        onPointerSignal: (e) => e is PointerScrollEvent ? _popup.hide() : null,
        child: list,
      ),
    );
  }
}

/// The front matter of a note as a small table of its keys and values,
/// lists as chips. It folds into one line; at first it is folded when it
/// has nothing but the dates the app writes.
class FrontMatterTable extends StatefulWidget {
  const FrontMatterTable({super.key, required this.yaml, this.onEdit, this.valueBuilder});

  final String yaml;

  /// Offered as a button to change the front matter.
  final VoidCallback? onEdit;

  /// Shows an entry's value instead of the table, e.g. as a switch to
  /// change it; null for the plain value.
  final Widget? Function(FrontMatterEntry entry)? valueBuilder;

  /// Dates the way the app shows them; other values as they are.
  static String _value(String v) {
    final date = RegExp(r'^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2})').hasMatch(v) ? DateTime.tryParse(v) : null;
    return date == null ? v : formatDateTime(date.toLocal());
  }

  @override
  State<FrontMatterTable> createState() => _FrontMatterTableState();
}

class _FrontMatterTableState extends State<FrontMatterTable> {
  static const _dates = {'created', 'modified'};

  /// Set once folded or unfolded by hand.
  bool? _open;

  @override
  Widget build(BuildContext context) {
    final entries = parseFrontMatter(widget.yaml);
    if (entries.isEmpty) return const SizedBox.shrink();
    final open = _open ?? entries.any((e) => !_dates.contains(e.key.toLowerCase()));
    final theme = Theme.of(context);
    final keyStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final valueStyle = theme.textTheme.bodySmall;
    String value(FrontMatterEntry e) => e.items.isEmpty ? FrontMatterTable._value(e.value) : e.items.join(', ');
    final header = InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => _open = !open),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
        child: Row(
          children: [
            Icon(open ? Icons.expand_more : Icons.chevron_right, size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: open
                  ? Text('Front matter', style: keyStyle)
                  : Text.rich(
                      TextSpan(
                        children: [
                          for (final (i, e) in entries.indexed) ...[
                            if (i > 0) TextSpan(text: '  ·  ', style: keyStyle),
                            TextSpan(text: '${e.key} ', style: keyStyle),
                            TextSpan(text: value(e), style: valueStyle),
                          ],
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            if (widget.onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 16),
                tooltip: 'Edit front matter',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                padding: EdgeInsets.zero,
                onPressed: widget.onEdit,
              ),
          ],
        ),
      ),
    );
    final table = Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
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
                  child:
                      widget.valueBuilder?.call(e) ??
                      (e.items.isEmpty
                          ? Text(FrontMatterTable._value(e.value), style: valueStyle)
                          : Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [for (final i in e.items) FrontMatterChip(label: i)],
                            )),
                ),
              ],
            ),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [header, if (open) table],
      ),
    );
  }
}

/// A list item of the front matter, like a tag; with [onDeleted] it has a
/// button to remove it.
class FrontMatterChip extends StatelessWidget {
  const FrontMatterChip({super.key, required this.label, this.icon, this.onTap, this.onDeleted, this.tooltip});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap, onDeleted;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    Widget chip = Material(
      color: theme.colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(icon == null ? 8 : 4, 1, onDeleted == null ? 8 : 2, 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Icon(icon, size: 14, color: color),
              if (label.isNotEmpty) Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
              if (onDeleted != null)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onDeleted,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Icon(Icons.close, size: 14, color: color, semanticLabel: 'Remove $label'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (tooltip != null) chip = Tooltip(message: tooltip, child: chip);
    return chip;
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
  static List<String> _words(String? title) => (title ?? '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  /// Whether an image with this title shows inverted: in the dark theme,
  /// if so set or its title asks for it.
  static bool inverted(BuildContext context, String? title) {
    final words = _words(title);
    bool has(Set<String> tags) => words.any((w) => tags.contains(w.toLowerCase()));
    return Theme.of(context).brightness == Brightness.dark &&
        !has(_noTheme) &&
        (AppScope.of(context).imageTheming == ImageTheming.invert || has(_doTheme));
  }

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
    final words = _words(title);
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
    final invert = inverted(context, title);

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
    this.loading,
  });

  final String notebookId;
  final String folder;
  final Uri uri;
  final String? alt;
  final BoxFit? fit;

  /// Shown while the image is fetched, instead of a spinner.
  final Widget? loading;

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
      return filtered(
        Image.network(
          uri.toString(),
          fit: fit,
          errorBuilder: (_, e, _) => broken(e),
          frameBuilder: loading == null ? null : (_, image, frame, sync) => frame == null && !sync ? loading! : image,
        ),
      );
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
        if (!snap.hasData)
          return loading ?? const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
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
