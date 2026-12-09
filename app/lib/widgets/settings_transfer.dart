import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:grpc/service_api.dart' show CallOptions;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';

/// Saves the settings to a file: asks whether private keys and passwords go
/// along, then lets the user pick where the file goes.
Future<void> exportSettings(BuildContext context) async {
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final secrets = await showDialog<bool>(context: context, builder: (_) => const _ExportDialog());
  if (secrets == null) return;
  try {
    final res = await state.api.exportSettings(
      ExportSettingsRequest(includeSecrets: secrets, app: state.appSettings().entries),
    );
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Export settings',
      fileName: res.fileName,
      bytes: Uint8List.fromList(res.data),
      mimeType: 'application/json',
    );
    if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Settings exported')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Export failed: ${errorText(e)}')));
  }
}

class _ExportDialog extends StatefulWidget {
  const _ExportDialog();

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  bool _secrets = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Export settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notebooks with their remotes and options, SSH host keys and the app\'s preferences. '
            'Notes are not part of it; an import clones them from their remotes.',
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Include private keys and passwords'),
            subtitle: const Text('Without them, SSH keys must already be on the importing device'),
            value: _secrets,
            onChanged: (v) => setState(() => _secrets = v ?? false),
          ),
          if (_secrets)
            Text(
              'The file is not encrypted. Anyone who has it can read and push to your repositories.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _secrets), child: const Text('Export')),
      ],
    );
  }
}

/// Reads a settings file, applies it and shows what happened to each
/// notebook.
Future<void> importSettings(BuildContext context) async {
  final state = AppScope.read(context);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final file = await FilePicker.pickFile(
    dialogTitle: 'Import settings',
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (file == null || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 24),
            Expanded(child: Text('Importing… Notebooks are cloned, which can take a while.')),
          ],
        ),
      ),
    ),
  );
  ImportSettingsResponse res;
  try {
    res = await state.api.importSettings(
      ImportSettingsRequest(data: await file.readAsBytes()),
      options: CallOptions(timeout: const Duration(minutes: 30)),
    );
  } catch (e) {
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text('Import failed: ${errorText(e)}')));
    return;
  }
  navigator.pop();
  try {
    await state.applyAppSettings(res.app);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Some preferences were not applied: ${errorText(e)}')));
  }
  await state.reloadNotebooks();
  if (state.current case final nb?) await state.select(nb);

  if (!navigator.mounted) return;
  await showDialog<void>(context: navigator.context, builder: (_) => _ImportResultDialog(res));
  navigator.popUntil((r) => r.isFirst);
}

class _ImportResultDialog extends StatelessWidget {
  const _ImportResultDialog(this.res);

  final ImportSettingsResponse res;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    (IconData, Color, String) describe(ImportResult r) => switch (r) {
      ImportResult.IMPORT_RESULT_UPDATED => (Icons.sync, theme.colorScheme.primary, 'Updated'),
      ImportResult.IMPORT_RESULT_CLONED => (Icons.cloud_download_outlined, theme.colorScheme.primary, 'Cloned'),
      ImportResult.IMPORT_RESULT_OPENED => (Icons.folder_open_outlined, theme.colorScheme.primary, 'Opened'),
      ImportResult.IMPORT_RESULT_SKIPPED => (Icons.remove_circle_outline, theme.colorScheme.outline, 'Skipped'),
      _ => (Icons.error_outline, theme.colorScheme.error, 'Failed'),
    };
    return AlertDialog(
      title: const Text('Settings imported'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (res.notebooks.isEmpty) const Text('The file has no notebooks.'),
            for (final nb in res.notebooks)
              Builder(
                builder: (context) {
                  final (icon, color, label) = describe(nb.result);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon, color: color),
                    title: Text(nb.name),
                    subtitle: Text(nb.message.isEmpty ? label : '$label: ${nb.message}'),
                  );
                },
              ),
            const SizedBox(height: 8),
            Text(
              res.keysAdded > 0
                  ? '${res.keysAdded} SSH key(s) added.'
                  : res.hadSecrets
                  ? 'The SSH keys were already on this device.'
                  : 'The file has no private keys or passwords.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    );
  }
}
