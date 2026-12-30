import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:grpc/service_api.dart' show CallOptions;
import 'package:grpc/grpc_or_grpcweb.dart' show GrpcError;
import 'package:shared_preferences/shared_preferences.dart';

import 'gen/githeft/v1/githeft.pbgrpc.dart';
import 'markdown/code_highlight.dart' show monoFont, monoFallback;
import 'platform/platform.dart';

/// Turns errors from the core into something to show the user.
String errorText(Object e) {
  if (e is GrpcError) return e.message?.isNotEmpty == true ? e.message! : e.codeName;
  return e.toString();
}

/// Whether the file at [path] holds settings the notebook keeps: a
/// .githeft.yaml in any folder, or .githeft/ of older versions.
bool isSettingsFile(String path) =>
    path == '.githeft.yaml' || path.endsWith('/.githeft.yaml') || path.startsWith('.githeft/');

/// The font of the editor's text: the app's sans serif, a serif or
/// monospace.
enum EditorFont { sans, serif, mono }

/// The serif font, bundled as the web has no system fonts.
const serifFont = 'GitheftSerif';

/// What image captions in the preview show: the alt text ![alt](…), the
/// title ![…](… "title") or both.
enum ImageCaptions { none, alt, title, both }

/// How images look in the dark theme: as they are, or with inverted
/// brightness (keeping their colours), which suits drawings and scans.
enum ImageTheming { off, invert }

/// Whether images show in the editor below their links, unfolded or
/// folded until unfolded one by one.
enum EditorImages { shown, folded, off }

/// A note opened lately, with its title as it was then.
typedef RecentNote = ({String path, String title});

/// Where a note was scrolled to: in which [view] ('text', 'preview' or
/// 'list'), how far down in pixels and as a share of the whole, and how
/// wide the view was, which decides whether the pixels still fit.
typedef NotePosition = ({String view, double pixels, double fraction, double width});

/// App-wide state: the notebooks, the open one and its sync status. Screens
/// listen to it and reload their notes when [notesVersion] changes.
class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState(this.api, this._prefs) {
    WidgetsBinding.instance.addObserver(this);
    themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == _prefs.getString('themeMode'),
      orElse: () => ThemeMode.system,
    );
    backgroundSync = _prefs.getInt('backgroundSync') ?? 0;
    imageCaptions = ImageCaptions.values.asNameMap()[_prefs.getString('imageCaptions')] ?? ImageCaptions.both;
    imageTheming = ImageTheming.values.asNameMap()[_prefs.getString('imageTheming')] ?? ImageTheming.off;
    editorImages = EditorImages.values.asNameMap()[_prefs.getString('editorImages')] ?? EditorImages.shown;
    linkPreviews = _prefs.getBool('linkPreviews') ?? true;
    checkedToBottom = _prefs.getBool('checkedToBottom') ?? true;
    autoPair = _prefs.getBool('autoPair') ?? true;
    keyboardOnTap = _prefs.getBool('keyboardOnTap') ?? true;
    splitView = _prefs.getBool('splitView') ?? true;
    documentMap = _prefs.getBool('documentMap') ?? false;
    wordCount = _prefs.getBool('wordCount') ?? false;
    spellCheck = _prefs.getBool('spellCheck') ?? true;
    scrollTogether = _prefs.getBool('scrollTogether') ?? true;
    editorFont = EditorFont.values.asNameMap()[_prefs.getString('editorFont')] ?? EditorFont.sans;
    editorFontSize = (_prefs.getDouble('editorFontSize') ?? defaultFontSize).clamp(minFontSize, maxFontSize);
    editorLineHeight = _prefs.getDouble('editorLineHeight') ?? defaultLineHeight;
    lineNumbers = _prefs.getBool('lineNumbers') ?? false;
    wrapColumn = _prefs.getInt('wrapColumn') ?? 0;
    markdownChecks = _prefs.getBool('markdownChecks') ?? true;
    codeLanguages = _prefs.getStringList('codeLanguages') ?? defaultCodeLanguages;
    lastCodeLanguage = _prefs.getString('lastCodeLanguage') ?? '';
    notesSplit = _prefs.getDouble('notesSplit') ?? 0.5;
    showHidden = _prefs.getBool('showHidden') ?? false;
  }

  final GitheftClient api;
  final SharedPreferences _prefs;

  List<Notebook> notebooks = [];
  Notebook? current;
  SyncStatus? status;
  bool syncing = false;
  late ThemeMode themeMode;

  /// Minutes between syncs while the app is closed; 0 is off.
  late int backgroundSync;

  late ImageCaptions imageCaptions;
  late ImageTheming imageTheming;
  late EditorImages editorImages;

  /// Show title and image of web pages linked in notes.
  late bool linkPreviews;

  /// Checklists list checked items below the others.
  late bool checkedToBottom;

  /// The editor closes brackets and backticks as they are typed.
  late bool autoPair;

  /// On phones, tapping the text opens the keyboard; without it only the
  /// editor's keyboard button does.
  late bool keyboardOnTap;

  /// Wide screens show the editor and the preview side by side.
  late bool splitView;

  /// The editor shows the whole note in small beside the text, in place of
  /// the scroll bar.
  late bool documentMap;

  /// The editor counts the words of the note while it is written.
  late bool wordCount;

  /// The editor marks words the dictionaries do not know.
  late bool spellCheck;

  /// The editor's font, the size of its text, and how high its lines are
  /// (as a multiple of the size).
  late EditorFont editorFont;
  late double editorFontSize;
  late double editorLineHeight;

  static const defaultFontSize = 16.0, minFontSize = 10.0, maxFontSize = 32.0;
  static const defaultLineHeight = 1.5;

  /// The editors number their lines.
  late bool lineNumbers;

  /// Where the editor wraps lines: after this many characters, or at its
  /// edge when 0.
  late int wrapColumn;

  /// The editor marks Markdown mistakes, like skipped heading levels.
  late bool markdownChecks;

  /// The languages the code block button offers when held, in this order,
  /// as they go after the fence.
  late List<String> codeLanguages;
  static const defaultCodeLanguages = [
    'bash',
    'python',
    'javascript',
    'typescript',
    'json',
    'yaml',
    'sql',
    'go',
    'rust',
    'java',
    'kotlin',
    'c',
    'cpp',
    'html',
    'css',
    'diff',
  ];

  /// The language picked last for a code block, which a tap on the button
  /// starts one in; "" for none.
  late String lastCodeLanguage;

  /// The style of the note editor's text: [base] in the chosen font, size
  /// and line height.
  TextStyle editorStyle(TextStyle base) => base.copyWith(
    fontFamily: switch (editorFont) {
      EditorFont.sans => base.fontFamily,
      EditorFont.serif => serifFont,
      EditorFont.mono => monoFont,
    },
    fontFamilyFallback: switch (editorFont) {
      EditorFont.sans => base.fontFamilyFallback,
      EditorFont.serif => const ['serif'],
      EditorFont.mono => monoFallback,
    },
    fontSize: editorFontSize,
    height: editorLineHeight,
  );

  /// The style of the text file editor: [mono] in the chosen size and line
  /// height, a little smaller (14 at 16) and tighter (1.4 at 1.5), as
  /// monospace looks bigger.
  TextStyle codeStyle(TextStyle mono) =>
      mono.copyWith(fontSize: editorFontSize * 0.875, height: editorLineHeight * 1.4 / defaultLineHeight);

  Future<void> setEditorFont(EditorFont v) async {
    editorFont = v;
    await _prefs.setString('editorFont', v.name);
    notifyListeners();
  }

  Future<void> setEditorFontSize(double v) async {
    editorFontSize = v.clamp(minFontSize, maxFontSize).roundToDouble();
    await _prefs.setDouble('editorFontSize', editorFontSize);
    notifyListeners();
  }

  Future<void> setEditorLineHeight(double v) async {
    editorLineHeight = v;
    await _prefs.setDouble('editorLineHeight', v);
    notifyListeners();
  }

  Future<void> setLineNumbers(bool v) async {
    lineNumbers = v;
    await _prefs.setBool('lineNumbers', v);
    notifyListeners();
  }

  Future<void> setWrapColumn(int v) async {
    wrapColumn = v;
    await _prefs.setInt('wrapColumn', v);
    notifyListeners();
  }

  Future<void> setMarkdownChecks(bool v) async {
    markdownChecks = v;
    await _prefs.setBool('markdownChecks', v);
    notifyListeners();
  }

  Future<void> setCodeLanguages(List<String> v) async {
    codeLanguages = List.unmodifiable(v);
    await _prefs.setStringList('codeLanguages', v);
    notifyListeners();
  }

  Future<void> setLastCodeLanguage(String v) async {
    lastCodeLanguage = v;
    await _prefs.setString('lastCodeLanguage', v);
    notifyListeners();
  }

  /// The languages notes are checked in when neither they nor their
  /// folders name any: chosen in the settings, else the device's.
  List<String> get spellLanguages {
    final chosen = _prefs.getStringList('spellLanguages');
    if (chosen != null && chosen.isNotEmpty) return chosen;
    final device = [for (final l in WidgetsBinding.instance.platformDispatcher.locales) l.toLanguageTag()];
    return device.isEmpty ? const ['en'] : device;
  }

  /// Whether the languages are the device's, not chosen.
  bool get spellLanguagesFromDevice => (_prefs.getStringList('spellLanguages') ?? const []).isEmpty;

  /// Chooses the languages; empty for the device's.
  Future<void> setSpellLanguages(List<String> languages) async {
    if (languages.isEmpty) {
      await _prefs.remove('spellLanguages');
    } else {
      await _prefs.setStringList('spellLanguages', languages);
    }
    notifyListeners();
  }

  Future<void> setSpellCheck(bool v) async {
    spellCheck = v;
    await _prefs.setBool('spellCheck', v);
    notifyListeners();
  }

  /// The text and its preview scroll together: the preview beside the
  /// text follows it, and the other way round, and switching between them
  /// keeps the place.
  late bool scrollTogether;

  /// The share of the width the first of two notes side by side takes.
  late double notesSplit;

  /// Folders list their hidden files and folders too, whose names start
  /// with a dot.
  late bool showHidden;

  /// Bumped whenever notes may have changed on disk.
  int notesVersion = 0;

  /// Something a sync wants the user to know, shown once by the notes list.
  String? notice;

  Timer? _syncSoon;
  Timer? _periodic;
  Timer? _remindersSoon;

  static const _longCall = Duration(minutes: 10);
  CallOptions get long => CallOptions(timeout: _longCall);

  Future<void> load() async {
    final res = await api.listNotebooks(ListNotebooksRequest());
    notebooks = res.notebooks;
    final last = _prefs.getString('notebook');
    current = notebooks.where((n) => n.id == last).firstOrNull ?? notebooks.firstOrNull;
    notifyListeners();
    if (current != null) {
      await _afterSwitch();
    }
    _periodic = Timer.periodic(const Duration(minutes: 10), (_) => _autoSync());
    remindersMayHaveChanged();
  }

  /// Notes may have got, changed or lost reminders: the alarms are set
  /// again a moment later, so several changes in a row are read once.
  void remindersMayHaveChanged() {
    if (!Device.remindersSupported) return;
    _remindersSoon?.cancel();
    _remindersSoon = Timer(const Duration(seconds: 2), () => unawaited(Device.refreshReminders()));
  }

  Future<void> reloadNotebooks() async {
    final res = await api.listNotebooks(ListNotebooksRequest());
    notebooks = res.notebooks;
    current = notebooks.where((n) => n.id == current?.id).firstOrNull ?? notebooks.firstOrNull;
    notifyListeners();
  }

  /// The notebook's files changed in a way that may bring the note settings
  /// it keeps in its .githeft.yaml files.
  void _settingsMayHaveChanged() => unawaited(reloadNotebooks().catchError((_) {}));

  Future<void> select(Notebook nb) async {
    current = nb;
    status = null;
    await _prefs.setString('notebook', nb.id);
    notesVersion++;
    notifyListeners();
    await _afterSwitch();
  }

  Future<void> _afterSwitch() async {
    await refreshStatus();
    _autoSync();
  }

  Future<void> added(Notebook nb) async {
    await reloadNotebooks();
    await select(notebooks.firstWhere((n) => n.id == nb.id, orElse: () => nb));
  }

  void updated(Notebook nb) {
    notebooks = [for (final n in notebooks) n.id == nb.id ? nb : n];
    if (current?.id == nb.id) current = nb;
    notifyListeners();
  }

  Future<void> removed() async {
    await reloadNotebooks();
    remindersMayHaveChanged();
    if (current != null) {
      await select(current!);
    } else {
      status = null;
      notesVersion++;
      notifyListeners();
    }
  }

  /// The sync status of the other notebooks, as last asked for.
  final Map<String, SyncStatus> _statuses = {};

  /// How the notebook [id] stands with its remote, as far as known.
  SyncStatus? statusOf(String id) => id == current?.id ? status : _statuses[id];

  /// Asks every notebook how it stands, as when the drawer lists them.
  Future<void> refreshStatuses() async {
    for (final nb in notebooks) {
      if (nb.id == current?.id) continue;
      try {
        _statuses[nb.id] = await api.getSyncStatus(GetSyncStatusRequest(notebookId: nb.id));
      } catch (_) {}
    }
    await refreshStatus();
  }

  Future<void> refreshStatus() async {
    final nb = current;
    if (nb == null) return;
    try {
      final st = await api.getSyncStatus(GetSyncStatusRequest(notebookId: nb.id));
      if (current?.id == nb.id) {
        status = st;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// The older commit the open notebook shows, read only; null while it
  /// shows the latest version.
  Commit? get checkedOut => status?.hasCheckedOut() == true ? status!.checkedOut : null;

  /// Shows the open notebook as it was at the commit [hash], or with null
  /// the latest version again.
  Future<void> checkout(String? hash) async {
    final nb = current;
    if (nb == null) return;
    final res = await api.checkout(
      CheckoutRequest(notebookId: nb.id, hash: hash ?? ''),
      options: long,
    );
    if (current?.id != nb.id) return;
    status = res.status;
    notesVersion++;
    notifyListeners();
    _settingsMayHaveChanged();
    remindersMayHaveChanged();
    if (hash == null) _autoSync();
  }

  /// Brings back [paths], or the whole notebook, as they were at the commit
  /// [hash], in a new commit. Returns the files that changed.
  Future<List<String>> restore(String hash, [List<String> paths = const [], String? to]) async {
    final res = await api.restore(
      RestoreRequest(notebookId: current!.id, hash: hash, paths: paths, toPath: to),
      options: long,
    );
    await refreshStatus();
    changed();
    _settingsMayHaveChanged();
    return res.paths;
  }

  /// Takes back what the commit [hash] changed, in a new commit. Returns
  /// the files that changed.
  Future<List<String>> revert(String hash) async {
    final res = await api.revertCommit(
      RevertCommitRequest(notebookId: current!.id, hash: hash),
      options: long,
    );
    await refreshStatus();
    changed();
    _settingsMayHaveChanged();
    return res.paths;
  }

  /// The branch the open notebook shows and syncs.
  String get branch => status?.branch ?? '';

  /// Makes the open notebook show the branch [name], after committing the
  /// changes to the current one; with [create] a new branch starts at the
  /// current commit. Returns the files that differ between the branches.
  Future<List<String>> switchBranch(String name, {bool create = false}) async {
    final nb = current!;
    final res = await api.switchBranch(
      SwitchBranchRequest(notebookId: nb.id, name: name, createMissing: create),
      options: long,
    );
    if (nb.hasRemote()) {
      updated(nb.deepCopy()..remote.branch = name);
    }
    if (current?.id != nb.id) return res.paths;
    status = res.status;
    notesVersion++;
    notifyListeners();
    _settingsMayHaveChanged();
    remindersMayHaveChanged();
    _autoSync();
    return res.paths;
  }

  /// Merges the branch [name] into the current one, as a sync merges.
  Future<MergeBranchResponse> mergeBranch(String name) async {
    final res = await api.mergeBranch(
      MergeBranchRequest(notebookId: current!.id, name: name),
      options: long,
    );
    status = res.status;
    changed();
    _settingsMayHaveChanged();
    return res;
  }

  /// Gives the branch [name] the name [to], with [remote] on the remote
  /// too; the open notebook goes on showing and syncing it when it is the
  /// current one.
  Future<void> renameBranch(String name, String to, {required bool remote}) async {
    final nb = current!;
    final shown = name == branch;
    final res = await api.renameBranch(
      RenameBranchRequest(notebookId: nb.id, name: name, newName: to, remote: remote),
      options: long,
    );
    if (shown && nb.hasRemote()) updated(nb.deepCopy()..remote.branch = to);
    if (current?.id != nb.id) return;
    status = res.status;
    notifyListeners();
  }

  /// Something changed locally: sync a moment later, so several quick
  /// changes go out together.
  void changed() {
    notesVersion++;
    notifyListeners();
    remindersMayHaveChanged();
    if (current?.autoSync != true || !current!.hasRemote()) {
      unawaited(refreshStatus());
      return;
    }
    _syncSoon?.cancel();
    _syncSoon = Timer(const Duration(seconds: 3), () => sync());
  }

  /// Something changed locally in the notebook [id]: [changed] for the open
  /// one; another syncs its changes when it is opened.
  void changedIn(String id) {
    if (current?.id == id) {
      changed();
    } else {
      _settingsMayHaveChanged();
      remindersMayHaveChanged();
    }
  }

  void _autoSync() {
    if (current?.autoSync == true && current!.hasRemote()) unawaited(sync());
  }

  /// Syncs the open notebook. The result lands in [status]; errors are not
  /// thrown, the status says what went wrong.
  Future<SyncStatus?> sync() async {
    final nb = current;
    if (nb == null || syncing) return status;
    _syncSoon?.cancel();
    syncing = true;
    notifyListeners();
    try {
      final st = await api.sync(SyncRequest(notebookId: nb.id), options: long);
      if (current?.id == nb.id) {
        status = st;
        if (st.changedPaths.isNotEmpty) {
          notesVersion++;
          remindersMayHaveChanged();
        }
        if (st.changedPaths.any(isSettingsFile)) _settingsMayHaveChanged();
        if (st.conflicts.isNotEmpty) {
          notice =
              '${st.conflicts.length} note(s) were changed here and elsewhere in the same place. '
              'Your version stays; the other one is next to it, marked as a conflict copy.';
        }
      }
      return st;
    } catch (e) {
      if (current?.id == nb.id) {
        status = SyncStatus(state: SyncState.SYNC_STATE_ERROR, error: errorText(e));
      }
      return status;
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> setBackgroundSync(int minutes) async {
    await Device.scheduleBackgroundSync(minutes);
    backgroundSync = minutes;
    await _prefs.setInt('backgroundSync', minutes);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.setString('themeMode', mode.name);
    notifyListeners();
  }

  Future<void> setImageCaptions(ImageCaptions v) async {
    imageCaptions = v;
    await _prefs.setString('imageCaptions', v.name);
    notifyListeners();
  }

  Future<void> setImageTheming(ImageTheming v) async {
    imageTheming = v;
    await _prefs.setString('imageTheming', v.name);
    notifyListeners();
  }

  Future<void> setEditorImages(EditorImages v) async {
    editorImages = v;
    await _prefs.setString('editorImages', v.name);
    notifyListeners();
  }

  Future<void> setLinkPreviews(bool v) async {
    linkPreviews = v;
    await _prefs.setBool('linkPreviews', v);
    notifyListeners();
  }

  Future<void> setCheckedToBottom(bool v) async {
    checkedToBottom = v;
    await _prefs.setBool('checkedToBottom', v);
    notifyListeners();
  }

  Future<void> setAutoPair(bool v) async {
    autoPair = v;
    await _prefs.setBool('autoPair', v);
    notifyListeners();
  }

  Future<void> setKeyboardOnTap(bool v) async {
    keyboardOnTap = v;
    await _prefs.setBool('keyboardOnTap', v);
    notifyListeners();
  }

  Future<void> setSplitView(bool v) async {
    splitView = v;
    await _prefs.setBool('splitView', v);
    notifyListeners();
  }

  Future<void> setDocumentMap(bool v) async {
    documentMap = v;
    await _prefs.setBool('documentMap', v);
    notifyListeners();
  }

  Future<void> setWordCount(bool v) async {
    wordCount = v;
    await _prefs.setBool('wordCount', v);
    notifyListeners();
  }

  Future<void> setScrollTogether(bool v) async {
    scrollTogether = v;
    await _prefs.setBool('scrollTogether', v);
    notifyListeners();
  }

  Future<void> setNotesSplit(double v) async {
    notesSplit = v;
    await _prefs.setDouble('notesSplit', v);
  }

  Future<void> setShowHidden(bool v) async {
    showHidden = v;
    await _prefs.setBool('showHidden', v);
    notesVersion++;
    notifyListeners();
  }

  /// How many notes [recentNotes] keeps per notebook.
  static const recentCount = 6;

  /// The notes last opened in the notebook [id], the latest first.
  List<RecentNote> recentNotes(String id) {
    try {
      return [
        for (final e in jsonDecode(_prefs.getString('recent.$id') ?? '[]') as List)
          (path: e['path'] as String, title: e['title'] as String),
      ];
    } catch (_) {
      return [];
    }
  }

  void _setRecent(String id, List<RecentNote> notes) {
    final seen = <String>{};
    final kept = notes.where((n) => seen.add(n.path)).take(recentCount);
    unawaited(
      _prefs.setString(
        'recent.$id',
        jsonEncode([
          for (final n in kept) {'path': n.path, 'title': n.title},
        ]),
      ),
    );
  }

  /// The note at [path] of the notebook [id] was opened (or saved under a
  /// new title): it goes to the top of [recentNotes].
  void noteOpened(String id, String path, String title) =>
      _setRecent(id, [(path: path, title: title.isEmpty ? path : title), ...recentNotes(id)]);

  /// Notes of the notebook [id] were renamed or moved, from the keys of
  /// [moves] to their values; a key ending in / is a folder.
  void notesMoved(String id, Map<String, String> moves) {
    String moved(String path) {
      for (final MapEntry(key: from, value: to) in moves.entries) {
        if (path == from) return to;
        if (from.endsWith('/') && path.startsWith(from)) return to + path.substring(from.length);
      }
      return path;
    }

    _setRecent(id, [for (final n in recentNotes(id)) (path: moved(n.path), title: n.title)]);
    _setPositions(id, {for (final MapEntry(:key, :value) in _positions(id).entries) moved(key): value});
    _setFolds(id, {for (final MapEntry(:key, :value) in _folds(id).entries) moved(key): value});
  }

  /// Notes of the notebook [id] are gone; a path ending in / is a folder.
  void notesGone(String id, Iterable<String> paths) {
    bool gone(String path) => paths.any((g) => path == g || (g.endsWith('/') && path.startsWith(g)));
    _setRecent(id, [
      for (final n in recentNotes(id))
        if (!gone(n.path)) n,
    ]);
    _setPositions(id, Map.of(_positions(id))..removeWhere((path, _) => gone(path)));
    _setFolds(id, Map.of(_folds(id))..removeWhere((path, _) => gone(path)));
  }

  /// The first lines (from 0) of the regions folded in the note at [path]
  /// of the notebook [id] when it was last left.
  List<int> noteFolds(String id, String path) {
    try {
      final all = (jsonDecode(_prefs.getString('folds.$id') ?? '{}') as Map).cast<String, Object?>();
      return [for (final l in (all[path] as List? ?? const [])) l as int];
    } catch (_) {
      return const [];
    }
  }

  void setNoteFolds(String id, String path, List<int> lines) {
    final all = _folds(id)..remove(path);
    if (lines.isNotEmpty) all[path] = lines;
    _setFolds(id, all);
  }

  Map<String, Object?> _folds(String id) {
    try {
      return (jsonDecode(_prefs.getString('folds.$id') ?? '{}') as Map).cast();
    } catch (_) {
      return {};
    }
  }

  void _setFolds(String id, Map<String, Object?> folds) {
    final kept = folds.entries.skip(max(0, folds.length - positionCount));
    unawaited(_prefs.setString('folds.$id', jsonEncode(Map.fromEntries(kept))));
  }

  /// How many notes per notebook [notePosition] remembers.
  static const positionCount = 200;

  Map<String, Object?> _positions(String id) {
    try {
      return (jsonDecode(_prefs.getString('positions.$id') ?? '{}') as Map).cast();
    } catch (_) {
      return {};
    }
  }

  void _setPositions(String id, Map<String, Object?> positions) {
    final kept = positions.entries.skip(max(0, positions.length - positionCount));
    unawaited(_prefs.setString('positions.$id', jsonEncode(Map.fromEntries(kept))));
  }

  /// Where the note at [path] of the notebook [id] was scrolled to when it
  /// was last left on this device; null at the top.
  NotePosition? notePosition(String id, String path) {
    try {
      if (_positions(id)[path] case {
        'view': final String view,
        'pixels': final num pixels,
        'fraction': final num fraction,
        'width': final num width,
      }) {
        return (view: view, pixels: pixels.toDouble(), fraction: fraction.toDouble(), width: width.toDouble());
      }
    } catch (_) {}
    return null;
  }

  /// The note at [path] of the notebook [id] was left at [position]; the
  /// latest ones are kept.
  void setNotePosition(String id, String path, NotePosition? position) {
    final positions = _positions(id)..remove(path);
    if (position != null && position.pixels > 0) {
      positions[path] = {
        'view': position.view,
        'pixels': position.pixels,
        'fraction': position.fraction,
        'width': position.width,
      };
    }
    _setPositions(id, positions);
  }

  /// The app's own preferences for a settings export.
  Map<String, String> appSettings() => {
    'themeMode': themeMode.name,
    'backgroundSync': '$backgroundSync',
    'imageCaptions': imageCaptions.name,
    'imageTheming': imageTheming.name,
    'editorImages': editorImages.name,
    'linkPreviews': '$linkPreviews',
    'checkedToBottom': '$checkedToBottom',
    'autoPair': '$autoPair',
    'keyboardOnTap': '$keyboardOnTap',
    'splitView': '$splitView',
    'documentMap': '$documentMap',
    'wordCount': '$wordCount',
    'spellCheck': '$spellCheck',
    if (!spellLanguagesFromDevice) 'spellLanguages': spellLanguages.join(','),
    'scrollTogether': '$scrollTogether',
    'editorFont': editorFont.name,
    'editorFontSize': '$editorFontSize',
    'editorLineHeight': '$editorLineHeight',
    'lineNumbers': '$lineNumbers',
    'wrapColumn': '$wrapColumn',
    'markdownChecks': '$markdownChecks',
    'showHidden': '$showHidden',
    for (final k in ['authorName', 'authorEmail']) k: ?_prefs.getString(k),
  };

  /// Applies preferences from a settings import. The background sync is
  /// only switched on where this device supports it.
  Future<void> applyAppSettings(Map<String, String> app) async {
    final mode = ThemeMode.values.where((m) => m.name == app['themeMode']).firstOrNull;
    if (mode != null) await setThemeMode(mode);
    if (ImageCaptions.values.asNameMap()[app['imageCaptions']] case final v?) await setImageCaptions(v);
    if (ImageTheming.values.asNameMap()[app['imageTheming']] case final v?) await setImageTheming(v);
    if (EditorImages.values.asNameMap()[app['editorImages']] case final v?) await setEditorImages(v);
    if (bool.tryParse(app['linkPreviews'] ?? '') case final v?) await setLinkPreviews(v);
    if (bool.tryParse(app['checkedToBottom'] ?? '') case final v?) await setCheckedToBottom(v);
    if (bool.tryParse(app['autoPair'] ?? '') case final v?) await setAutoPair(v);
    if (bool.tryParse(app['keyboardOnTap'] ?? '') case final v?) await setKeyboardOnTap(v);
    if (bool.tryParse(app['splitView'] ?? '') case final v?) await setSplitView(v);
    if (bool.tryParse(app['documentMap'] ?? '') case final v?) await setDocumentMap(v);
    if (bool.tryParse(app['wordCount'] ?? '') case final v?) await setWordCount(v);
    if (bool.tryParse(app['spellCheck'] ?? '') case final v?) await setSpellCheck(v);
    if (app['spellLanguages'] case final v?) await setSpellLanguages(v.split(',').where((l) => l.isNotEmpty).toList());
    if (bool.tryParse(app['scrollTogether'] ?? '') case final v?) await setScrollTogether(v);
    if (EditorFont.values.asNameMap()[app['editorFont']] case final v?) await setEditorFont(v);
    if (double.tryParse(app['editorFontSize'] ?? '') case final v?) await setEditorFontSize(v);
    if (double.tryParse(app['editorLineHeight'] ?? '') case final v?) await setEditorLineHeight(v);
    if (bool.tryParse(app['lineNumbers'] ?? '') case final v?) await setLineNumbers(v);
    if (int.tryParse(app['wrapColumn'] ?? '') case final v?) await setWrapColumn(v);
    if (bool.tryParse(app['markdownChecks'] ?? '') case final v?) await setMarkdownChecks(v);
    if (bool.tryParse(app['showHidden'] ?? '') case final v?) await setShowHidden(v);
    for (final k in ['authorName', 'authorEmail']) {
      if (app[k] case final v?) await _prefs.setString(k, v);
    }
    final minutes = int.tryParse(app['backgroundSync'] ?? '');
    if (minutes != null && Device.backgroundSyncSupported && minutes != backgroundSync) {
      await setBackgroundSync(minutes);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      notesVersion++;
      notifyListeners();
      _autoSync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncSoon?.cancel();
    _periodic?.cancel();
    super.dispose();
  }
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Without listening, for callbacks.
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
