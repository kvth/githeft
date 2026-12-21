import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import '../state.dart';
import 'note_colors.dart';

/// What the notes list and the editor do with notes: rename, move, delete,
/// archive, colour and share them.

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
  final messenger = ScaffoldMessenger.of(context);
  try {
    final res = await state.api.renameNote(
      RenameNoteRequest(notebookId: state.current!.id, path: path, newPath: dir == '.' ? newName : '$dir/$newName'),
    );
    state.notesMoved(state.current!.id, {path: res.note.summary.path});
    state.changed();
    showRelinked(messenger, res.relinked);
    return res.note;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
}

/// Shows [text] for a few seconds with an Undo button that runs [undo].
void showUndo(ScaffoldMessengerState messenger, AppState state, String text, Future<void> Function() undo) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
      persist: false,
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          try {
            await undo();
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text('Undo failed: ${errorText(e)}')));
          }
          state.changed();
        },
      ),
    ),
  );
}

String _notes(int n) => n == 1 ? '1 note' : '$n notes';

/// Says in which notes a rename or move updated the links, if any.
String relinkedText(List<String> relinked) =>
    relinked.isEmpty ? '' : 'Updated links in ${relinked.length == 1 ? relinked.single : _notes(relinked.length)}';

/// Shows [relinkedText] when there is something to say.
void showRelinked(ScaffoldMessengerState messenger, List<String> relinked) {
  if (relinked.isEmpty) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(relinkedText(relinked))));
}

/// Asks for a folder and moves the notes there; returns their new paths.
/// The move can be undone for a moment.
Future<List<String>?> moveNotes(BuildContext context, List<String> paths) async {
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final nb = state.current!;
  final folder = await pickFolder(context, title: paths.length == 1 ? 'Move to' : 'Move ${paths.length} notes to');
  if (folder == null) return null;
  try {
    final res = await state.api.moveNotes(MoveNotesRequest(notebookId: nb.id, paths: paths, folder: folder));
    state.notesMoved(nb.id, {for (var i = 0; i < paths.length && i < res.paths.length; i++) paths[i]: res.paths[i]});
    state.changed();
    // Back to the folders they came from.
    final back = <String, List<String>>{};
    for (var i = 0; i < paths.length && i < res.paths.length; i++) {
      if (paths[i] == res.paths[i]) continue;
      final dir = p.posix.dirname(paths[i]);
      back.putIfAbsent(dir == '.' ? '' : dir, () => []).add(res.paths[i]);
    }
    if (back.isNotEmpty) {
      final relinked = res.relinked.isEmpty ? '' : '. ${relinkedText(res.relinked)}';
      showUndo(
        messenger,
        state,
        'Moved ${_notes(paths.length)} to ${folder.isEmpty ? nb.name : folder}$relinked',
        () async {
          for (final MapEntry(key: dir, value: moved) in back.entries) {
            final undone = await state.api.moveNotes(MoveNotesRequest(notebookId: nb.id, paths: moved, folder: dir));
            state.notesMoved(nb.id, {
              for (var i = 0; i < moved.length && i < undone.paths.length; i++) moved[i]: undone.paths[i],
            });
          }
        },
      );
    }
    return res.paths;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  }
}

/// Moves the notes to the trash in one commit; returns whether they are
/// gone. Undo brings them back right away, the trash later.
Future<bool> deleteNotes(BuildContext context, List<NoteSummary> notes) async {
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final nb = state.current!;
  final paths = [for (final n in notes) n.path];
  try {
    final res = await state.api.deleteNote(DeleteNoteRequest(notebookId: nb.id, paths: paths));
    state.notesGone(nb.id, paths);
    state.changed();
    final what = notes.length == 1 ? '“${notes.single.title}”' : _notes(notes.length);
    final trashed = [
      for (final t in res.trashPaths)
        if (t.isNotEmpty) t,
    ];
    showUndo(messenger, state, 'Moved $what to the trash', () async {
      if (trashed.isNotEmpty) await state.api.restoreTrash(RestoreTrashRequest(notebookId: nb.id, paths: trashed));
    });
    return true;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

/// Archives the notes, or with [archive] false takes them out of the
/// archive; can be undone for a moment. Returns whether it worked.
Future<bool> archiveNotes(BuildContext context, List<NoteSummary> notes, {bool archive = true}) async {
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final nb = state.current!;
  final changed = notes.where((n) => n.archived != archive).map((n) => n.path).toList();
  Future<void> set(bool value) async {
    for (final path in changed) {
      await state.api.updateNoteMeta(UpdateNoteMetaRequest(notebookId: nb.id, path: path, archived: value));
    }
  }

  try {
    await set(archive);
  } catch (e) {
    state.changed();
    if (context.mounted) showError(context, e);
    return false;
  }
  state.changed();
  final what = notes.length == 1 ? '“${notes.single.title}”' : _notes(notes.length);
  showUndo(messenger, state, archive ? 'Archived $what' : 'Moved $what out of the archive', () => set(!archive));
  return true;
}

/// Asks for a colour and gives it to the notes; returns it, or null when
/// cancelled or failed.
Future<String?> colorNotes(BuildContext context, List<NoteSummary> notes) async {
  final state = AppScope.read(context);
  final nb = state.current!;
  final current = notes.map((n) => n.color).toSet();
  final color = await pickColor(context, current: current.length == 1 ? current.single : '\u0000');
  if (color == null) return null;
  try {
    for (final n in notes.where((n) => n.color != color)) {
      await state.api.updateNoteMeta(UpdateNoteMetaRequest(notebookId: nb.id, path: n.path, color: color));
    }
    state.changed();
    return color;
  } catch (e) {
    state.changed();
    if (context.mounted) showError(context, e);
    return null;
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
