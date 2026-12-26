import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import 'history_screen.dart';

/// Which commit last changed each line of a file, as git blame shows it:
/// the lines in runs under the commit that wrote them, the newer ones in a
/// stronger colour. Tapping a commit shows what it changed in the file.
class BlameScreen extends StatefulWidget {
  const BlameScreen({super.key, required this.path, this.line});

  final String path;

  /// The line (from 0) to show first, like the cursor's.
  final int? line;

  @override
  State<BlameScreen> createState() => _BlameScreenState();
}

class _BlameScreenState extends State<BlameScreen> {
  BlameResponse? _blame;
  List<String> _lines = const [];
  String? _error;
  final _target = GlobalKey();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.blame(
        BlameRequest(notebookId: state.current!.id, path: widget.path),
        options: state.long,
      );
      if (!mounted) return;
      setState(() {
        _blame = res;
        _lines = res.text.isEmpty ? const [] : res.text.replaceFirst(RegExp(r'\n$'), '').split('\n');
        _error = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_target.currentContext case final c?) Scrollable.ensureVisible(c, alignment: 0.3);
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blame = _blame;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Line history'),
            Text(
              widget.path,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: switch ((blame, _error)) {
        (_, final error?) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error, textAlign: TextAlign.center),
          ),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (_?, _) when _lines.isEmpty => const Center(child: Text('The file is empty.')),
        (final blame?, _) => LayoutBuilder(
          builder: (context, constraints) => _runs(blame, wide: constraints.maxWidth >= 720),
        ),
      },
    );
  }

  Widget _runs(BlameResponse blame, {required bool wide}) {
    final theme = Theme.of(context);
    final digits = '${_lines.length}'.length;
    final mono = theme.textTheme.bodyMedium?.copyWith(height: 1.35);
    final numbers = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final n = blame.commits.length;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: blame.runs.length + (blame.cutOff ? 1 : 0),
      itemBuilder: (context, i) {
        if (blame.cutOff && i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Only the recent history is on this device: lines of the oldest commits shown may be older.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          );
        }
        final run = blame.runs[i - (blame.cutOff ? 1 : 0)];
        final commit = run.commit >= 0 ? blame.commits[run.commit] : null;
        // Newer commits stand out more.
        final age = commit == null ? 0.0 : run.commit / (n > 1 ? n - 1 : 1);
        final bar = commit == null
            ? theme.colorScheme.tertiary
            : Color.lerp(theme.colorScheme.primary, theme.colorScheme.outlineVariant, age)!;
        final holdsTarget = widget.line != null && widget.line! >= run.line && widget.line! < run.line + run.count;
        final lines = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var l = run.line; l < run.line + run.count && l < _lines.length; l++)
              Container(
                color: l == widget.line ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.5) : null,
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 10.0 * digits + 12,
                      child: Text('${l + 1}', textAlign: TextAlign.end, style: numbers),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: SelectableText(_lines[l], style: mono)),
                  ],
                ),
              ),
          ],
        );
        final info = _CommitInfo(
          commit: commit,
          path: run.path,
          onTap: commit == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FileChangeScreen(
                      commit: commit,
                      path: run.path.isEmpty ? widget.path : run.path,
                      currentPath: widget.path,
                    ),
                  ),
                ),
        );
        return Container(
          key: holdsTarget ? _target : null,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: bar, width: 4),
              top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 280, child: info),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: lines),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: lines),
                  ],
                ),
        );
      },
    );
  }
}

class _CommitInfo extends StatelessWidget {
  const _CommitInfo({required this.commit, required this.path, required this.onTap});

  final Commit? commit;

  /// The file's name in the commit, when it had another.
  final String path;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = commit;
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        child: c == null
            ? Text('Not committed yet', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.tertiary))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.subject.isEmpty ? '(no message)' : c.subject,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    [
                      c.author.name,
                      formatDateTime(fromUnix(c.time)),
                      shortHash(c.hash),
                      if (c.local) 'not synced yet',
                    ].where((s) => s.isNotEmpty).join(' · '),
                    style: small,
                  ),
                  if (path.isNotEmpty) Text('then $path', style: small),
                ],
              ),
      ),
    );
  }
}
