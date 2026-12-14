import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../markdown/note_markdown.dart';
import '../markdown/syntax.dart';
import 'note_preview.dart' show PreviewImage;

/// A folder's README or index note, rendered above the folder's contents
/// as git hosts show it. Long notes are folded to their start.
class FolderNoteCard extends StatefulWidget {
  const FolderNoteCard({
    super.key,
    required this.notebookId,
    required this.path,
    required this.text,
    required this.onOpen,
    required this.onOpenLink,
    this.commit = '',
  });

  final String notebookId;

  /// The note's path and its whole text, front matter included.
  final String path, text;

  /// Shows images as they were at this commit.
  final String commit;

  final VoidCallback onOpen;

  /// A link to another note: a wiki link target or a relative href.
  final ValueChanged<String> onOpenLink;

  @override
  State<FolderNoteCard> createState() => _FolderNoteCardState();
}

class _FolderNoteCardState extends State<FolderNoteCard> {
  static const _foldedHeight = 280.0;
  bool _unfolded = false;
  bool _long = false;
  final _key = GlobalKey();

  /// Whether the note is taller than the folded card, so it needs the
  /// button to unfold; again after each frame, as images come in late.
  void _measure() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !box.hasSize) return;
    final long = box.size.height > _foldedHeight;
    if (long != _long) setState(() => _long = long);
  }

  void _tapLink(String href) {
    if (href.startsWith('wiki:')) {
      widget.onOpenLink(Uri.decodeComponent(href.substring(5)));
      return;
    }
    final uri = Uri.tryParse(href);
    if (uri != null && uri.hasScheme) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      widget.onOpenLink(href);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dir = p.posix.dirname(widget.path);
    final (_, body) = splitFrontMatter(widget.text);
    final markdown = NoteMarkdown(
      key: _key,
      data: body,
      imageBuilder: (uri, title, alt) => PreviewImage(
        notebookId: widget.notebookId,
        folder: dir == '.' ? '' : dir,
        uri: uri,
        title: title,
        alt: alt,
        commit: widget.commit,
      ),
      onTapLink: _tapLink,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final folded = _long && !_unfolded;
    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            dense: true,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(p.posix.basename(widget.path), style: theme.textTheme.titleSmall),
            trailing: const Icon(Icons.open_in_full, size: 20),
            onTap: widget.onOpen,
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: folded
                ? ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black, Colors.black, Colors.transparent],
                      stops: [0, .75, 1],
                    ).createShader(r),
                    child: SizedBox(
                      height: _foldedHeight,
                      child: ClipRect(
                        child: OverflowBox(alignment: Alignment.topCenter, maxHeight: double.infinity, child: markdown),
                      ),
                    ),
                  )
                : markdown,
          ),
          if (_long)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: TextButton.icon(
                  onPressed: () => setState(() => _unfolded = !_unfolded),
                  icon: Icon(_unfolded ? Icons.expand_less : Icons.expand_more),
                  label: Text(_unfolded ? 'Show less' : 'Show all'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
