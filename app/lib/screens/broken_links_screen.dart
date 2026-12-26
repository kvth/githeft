import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import 'editor_screen.dart';

/// The links in the notebook's notes that find nothing: to notes and
/// files that are not there, or to headings a note does not have. A tap
/// opens the note with the link selected.
class BrokenLinksScreen extends StatefulWidget {
  const BrokenLinksScreen({super.key});

  @override
  State<BrokenLinksScreen> createState() => _BrokenLinksScreenState();
}

class _BrokenLinksScreenState extends State<BrokenLinksScreen> {
  List<BrokenLink>? _links;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.getBrokenLinks(
        GetBrokenLinksRequest(notebookId: state.current!.id),
        options: state.long,
      );
      if (mounted) {
        setState(() {
          _links = res.links;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _open(BrokenLink l) async {
    final state = AppScope.read(context);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditorScreen(notebook: state.current!, path: l.path, select: (line: l.line, start: l.start, end: l.end)),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final links = _links;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Broken links'),
        actions: [IconButton(tooltip: 'Check again', icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: switch ((links, _error)) {
        (_, final error?) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error, textAlign: TextAlign.center),
          ),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final links?, _) when links.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Every link finds its note, file or heading.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
        (final links?, _) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                '${links.length} ${links.length == 1 ? 'link' : 'links'} in '
                '${links.map((l) => l.path).toSet().length} ${links.map((l) => l.path).toSet().length == 1 ? 'note' : 'notes'}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            for (final (i, l) in links.indexed) ...[
              if (i == 0 || links[i - 1].path != l.path)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(l.path, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
                ),
              ListTile(
                leading: Icon(Icons.link_off, color: theme.colorScheme.error),
                title: Text.rich(_lineWithLink(l, theme), maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('Line ${l.line + 1}: ${l.reason}'),
                onTap: () => _open(l),
              ),
            ],
          ],
        ),
      },
    );
  }

  /// The line with the link's destination marked, cut around it when long.
  TextSpan _lineWithLink(BrokenLink l, ThemeData theme) {
    final line = l.lineText;
    final start = l.start.clamp(0, line.length), end = l.end.clamp(start, line.length);
    var before = line.substring(0, start);
    if (before.length > 40) before = '…${before.substring(before.length - 40)}';
    return TextSpan(
      children: [
        TextSpan(text: before.trimLeft()),
        TextSpan(
          text: line.substring(start, end),
          style: TextStyle(
            color: theme.colorScheme.error,
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
            decorationColor: theme.colorScheme.error,
          ),
        ),
        TextSpan(text: line.substring(end)),
      ],
    );
  }
}
