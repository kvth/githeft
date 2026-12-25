import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backend/backend.dart';
import 'gen/githeft/v1/githeft.pbgrpc.dart';
import 'platform/platform.dart';
import 'screens/editor_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/setup_screen.dart';
import 'state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GitheftApp());
}

const _seed = Color(0xFF2E6B5E);

class GitheftApp extends StatefulWidget {
  const GitheftApp({super.key});

  @override
  State<GitheftApp> createState() => _GitheftAppState();
}

class _GitheftAppState extends State<GitheftApp> {
  AppState? _state;
  Object? _error;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final api = await connectBackend();
      final state = AppState(api, await SharedPreferences.getInstance());
      await state.load();
      setState(() => _state = state);
      Device.onShared(_openShare);
      Device.onOpenNote(_openNote);
      Device.onNewNote(_newNote);
      var share = await Device.takeShare();
      if (Device.takeShareId() case final id?) {
        try {
          final res = await api.takeShare(TakeShareRequest(id: id));
          share = SharedContent(
            subject: res.title,
            text: res.text,
            files: [for (final f in res.files) (f.name, Future.value(Uint8List.fromList(f.data)))],
          );
        } catch (_) {
          // Taken already, e.g. by a reload.
        }
      }
      if (share != null) WidgetsBinding.instance.addPostFrameCallback((_) => _openShare(share!));
      if (await Device.takeOpenNote() case (final notebook, final path)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openNote(notebook, path));
      }
      if (await Device.takeNewNote() case final kind?) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _newNote(kind));
      }
    } catch (e) {
      setState(() => _error = e);
    }
  }

  /// Text, links and images shared from another app become a new note in
  /// the open notebook, or with several notebooks in the one picked.
  Future<void> _openShare(SharedContent share) async {
    final state = _state;
    final nav = _navigator.currentState;
    if (share.isEmpty || state == null || nav == null) return;
    var nb = state.current;
    if (nb == null) {
      ScaffoldMessenger.maybeOf(
        nav.context,
      )?.showSnackBar(const SnackBar(content: Text('Set up a notebook first, then share again.')));
      return;
    }
    if (state.notebooks.length > 1) {
      final current = nb;
      final picked = await showDialog<Notebook>(
        context: nav.context,
        builder: (context) => SimpleDialog(
          title: const Text('Add to notebook'),
          children: [
            for (final n in [current, ...state.notebooks.where((n) => n.id != current.id)])
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, n),
                child: Row(
                  children: [
                    Icon(n.id == current.id ? Icons.book : Icons.book_outlined, size: 20),
                    const SizedBox(width: 12),
                    Flexible(child: Text(n.name, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
          ],
        ),
      );
      if (picked == null) return;
      if (picked.id != current.id) await state.select(picked);
      nb = picked;
    }
    final text = [
      if (share.subject.trim().isNotEmpty) '# ${share.subject.trim()}\n',
      if (share.text.trim().isNotEmpty) '${share.text.trim()}\n',
    ].join('\n');
    final target = nb;
    nav
        .push<bool>(
          MaterialPageRoute(
            builder: (_) => EditorScreen(
              notebook: target,
              folder: target.defaultFolder,
              type: NoteType.NOTE_TYPE_MARKDOWN,
              initialText: text,
              initialFiles: share.files,
            ),
          ),
        )
        .then((changed) {
          if (changed == true) state.changed();
        });
  }

  /// Opens the note of a reminder's notification, in its notebook.
  Future<void> _openNote(String notebook, String path) async {
    final state = _state;
    final nav = _navigator.currentState;
    if (state == null || nav == null) return;
    final nb = state.notebooks.where((n) => n.id == notebook).firstOrNull;
    if (nb == null) return;
    if (state.current?.id != nb.id) {
      // The notes of the other notebook, and the note on top of them.
      nav.popUntil((route) => route.isFirst);
      await state.select(nb);
    }
    final changed = await nav.push<bool>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(notebook: nb, path: path),
      ),
    );
    if (changed == true) state.changed();
  }

  /// A new note asked for from outside the app: a launcher shortcut, the
  /// Quick Settings tile or the home screen widget on Android, the
  /// installed web app's shortcuts. It goes into the open notebook; a
  /// voice note starts recording at once.
  Future<void> _newNote(String kind) async {
    final state = _state;
    final nav = _navigator.currentState;
    if (state == null || nav == null) return;
    final nb = state.current;
    if (nb == null) {
      ScaffoldMessenger.maybeOf(nav.context)?.showSnackBar(const SnackBar(content: Text('Set up a notebook first.')));
      return;
    }
    final type = switch (kind) {
      'checklist' => NoteType.NOTE_TYPE_CHECKLIST,
      'journal' => NoteType.NOTE_TYPE_JOURNAL,
      _ => NoteType.NOTE_TYPE_MARKDOWN,
    };
    final changed = await nav.push<bool>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(notebook: nb, folder: nb.defaultFolder, type: type, recordVoice: kind == 'voice'),
      ),
    );
    if (changed == true) state.changed();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    MaterialApp app({GlobalKey<NavigatorState>? navigatorKey, ThemeMode? themeMode, required Widget home}) =>
        MaterialApp(
          title: 'Githeft',
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          themeMode: themeMode ?? ThemeMode.system,
          theme: ThemeData(colorSchemeSeed: _seed, useMaterial3: true),
          darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark, useMaterial3: true),
          home: home,
        );
    // Starting up is a separate app: a navigator keeps its first page even
    // when home changes, so the real one starts fresh once the state is
    // there.
    if (state == null) {
      return app(
        home: Scaffold(
          body: Center(
            child: _error == null
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Githeft could not start:\n\n${errorText(_error!)}'),
                  ),
          ),
        ),
      );
    }
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => app(navigatorKey: _navigator, themeMode: state.themeMode, home: const _Home()),
      ),
    );
  }
}

/// The notes of the open notebook, or the setup when there is none yet.
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.current == null) return const SetupScreen(first: true);
    return const NotesScreen();
  }
}
