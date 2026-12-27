import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/markdown_controller.dart' show MarkdownController;
import 'editor_screen.dart';

/// The Markdown mistakes in the notebook's notes, as markdownlint finds
/// them, by note; chips pick the rules to list. A tap opens the note with
/// the problem selected.
class MarkdownProblemsScreen extends StatefulWidget {
  const MarkdownProblemsScreen({super.key});

  @override
  State<MarkdownProblemsScreen> createState() => _MarkdownProblemsScreenState();
}

class _MarkdownProblemsScreenState extends State<MarkdownProblemsScreen> {
  List<MarkdownProblem>? _problems;
  String? _error;

  /// The rules listed; empty for all.
  final _rules = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.getMarkdownProblems(
        GetMarkdownProblemsRequest(notebookId: state.current!.id),
        options: state.long,
      );
      if (mounted) {
        setState(() {
          _problems = res.problems;
          _rules.retainAll(res.problems.map((p) => p.rule));
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _open(MarkdownProblem m) async {
    final state = AppScope.read(context);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditorScreen(notebook: state.current!, path: m.path, select: (line: m.line, start: m.start, end: m.end)),
      ),
    );
    if (mounted) await _load();
  }

  static String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = _problems;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Markdown problems'),
        actions: [IconButton(tooltip: 'Check again', icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: switch ((all, _error)) {
        (_, final error?) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error, textAlign: TextAlign.center),
          ),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final all?, _) when all.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'No Markdown problems in the notes.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
        (final all?, _) => _list(theme, all),
      },
    );
  }

  Widget _list(ThemeData theme, List<MarkdownProblem> all) {
    // The rules found, the most often found first.
    final byRule = <String, ({String alias, int count})>{};
    for (final p in all) {
      byRule[p.rule] = (alias: p.alias, count: (byRule[p.rule]?.count ?? 0) + 1);
    }
    final rules = byRule.keys.toList()..sort((a, b) => byRule[b]!.count - byRule[a]!.count);
    final shown = [
      for (final p in all)
        if (_rules.isEmpty || _rules.contains(p.rule)) p,
    ];
    final notes = shown.map((p) => p.path).toSet().length;
    final color = MarkdownController.lintColor(theme.colorScheme);
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final r in rules)
                FilterChip(
                  label: Text('${byRule[r]!.alias} ${byRule[r]!.count}'),
                  tooltip: r,
                  selected: _rules.contains(r),
                  visualDensity: VisualDensity.compact,
                  onSelected: (on) => setState(() => on ? _rules.add(r) : _rules.remove(r)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            '${_count(shown.length, 'problem', 'problems')} in ${_count(notes, 'note', 'notes')}. '
            'A .markdownlint.yaml in the notebook chooses the rules.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        for (final (i, m) in shown.indexed) ...[
          if (i == 0 || shown[i - 1].path != m.path)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(m.path, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
            ),
          ListTile(
            leading: Icon(Icons.rule, color: color),
            title: Text.rich(_lineWithProblem(m, color), maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('Line ${m.line + 1}: ${m.message} (${m.rule})'),
            onTap: () => _open(m),
          ),
        ],
      ],
    );
  }

  /// The line with the problem marked, cut around it when long.
  TextSpan _lineWithProblem(MarkdownProblem m, Color color) {
    final line = m.lineText;
    final start = m.start.clamp(0, line.length), end = m.end.clamp(start, line.length);
    var before = line.substring(0, start);
    if (before.length > 40) before = '…${before.substring(before.length - 40)}';
    return TextSpan(
      children: [
        TextSpan(text: before.trimLeft()),
        TextSpan(
          text: line.substring(start, end),
          style: TextStyle(
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
            decorationColor: color,
          ),
        ),
        TextSpan(text: line.substring(end)),
      ],
    );
  }
}
