import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../state.dart';

/// What the notes list and the editor do with notes: rename, move, delete
/// and share them.

void showError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
}

Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String initial = '',
  String? helper,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(labelText: label, helperText: helper, helperMaxLines: 2),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(action)),
      ],
    ),
  ).whenComplete(controller.dispose);
}

/// Asks a yes or no question; [action] is the yes.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
      ],
    ),
  );
  return yes == true;
}

/// What [pickFolder]'s dialog returns for "New folder"; no path has it.
const _newFolder = '\u0000new';

/// Lets the user pick a folder of the open notebook, "" being the top one;
/// [exclude] and the folders in it are left out. A new folder can be made
/// on the way.
Future<String?> pickFolder(BuildContext context, {required String title, String? exclude}) async {
  final state = AppScope.read(context);
  final nb = state.current!;
  final List<String> folders;
  try {
    final res = await state.api.listNotes(ListNotesRequest(notebookId: nb.id, recursive: true));
    folders = [
      '',
      for (final f in res.folders)
        if (exclude == null || (f.path != exclude && !f.path.startsWith('$exclude/'))) f.path,
    ];
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
  if (!context.mounted) return null;
  final picked = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final f in folders)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, f),
            child: Padding(
              padding: EdgeInsets.only(left: f.isEmpty ? 0 : 20.0 * '/'.allMatches(f).length + 20),
              child: Row(
                children: [
                  Icon(f.isEmpty ? Icons.book_outlined : Icons.folder_outlined, size: 20),
                  const SizedBox(width: 12),
                  Flexible(child: Text(f.isEmpty ? nb.name : f.split('/').last, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, _newFolder),
          child: const Row(
            children: [Icon(Icons.create_new_folder_outlined, size: 20), SizedBox(width: 12), Text('New folder…')],
          ),
        ),
      ],
    ),
  );
  if (picked != _newFolder || !context.mounted) return picked;
  final name = await promptText(
    context,
    title: 'New folder',
    label: 'Name',
    action: 'Create',
    helper: 'Use / for a folder inside another, like work/ideas',
  );
  if (name == null || name.trim().isEmpty) return null;
  try {
    await state.api.createFolder(CreateFolderRequest(notebookId: nb.id, path: name.trim()));
    return name.trim();
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
}

/// Asks for a new file name and renames the note; returns the renamed note.
Future<Note?> renameFile(BuildContext context, String path) async {
  final state = AppScope.read(context);
  final dir = p.posix.dirname(path);
  final name = await promptText(
    context,
    title: 'Rename file',
    label: 'File name',
    action: 'Rename',
    initial: p.posix.basenameWithoutExtension(path),
    helper: 'The extension ${p.posix.extension(path)} stays',
  );
  final newName = name?.trim() ?? '';
  if (newName.isEmpty || newName == p.posix.basenameWithoutExtension(path)) return null;
  if (newName.contains('/')) {
    if (context.mounted) showError(context, 'A file name cannot contain /. Use “Move to folder” to move it.');
    return null;
  }
  try {
    final note = await state.api.renameNote(
      RenameNoteRequest(notebookId: state.current!.id, path: path, newPath: dir == '.' ? newName : '$dir/$newName'),
    );
    state.changed();
    return note;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
}

/// Asks for a folder and moves the notes there; returns their new paths.
Future<List<String>?> moveNotes(BuildContext context, List<String> paths) async {
  final state = AppScope.read(context);
  final folder = await pickFolder(context, title: paths.length == 1 ? 'Move to' : 'Move ${paths.length} notes to');
  if (folder == null) return null;
  try {
    final res = await state.api.moveNotes(
      MoveNotesRequest(notebookId: state.current!.id, paths: paths, folder: folder),
    );
    state.changed();
    return res.paths;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
}

/// Asks and deletes the notes in one commit; returns whether they are gone.
Future<bool> deleteNotes(BuildContext context, List<NoteSummary> notes) async {
  final state = AppScope.read(context);
  final one = notes.length == 1;
  final yes = await confirm(
    context,
    title: one ? 'Delete note?' : 'Delete ${notes.length} notes?',
    text:
        '${one ? '“${notes.single.title}” is' : 'They are'} removed here and, after the next sync, everywhere. '
        'Git history keeps the old version.',
    action: 'Delete',
  );
  if (!yes) return false;
  try {
    await state.api.deleteNote(DeleteNoteRequest(notebookId: state.current!.id, paths: notes.map((n) => n.path)));
    state.changed();
    return true;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

/// Hands the note's text to another app, or copies it where there is no
/// share sheet.
Future<void> shareNote(BuildContext context, {required String title, required String text}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (await Device.shareText(subject: title, text: text)) return;
  } catch (_) {
    // No share sheet after all: copy instead.
  }
  await Clipboard.setData(ClipboardData(text: text));
  messenger.showSnackBar(const SnackBar(content: Text('Copied the note’s text')));
}
