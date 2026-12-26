import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/notebook_files.dart';
import 'editor_screen.dart';
import 'history_screen.dart';

/// What a sync of the open notebook would do: the changed files and the
/// commits it sends, and the commits of the remote it brings in, fetched
/// when the screen opens.
class SyncPreviewScreen extends StatefulWidget {
  const SyncPreviewScreen({super.key});

  @override
  State<SyncPreviewScreen> createState() => _SyncPreviewScreenState();
}

class _SyncPreviewScreenState extends State<SyncPreviewScreen> {
  SyncPreview? _preview;
  Object? _error;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// What is known here at once, then what the remote has now.
  Future<void> _load() async {
    final state = AppScope.read(context);
    await _get(fetch: false);
    if (!mounted || state.current?.hasRemote() != true) return;
    setState(() => _fetching = true);
    await _get(fetch: true);
    if (mounted) setState(() => _fetching = false);
    await state.refreshStatus();
  }

  Future<void> _get({required bool fetch}) async {
    final state = AppScope.read(context);
    try {
      final preview = await state.api.getSyncPreview(
        GetSyncPreviewRequest(notebookId: state.current!.id, fetch: fetch),
        options: state.long,
      );
      if (mounted) {
        setState(() {
          _preview = preview;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _sync() async {
    final state = AppScope.read(context);
    final res = await state.sync();
    if (!mounted) return;
    if (res?.state == SyncState.SYNC_STATE_ERROR) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res!.error)));
    }
    await _get(fetch: false);
  }

  Future<void> _openFile(FileChange f) async {
    final state = AppScope.read(context);
    final nb = state.current!;
    if (isRenderedNote(context, f.path)) {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => EditorScreen(notebook: nb, path: f.path),
        ),
      );
      if (changed == true) state.changed();
      if (mounted) await _get(fetch: false);
    } else {
      await showNotebookFile(context, nb.id, f.path);
    }
  }

  void _openCommit(Commit c) => Navigator.push(context, MaterialPageRoute(builder: (_) => CommitScreen(hash: c.hash)));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final preview = _preview;
    final remote = state.current?.hasRemote() == true;
    Widget header(String text, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
          ),
          ?trailing,
        ],
      ),
    );
    Widget note(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
    final nothing = preview != null && preview.pending.isEmpty && preview.outgoing.isEmpty && preview.incoming.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Changes to sync'),
        actions: [
          IconButton(tooltip: 'Look again', icon: const Icon(Icons.refresh), onPressed: _fetching ? null : _load),
        ],
      ),
      body: preview == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Padding(padding: const EdgeInsets.all(24), child: Text(errorText(_error!))),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (preview.fetchError.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    color: theme.colorScheme.errorContainer,
                    child: ListTile(
                      leading: Icon(Icons.cloud_off_outlined, color: theme.colorScheme.onErrorContainer),
                      title: Text(
                        'Could not reach the remote',
                        style: TextStyle(color: theme.colorScheme.onErrorContainer),
                      ),
                      subtitle: Text(
                        '${preview.fetchError}\n\nWhat comes in is as of the last sync.',
                        style: TextStyle(color: theme.colorScheme.onErrorContainer),
                      ),
                    ),
                  ),
                if (nothing && !_fetching)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.cloud_done_outlined, size: 48, color: theme.colorScheme.primary),
                        const SizedBox(height: 12),
                        Text(
                          remote ? 'Nothing to sync: this device and the remote have the same notes.' : 'No changes.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                if (preview.pending.isNotEmpty) ...[
                  header('Changed here (${preview.pending.length})'),
                  note(
                    remote
                        ? 'Saved but not committed yet; a sync commits and sends them.'
                        : 'Saved but not committed yet; a sync commits them.',
                  ),
                  for (final f in preview.pending)
                    FileChangeTile(
                      change: f,
                      dense: true,
                      onTap: () {
                        if (f.type != ChangeType.CHANGE_TYPE_DELETED) _openFile(f);
                      },
                    ),
                ],
                if (preview.outgoing.isNotEmpty) ...[
                  header('To send (${preview.outgoing.length}${preview.moreOutgoing ? '+' : ''})'),
                  for (final c in preview.outgoing) CommitTile(commit: c, onTap: () => _openCommit(c)),
                ],
                if (remote && (preview.incoming.isNotEmpty || _fetching)) ...[
                  header(
                    'Coming in (${preview.incoming.length}${preview.moreIncoming ? '+' : ''})',
                    trailing: _fetching
                        ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : null,
                  ),
                  if (_fetching && preview.incoming.isEmpty) note('Asking the remote…'),
                  for (final c in preview.incoming) CommitTile(commit: c, onTap: () => _openCommit(c)),
                ],
              ],
            ),
      floatingActionButton: preview == null || state.checkedOut != null
          ? null
          : FloatingActionButton.extended(
              onPressed: state.syncing ? null : _sync,
              icon: state.syncing
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.sync),
              label: Text(remote ? 'Sync now' : 'Commit now'),
            ),
    );
  }
}

/// How a notebook stands, in small icons with numbers: files changed here,
/// commits to send and to receive, or that the last sync failed. Empty when
/// all is synced.
class SyncCounts extends StatelessWidget {
  const SyncCounts({super.key, required this.status});

  final SyncStatus? status;

  /// The same in words, for tooltips; empty when all is synced.
  static String describe(SyncStatus? st) {
    if (st == null) return '';
    if (st.state == SyncState.SYNC_STATE_ERROR) return 'Sync failed';
    String n(int count, String one, String many) => '$count ${count == 1 ? one : many}';
    return [
      if (st.pendingChanges > 0) n(st.pendingChanges, 'changed file', 'changed files'),
      if (st.ahead > 0) '${n(st.ahead, 'commit', 'commits')} to send',
      if (st.behind > 0) '${n(st.behind, 'commit', 'commits')} to receive',
      if (st.mirrors.any((m) => m.error.isNotEmpty)) 'pushing to a backup failed',
    ].join(', ');
  }

  static bool isEmpty(SyncStatus? st) => describe(st).isEmpty;

  @override
  Widget build(BuildContext context) {
    final st = status;
    if (isEmpty(st)) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget count(IconData icon, int n, {Color? color}) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? style?.color),
          const SizedBox(width: 2),
          Text('$n', style: style?.copyWith(color: color)),
        ],
      ),
    );
    return Tooltip(
      message: describe(st),
      child: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: st!.state == SyncState.SYNC_STATE_ERROR
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sync_problem, size: 14, color: theme.colorScheme.error),
                  const SizedBox(width: 4),
                  Text('Sync failed', style: style?.copyWith(color: theme.colorScheme.error)),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (st.pendingChanges > 0) count(Icons.edit_outlined, st.pendingChanges),
                  if (st.ahead > 0) count(Icons.arrow_upward, st.ahead),
                  if (st.behind > 0) count(Icons.arrow_downward, st.behind, color: theme.colorScheme.primary),
                  if (st.mirrors.any((m) => m.error.isNotEmpty))
                    Icon(Icons.backup_outlined, size: 14, color: theme.colorScheme.error),
                ],
              ),
      ),
    );
  }
}
