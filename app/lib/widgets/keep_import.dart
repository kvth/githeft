import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:grpc/service_api.dart' show CallOptions;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';

/// Imports a Google Keep export from Google Takeout into [notebook], or the open
/// notebook: asks for the folder, then for the .zip or the .json files, and
/// says what came over.
Future<void> importKeep(BuildContext context, [Notebook? notebook]) async {
  final state = AppScope.read(context);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final nb = notebook ?? state.current!;
  final folder = TextEditingController(text: 'Keep');
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Import from Google Keep'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Export Keep at takeout.google.com (deselect everything else), then choose the .zip you get, '
              'or the .json files from its Keep folder together with the images.\n\n'
              'Each note becomes a Markdown file. Labels become tags; pinned, archived and the colour go into the '
              'front matter, lists become checklists. Notes in Keep\'s trash are left out.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: folder,
              decoration: InputDecoration(
                labelText: 'Folder',
                helperText: 'In “${nb.name}”; empty for the top folder',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Choose files')),
      ],
    ),
  );
  final target = folder.text.trim().replaceAll(RegExp(r'^/+|/+$'), '');
  folder.dispose();
  if (go != true) return;
  final files = await FilePicker.pickFiles(dialogTitle: 'Google Keep export');
  if (files.isEmpty || !navigator.mounted) return;

  showDialog<void>(
    context: navigator.context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 24),
            Expanded(child: Text('Importing notes…')),
          ],
        ),
      ),
    ),
  );
  ImportKeepResponse res;
  try {
    res = await state.api.importKeep(
      ImportKeepRequest(
        notebookId: nb.id,
        folder: target,
        files: [for (final f in files) NamedFile(name: f.name, data: await f.readAsBytes())],
      ),
      options: CallOptions(timeout: const Duration(minutes: 30)),
    );
  } catch (e) {
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text('Import failed: ${errorText(e)}')));
    return;
  }
  navigator.pop();
  state.changedIn(nb.id);
  if (!navigator.mounted) return;
  final where = target.isEmpty ? nb.name : target;
  await showDialog<void>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      title: const Text('Import from Google Keep'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  '${res.imported == 1 ? '1 note' : '${res.imported} notes'} imported into $where'
                      '${res.attachments > 0 ? ', with ${res.attachments == 1 ? '1 attached file' : '${res.attachments} attached files'}' : ''}.',
                  if (res.trashed > 0)
                    '${res.trashed == 1 ? '1 note' : '${res.trashed} notes'} in Keep\'s trash left out.',
                ].join(' '),
              ),
              if (res.problems.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Problems', style: Theme.of(context).textTheme.titleSmall),
                for (final p in res.problems)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(p, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ),
  );
}
