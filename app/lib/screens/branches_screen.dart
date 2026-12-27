import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_views.dart' show formatDateTime, fromUnix;
import 'compare_screen.dart';

/// The branches of the open notebook, here and on the remote. The notebook
/// shows one at a time and syncs that one; switching keeps every change,
/// committed to the branch it was made on.
class BranchesScreen extends StatefulWidget {
  const BranchesScreen({super.key});

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  List<Branch> _branches = [];
  bool _loading = true, _busy = false;
  String? _error, _fetchError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // What is known here first, then what the remote has now.
      await _load(fetch: false);
      if (mounted && AppScope.read(context).current!.hasRemote()) await _load();
    });
  }

  Future<void> _load({bool fetch = true}) async {
    final state = AppScope.read(context);
    setState(() => _loading = true);
    try {
      final res = await state.api.listBranches(
        ListBranchesRequest(notebookId: state.current!.id, fetch: fetch),
        options: state.long,
      );
      if (!mounted) return;
      setState(() {
        _branches = res.branches;
        _error = null;
        if (fetch) _fetchError = res.fetchError.isEmpty ? null : res.fetchError;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Runs a change with the list disabled, showing errors.
  Future<T?> _run<T>(Future<T> Function() f) async {
    setState(() => _busy = true);
    try {
      return await f();
    } catch (e) {
      if (mounted) showError(context, e);
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _switch(String name, {bool create = false}) async {
    final state = AppScope.read(context);
    final changed = await _run(() => state.switchBranch(name, create: create));
    if (changed == null || !mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          create
              ? 'Started the branch $name'
              : 'Switched to $name${changed.isEmpty ? '' : ' (${changed.length == 1 ? '1 file differs' : '${changed.length} files differ'})'}',
        ),
      ),
    );
  }

  Future<void> _create() async {
    final name = await promptText(
      context,
      title: 'New branch',
      label: 'Name',
      action: 'Create',
      helper: 'Starts from the notebook as it is now, and syncs on its own',
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final existing = _branches.where((b) => b.name == name.trim()).firstOrNull;
    await _switch(name.trim(), create: existing == null);
  }

  Future<void> _merge(Branch b) async {
    final state = AppScope.read(context);
    final yes = await confirm(
      context,
      title: 'Merge ${b.name} into ${state.branch}?',
      text:
          'The changes made on ${b.name} come over to ${state.branch}. Notes changed on both '
          'are merged line by line; where both changed the same lines, your version on ${state.branch} stays and '
          'the other becomes a conflict copy next to it.',
      action: 'Merge',
    );
    if (!yes || !mounted) return;
    final res = await _run(() => state.mergeBranch(b.name));
    if (res == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (res) {
          _ when res.conflicts.isNotEmpty =>
            'Merged ${b.name}; ${res.conflicts.length} note(s) changed in the same place became conflict copies',
          _ when res.changedPaths.isEmpty => '${state.branch} already has everything from ${b.name}',
          _ =>
            'Merged ${b.name}: ${res.changedPaths.length == 1 ? '1 file' : '${res.changedPaths.length} files'} changed',
        }),
      ),
    );
    await _load(fetch: false);
  }

  Future<void> _rename(Branch b) async {
    final state = AppScope.read(context);
    final onRemote = b.remote && state.current!.hasRemote();
    final res = await showDialog<(String, bool)>(
      context: context,
      builder: (_) => _RenameDialog(branch: b, onRemote: onRemote),
    );
    if (res == null || !mounted) return;
    final (to, remote) = res;
    if (to == b.name) return;
    final done = await _run(() async {
      await state.renameBranch(b.name, to, remote: remote);
      return true;
    });
    if (done == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Renamed ${b.name} to $to${onRemote && !remote ? ' on this device' : ''}')));
    await _load(fetch: false);
  }

  /// Compares [b] with another branch picked from the list: what [b] has
  /// that the other does not.
  Future<void> _compareWith(Branch b) async {
    final others = [
      for (final o in _branches)
        if (o.name != b.name && o.hasTip()) o,
    ]..sort((x, y) => x.current ? -1 : (y.current ? 1 : 0));
    final other = await showDialog<Branch>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Compare ${b.name} with'),
        children: [
          for (final o in others)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, o),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  o.current ? Icons.check_circle_outline : (o.local ? Icons.call_split : Icons.cloud_outlined),
                ),
                title: Text(o.name),
                subtitle: Text(
                  [
                    if (o.current) 'shown now',
                    if (!o.local) 'only on the remote',
                    formatDateTime(fromUnix(o.tip.time)),
                  ].join(' · '),
                ),
              ),
            ),
        ],
      ),
    );
    if (other == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CompareScreen(from: other.name, to: b.name),
      ),
    );
  }

  Future<void> _delete(Branch b) async {
    final state = AppScope.read(context);
    // Commits only this branch has are gone with it, unless the remote
    // keeps them.
    final loses = b.local && (!b.remote || b.ahead > 0);
    final remote = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${b.name}?'),
        content: Text(
          [
            if (b.local && b.remote)
              'Delete it only on this device, or on the remote too. Other devices keep their own copy; one '
                  'that shows this branch puts it back on the remote when it syncs.',
            if (!b.local) 'It is only on the remote. Devices that have it keep their own copy.',
            if (loses)
              'Changes made on it that were never merged into another branch${b.remote ? ' or synced' : ''} are lost.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          if (b.local)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(b.remote && state.current!.hasRemote() ? 'On this device' : 'Delete'),
            ),
          if (b.remote && state.current!.hasRemote())
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(b.local ? 'Everywhere' : 'Delete')),
        ],
      ),
    );
    if (remote == null || !mounted) return;
    final done = await _run(
      () => state.api.deleteBranch(
        DeleteBranchRequest(notebookId: state.current!.id, name: b.name, remote: remote),
        options: state.long,
      ),
    );
    if (done == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted ${b.name}')));
    await _load(fetch: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final nb = state.current!;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Branches'),
            Text(
              nb.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        bottom: _loading || _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _create,
        icon: const Icon(Icons.add),
        label: const Text('New branch'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
              ),
            if (_fetchError case final error?)
              ListTile(
                leading: Icon(Icons.cloud_off_outlined, color: theme.colorScheme.error),
                title: const Text('Could not ask the remote for its branches'),
                subtitle: Text(error, maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
            for (final b in _branches)
              _BranchTile(
                branch: b,
                enabled: !_busy,
                canMerge: state.checkedOut == null,
                onTap: () => b.current ? Navigator.pop(context) : _switch(b.name),
                canCompareWithOthers:
                    b.hasTip() && _branches.where((o) => o.hasTip() && o.name != b.name).length > (b.current ? 0 : 1),
                onMerge: () => _merge(b),
                onDelete: () => _delete(b),
                onRename: () => _rename(b),
                onCompareWith: () => _compareWith(b),
                onCompare: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CompareScreen(from: state.branch, to: b.name),
                  ),
                ),
              ),
            if (!nb.hasRemote() && _branches.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'This notebook has no remote, so its branches stay on this device.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  const _BranchTile({
    required this.branch,
    required this.enabled,
    required this.canMerge,
    required this.canCompareWithOthers,
    required this.onTap,
    required this.onMerge,
    required this.onDelete,
    required this.onRename,
    required this.onCompare,
    required this.onCompareWith,
  });

  final Branch branch;

  /// [canCompareWithOthers]: there are branches to compare with besides the
  /// current one.
  final bool enabled, canMerge, canCompareWithOthers;
  final VoidCallback onTap, onMerge, onDelete, onRename, onCompare, onCompareWith;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = branch;
    final tip = b.hasTip() ? b.tip : null;
    final where = [
      if (b.current) 'shown now',
      if (!b.local) 'only on the remote',
      if (b.local && !b.remote && !b.current) 'only on this device',
      if (b.ahead > 0) '${b.ahead} not synced',
      if (b.behind > 0) '${b.behind} new on the remote',
    ].join(' · ');
    return ListTile(
      enabled: enabled,
      selected: b.current,
      leading: Icon(
        b.current
            ? Icons.check_circle
            : b.local
            ? Icons.call_split
            : Icons.cloud_outlined,
        color: b.current ? theme.colorScheme.primary : null,
      ),
      title: Text(b.name),
      subtitle: Text(
        [
          if (tip != null)
            '${tip.subject.isEmpty ? '(no message)' : tip.subject} · ${formatDateTime(fromUnix(tip.time))}',
          if (tip == null) 'No commits yet',
          if (where.isNotEmpty) where,
        ].join('\n'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: where.isNotEmpty,
      onTap: onTap,
      trailing: PopupMenuButton<String>(
        enabled: enabled,
        tooltip: 'More',
        onSelected: (v) => switch (v) {
          'merge' => onMerge(),
          'compare' => onCompare(),
          'compareWith' => onCompareWith(),
          'rename' => onRename(),
          _ => onDelete(),
        },
        itemBuilder: (_) => [
          if (tip != null && !b.current)
            const PopupMenuItem(value: 'compare', child: MenuEntry(Icons.compare_arrows, 'Compare with current')),
          if (canCompareWithOthers)
            const PopupMenuItem(value: 'compareWith', child: MenuEntry(Icons.difference_outlined, 'Compare with…')),
          if (canMerge && !b.current)
            const PopupMenuItem(value: 'merge', child: MenuEntry(Icons.call_merge, 'Merge into current')),
          const PopupMenuItem(value: 'rename', child: MenuEntry(Icons.drive_file_rename_outline, 'Rename')),
          if (!b.current)
            const PopupMenuItem(value: 'delete', child: MenuEntry(Icons.delete_outline, 'Delete', destructive: true)),
        ],
      ),
    );
  }
}

/// Asks for a branch's new name and, when it is on the remote, whether to
/// rename it there too. Pops the name and that choice.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.branch, required this.onRemote});

  final Branch branch;

  /// The branch is on the notebook's remote.
  final bool onRemote;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.branch.name);
  bool _remote = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    // A branch only on the remote is renamed there.
    if (name.isNotEmpty) Navigator.pop(context, (name, widget.onRemote && (_remote || !widget.branch.local)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = widget.branch;
    return AlertDialog(
      title: Text('Rename ${b.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'New name'),
            onSubmitted: (_) => _done(),
          ),
          if (widget.onRemote && b.local) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _remote,
              onChanged: (v) => setState(() => _remote = v ?? true),
              title: const Text('On the remote too'),
              subtitle: Text(
                _remote
                    ? 'Other devices that show this branch put it back under the old name when they sync, '
                          'until they switch to the new one.'
                    : 'The remote keeps it as ${b.name}; syncing it puts it there under the new name as well.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _done, child: const Text('Rename')),
      ],
    );
  }
}
