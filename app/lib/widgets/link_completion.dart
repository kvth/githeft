import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart' show LinkTarget;
import '../markdown/code_highlight.dart' show monoFont, monoFallback;
import '../platform/platform.dart' show Device;

/// Where the cursor is in a Markdown link's destination, `[text](here`
/// or `![alt](here`: what was typed of it so far, from [start] to the
/// cursor.
typedef LinkSpot = ({int start, String typed, bool image});

final _hasScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');

/// The destination being typed at [offset], if the cursor is in one: after
/// "](" on the same line, without a space or ) between them. Web links are
/// left alone.
LinkSpot? linkSpotAt(String text, int offset) {
  if (offset < 2 || offset > text.length) return null;
  final lineStart = text.lastIndexOf('\n', offset - 1) + 1;
  final before = text.substring(lineStart, offset);
  final open = before.lastIndexOf('](');
  if (open < 0) return null;
  final typed = before.substring(open + 2);
  if (typed.contains(RegExp(r'[\s)<>]')) || _hasScheme.hasMatch(typed) || typed.startsWith('//')) return null;
  final bracket = before.lastIndexOf('[', open);
  final image = bracket > 0 && before[bracket - 1] == '!';
  return (start: lineStart + open + 2, typed: typed, image: image);
}

/// One thing to complete the destination with.
class LinkSuggestion {
  const LinkSuggestion({required this.label, required this.detail, required this.insert, required this.icon});

  final String label, detail;

  /// What replaces what was typed.
  final String insert;
  final IconData icon;
}

const _imageExts = {'.png', '.jpg', '.jpeg', '.gif', '.webp', '.svg', '.bmp', '.avif', '.heic'};

/// The notes and files matching what was typed, as links from a note in
/// [folder]: relative to it and URL escaped, the best first.
List<LinkSuggestion> pathSuggestions(
  List<LinkTarget> targets,
  String folder,
  String typed, {
  required bool image,
  String? self,
}) {
  String decode(String s) {
    try {
      return Uri.decodeComponent(s);
    } catch (_) {
      return s;
    }
  }

  final want = decode(typed).toLowerCase();
  final scored = <(int, LinkSuggestion)>[];
  for (final t in targets) {
    if (t.path == self) continue;
    final rel = p.posix.relative(t.path, from: folder.isEmpty ? '.' : folder);
    final fromRoot = t.path.toLowerCase(), lower = rel.toLowerCase();
    final title = t.title.toLowerCase();
    final name = p.posix.basename(lower);
    int? score;
    if (want.isEmpty) {
      score = 3;
    } else if (lower.startsWith(want) || (want.startsWith('/') && '/$fromRoot'.startsWith(want))) {
      score = 0;
    } else if (name.startsWith(want) || title.startsWith(want)) {
      score = 1;
    } else if (lower.contains(want) || title.contains(want)) {
      score = 2;
    }
    if (score == null) continue;
    final isImage = _imageExts.contains(p.posix.extension(lower));
    // Images first after ![, notes first after [.
    if (image != isImage) score += 4;
    final path = want.startsWith('/') ? '/${t.path}' : rel;
    scored.add((
      score,
      LinkSuggestion(
        label: path,
        detail: t.note && t.title.isNotEmpty && t.title != p.posix.basenameWithoutExtension(t.path) ? t.title : '',
        insert: Uri(path: path).toString(),
        icon: t.note
            ? Icons.description_outlined
            : isImage
            ? Icons.image_outlined
            : Icons.insert_drive_file_outlined,
      ),
    ));
  }
  scored.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2.label.length - b.$2.label.length);
  return [for (final s in scored.take(50)) s.$2];
}

/// The headings of a note matching what was typed after its #.
List<LinkSuggestion> headingSuggestions(
  List<({int level, String text, String id, int offset})> outline,
  String path,
  String typed,
) {
  final want = typed.toLowerCase();
  return [
    for (final h in outline)
      if (want.isEmpty || h.id.toLowerCase().contains(want) || h.text.toLowerCase().contains(want))
        LinkSuggestion(
          label: '${'#' * h.level} ${h.text.isEmpty ? h.id : h.text}',
          detail: '',
          insert: '$path#${h.id}',
          icon: Icons.tag,
        ),
  ];
}

/// The suggestions below (or above) the cursor; the selected one is
/// taken with Enter or Tab, or a tap.
class LinkCompletionList extends StatelessWidget {
  const LinkCompletionList({super.key, required this.items, required this.selected, required this.onPick});

  final List<LinkSuggestion> items;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mono = TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback, fontSize: 13);
    return TextFieldTapRegion(
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        color: theme.colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240, maxWidth: 420, minWidth: 220),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (context, i) {
              final s = items[i];
              return InkWell(
                onTap: () => onPick(i),
                child: Container(
                  color: i == selected ? theme.colorScheme.secondaryContainer : null,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: Device.isAndroid ? 10 : 6),
                  child: Row(
                    children: [
                      Icon(s.icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(s.label, style: mono, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      if (s.detail.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            s.detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
