import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grpc/grpc_or_grpcweb.dart' show GrpcError, StatusCode;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/formatting.dart';
import '../markdown/note_markdown.dart';
import '../markdown/syntax.dart' show FrontMatterEntry, splitFrontMatter;
import '../markdown/table_editing.dart' show ColumnAlign, MarkdownTable, keepTableAligned;
import '../platform/platform.dart';
import '../state.dart';
import '../widgets/checklist_editor.dart';
import '../widgets/file_drop.dart';
import '../widgets/link_preview.dart';
import '../widgets/wide_tables.dart';
import '../widgets/markdown_controller.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_colors.dart';
import '../widgets/note_export.dart';
import '../widgets/note_picker.dart';
import '../widgets/note_preview.dart';
import '../widgets/note_views.dart' show formatDateTime;
import '../widgets/pointer_popup.dart';
import '../widgets/tag_picker.dart';
import 'conflict_screen.dart';
import 'history_screen.dart';

/// Edits one note: as Markdown, as a checklist or as a journal entry. The
/// text is saved (and committed) when leaving the editor and when the app
/// goes to the background; the notes list then syncs.
class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.notebook,
    this.path,
    this.folder = '',
    this.tags = const [],
    this.type = NoteType.NOTE_TYPE_MARKDOWN,
    this.initialText = '',
    this.initialFiles = const [],
    this.raw = false,
  });

  final Notebook notebook;

  /// Null for a new note.
  final String? path;

  /// Folder, tags, type and content of a new note; the files (shared from
  /// another app) are attached to it.
  final String folder;
  final List<String> tags;
  final NoteType type;
  final String initialText;
  final List<NewFile> initialFiles;

  /// Edit the whole file, front matter included.
  final bool raw;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> with WidgetsBindingObserver {
  final _text = MarkdownController();
  final _focus = FocusNode();
  final _undo = UndoHistoryController();
  TextEditingValue _last = TextEditingValue.empty;

  /// Find in note: the search, its matches and the current one.
  bool _finding = false;
  final _find = TextEditingController();
  final _findFocus = FocusNode();
  List<TextRange> _matches = const [];
  int _match = -1;

  /// Only the text, without app bar and toolbar.
  bool _zen = false;

  /// The notebook's tags, and those matching the #tag being typed.
  List<String> _allTags = const [];
  List<String> _tagSuggestions = const [];

  String? _path;
  Note? _note;
  List<String>? _tags; // set when changed in this editor
  late NoteType _type;
  List<NoteSummary> _backlinks = [];
  bool _raw = false;
  bool _preview = false;
  bool _loading = true;
  bool _savedSomething = false;
  bool _saving = false;
  bool _attaching = false;
  String? _error;

  /// The image or web page behind the link under the mouse or the finger
  /// in the text, shown next to it.
  final _popup = PointerPopup();

  /// The link whose popup a tap or a click showed.
  String? _tappedLink;

  /// The preview, to scroll to headings.
  final _markdownKey = GlobalKey<NoteMarkdownState>();

  /// The link around the cursor, offered to open, and whether the cursor
  /// is in a table, which shows the table's toolbar.
  String? _cursorLink;
  bool _inTable = false;

  /// What the preview next to the text shows, a moment behind the typing.
  final _previewText = ValueNotifier<String>('');
  Timer? _previewTimer;

  /// The link under a Ctrl+click, followed when the button goes up.
  String? _clickLink;

  /// Stops taking pasted files (the web).
  void Function()? _stopPaste;

  /// The scrolling of the text, which tables too wide for it follow.
  final _textScroll = ScrollController();

  /// Set while the text is adjusted after typing, which changes it again.
  bool _adjusting = false;

  /// The last touch on the text, and a second one that came right after it
  /// but somewhere else: Flutter takes that for a double tap and selects a
  /// word, while it was meant to move the cursor.
  ({Offset position, Duration time})? _lastTouch;
  Offset? _farSecondTap;

  /// What the editor started from, to merge with changes made meanwhile.
  String _baseRevision = '', _baseContent = '';

  /// How the note is written: from .editorconfig, the .githeft.yaml files
  /// and its front matter.
  EditorSettings _settings = EditorSettings(alignTables: true, indentSize: 4);

  String get _listMarker => _settings.hasListMarker() ? _settings.listMarker : '-';

  String get _folder => _path == null ? widget.folder : p.posix.dirname(_path!).replaceFirst(RegExp(r'^\.$'), '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _path = widget.path;
    _type = widget.type;
    _raw = widget.raw;
    if (widget.tags.isNotEmpty) _tags = List.of(widget.tags);
    _text.addListener(_onText);
    _text.onImageEnter = _showImagePreview;
    _text.onImageExit = _hidePopup;
    _text.onLinkEnter = (url, at) => _showLinkPreview(url, at, hover: true);
    _text.onLinkExit = _hidePopup;
    _stopPaste = Device.onPasteFiles(_pastedFiles);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hidePopup();
    _stopPaste?.call();
    _previewTimer?.cancel();
    _previewText.dispose();
    if (_zen && Device.isAndroid) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _text.dispose();
    _textScroll.dispose();
    _focus.dispose();
    _undo.dispose();
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      unawaited(_save());
    }
  }

  void _onText() {
    // A link's popup from a tap or a click stays while the cursor is in
    // the link; on the web the cursor gets there after the click.
    if (_text.value.text != _last.text ||
        !_text.selection.isCollapsed ||
        (_tappedLink != null && _linkTargetAt(_text.selection.baseOffset) != _tappedLink)) {
      _hidePopup();
    }
    if (_farSecondTap case final at? when !_text.selection.isCollapsed) {
      _farSecondTap = null;
      _moveCursorTo(at);
      return;
    }
    final changed = _text.value.text != _last.text;
    if (_adjusting) {
      _last = _text.value;
      return;
    }
    if (changed) {
      final old = _last;
      _last = _text.value;
      _adjusting = true;
      try {
        if (_text.continueList(old) ||
            (AppScope.read(context).autoPair && _text.autoPair(old)) ||
            _text.linkPastedUrl(old)) {
          _last = _text.value;
        }
      } finally {
        _adjusting = false;
      }
      _previewTimer?.cancel();
      _previewTimer = Timer(const Duration(milliseconds: 300), () => _previewText.value = _text.text);
    } else {
      _last = _text.value;
    }
    if (changed && _finding) _updateMatches(keep: true);
    _suggestTags();
    _updateCursorInfo();
  }

  /// The link and the table around the cursor.
  void _updateCursorInfo() {
    final sel = _text.selection;
    final editing = sel.isValid && !_preview && _type != NoteType.NOTE_TYPE_CHECKLIST;
    final link = editing && sel.isCollapsed ? _text.linkAt(sel.baseOffset) : null;
    final inTable = editing && _text.table != null;
    if (link != _cursorLink || inTable != _inTable) {
      setState(() {
        _cursorLink = link;
        _inTable = inTable;
      });
    }
  }

  /// Files pasted into the page (the web), taken while the text has the
  /// focus.
  bool _pastedFiles(List<NewFile> files) {
    if (!mounted || !_focus.hasFocus || _preview || _loading || _error != null) return false;
    _attachFiles(files);
    return true;
  }

  /// Ctrl+V on Linux: copied files and images are attached, text pasted.
  Future<void> _paste() async {
    final editable = _focus.context?.findAncestorStateOfType<EditableTextState>();
    try {
      final files = await Device.clipboardFiles();
      // An image along with text (as office programs copy) is the text.
      final image = files.length == 1 && files.single.$1 == 'pasted.png';
      if (files.isNotEmpty && !(image && await Clipboard.hasStrings())) {
        await _attachFiles([for (final f in files) (f.$1, Future.value(f.$2))]);
        return;
      }
    } catch (_) {
      // Then it is text.
    }
    editable?.pasteText(SelectionChangedCause.keyboard);
  }

  /// Tab and Shift+Tab move between table cells and indent list items,
  /// Tab elsewhere inserts spaces or a tab, as the editor settings say;
  /// Alt and the arrows move table rows and columns; Ctrl+V pastes images
  /// on Linux.
  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (e.logicalKey == LogicalKeyboardKey.tab && !keys.isControlPressed && !keys.isAltPressed && !keys.isMetaPressed) {
      final back = keys.isShiftPressed;
      // Elsewhere Tab indents as code does; the focus stays in the text.
      if (!_text.editTable((t) => t.step(back: back)) && !_text.indentList(out: back) && !back) {
        _text.insert(_settings.indentWithTabs ? '\t' : ' ' * (_settings.indentSize > 0 ? _settings.indentSize : 4));
      }
      return KeyEventResult.handled;
    }
    // Alt and the arrows move the cursor's table row or column.
    if (keys.isAltPressed && !keys.isControlPressed && !keys.isMetaPressed && !keys.isShiftPressed) {
      final void Function(MarkdownTable t)? move = switch (e.logicalKey) {
        LogicalKeyboardKey.arrowUp => (t) => t.moveRow(up: true),
        LogicalKeyboardKey.arrowDown => (t) => t.moveRow(),
        LogicalKeyboardKey.arrowLeft => (t) => t.moveColumn(left: true),
        LogicalKeyboardKey.arrowRight => (t) => t.moveColumn(),
        _ => null,
      };
      if (move != null && _text.editTable(move)) return KeyEventResult.handled;
    }
    if (Device.isLinux &&
        e is KeyDownEvent &&
        e.logicalKey == LogicalKeyboardKey.keyV &&
        keys.isControlPressed &&
        !keys.isShiftPressed &&
        !keys.isAltPressed) {
      _paste();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Follows a link of the note: to one of its headings, a web page or
  /// another note.
  Future<void> _followLink(String href) async {
    if (href.startsWith('#')) {
      _jumpTo(href.substring(1));
    } else if (href.startsWith('wiki:')) {
      await _openLink(Uri.decodeComponent(href.substring(5)));
    } else if (Uri.tryParse(href) case final uri? when uri.hasScheme) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await _openLink(href);
    }
  }

  /// Shows the heading [fragment] (its id or text): scrolled to in the
  /// preview, the cursor put on it in the text.
  void _jumpTo(String fragment) {
    _markdownKey.currentState?.scrollTo(fragment);
    if (_preview) return;
    final at = _text.headingOffset(fragment);
    if (at == null) return;
    _text.selection = TextSelection.collapsed(offset: at);
    _focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.context?.findAncestorStateOfType<EditableTextState>()?.bringIntoView(TextPosition(offset: at));
    });
  }

  /// The note's headings to jump to.
  Future<void> _showOutline() async {
    final headings = _text.outline();
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        if (headings.isEmpty) {
          return const Padding(padding: EdgeInsets.fromLTRB(24, 0, 24, 32), child: Text('The note has no headings.'));
        }
        final top = headings.map((h) => h.level).reduce(min);
        return ListView(
          shrinkWrap: true,
          children: [
            for (final h in headings)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.only(left: 24.0 + 20 * (h.level - top), right: 24),
                title: Text(h.text.isEmpty ? '(empty)' : h.text),
                onTap: () => Navigator.pop(context, h.id),
              ),
          ],
        );
      },
    );
    if (id != null && mounted) _jumpTo(id);
  }

  static final _tagBeforeCursor = RegExp(r'(?:^|\s)#([\p{L}\p{N}_/-]+)$', unicode: true);

  /// Offers the notebook's tags that start like the #tag before the cursor.
  void _suggestTags() {
    final sel = _text.selection;
    var found = const <String>[];
    if (sel.isValid && sel.isCollapsed && !_preview && _allTags.isNotEmpty) {
      final before = _text.text.substring(0, sel.baseOffset);
      final m = _tagBeforeCursor.firstMatch(before.substring(before.lastIndexOf('\n') + 1));
      if (m != null) {
        final typed = m.group(1)!.toLowerCase();
        found = _allTags.where((t) => t.toLowerCase().startsWith(typed) && t.toLowerCase() != typed).take(10).toList();
      }
    }
    if (!listEquals(found, _tagSuggestions)) setState(() => _tagSuggestions = found);
  }

  /// Replaces the #tag being typed with [tag].
  void _completeTag(String tag) {
    final at = _text.selection.baseOffset;
    final start = _text.text.lastIndexOf('#', at - 1) + 1;
    _text.value = TextEditingValue(
      text: _text.text.replaceRange(start, at, '$tag '),
      selection: TextSelection.collapsed(offset: start + tag.length + 1),
    );
    _focus.requestFocus();
  }

  Future<void> _loadTags() async {
    try {
      final res = await AppScope.read(context).api.listTags(ListTagsRequest(notebookId: widget.notebook.id));
      if (mounted) _allTags = [for (final t in res.tags) t.name];
    } catch (_) {}
  }

  void _openFind() {
    final sel = _text.selection;
    if (sel.isValid && !sel.isCollapsed && !sel.textInside(_text.text).contains('\n')) {
      _find.text = sel.textInside(_text.text);
    }
    _find.selection = TextSelection(baseOffset: 0, extentOffset: _find.text.length);
    setState(() {
      _finding = true;
      _preview = false;
    });
    _findFocus.requestFocus();
    _updateMatches();
  }

  void _closeFind() {
    final match = _match >= 0 && _match < _matches.length ? _matches[_match] : null;
    setState(() {
      _finding = false;
      _matches = const [];
      _match = -1;
    });
    _text.highlight(const [], -1);
    if (match != null) _text.selection = TextSelection(baseOffset: match.start, extentOffset: match.end);
    _focus.requestFocus();
  }

  /// Finds the search in the text; the current match becomes the first one
  /// after the cursor, or with [keep] stays where it was.
  void _updateMatches({bool keep = false}) {
    final q = _find.text;
    final matches = q.isEmpty
        ? const <TextRange>[]
        : [
            for (final m in RegExp(RegExp.escape(q), caseSensitive: false, unicode: true).allMatches(_text.text))
              TextRange(start: m.start, end: m.end),
          ];
    var index = -1;
    if (matches.isNotEmpty) {
      if (keep && _match >= 0) {
        index = min(_match, matches.length - 1);
      } else {
        final from = _text.selection.isValid ? _text.selection.start : 0;
        index = max(0, matches.indexWhere((m) => m.start >= from));
      }
    }
    setState(() {
      _matches = matches;
      _match = index;
    });
    _text.highlight(matches, index);
    if (!keep) _revealMatch();
  }

  void _stepMatch(int by) {
    if (_matches.isEmpty) return;
    setState(() => _match = (_match + by) % _matches.length);
    _text.highlight(_matches, _match);
    _revealMatch();
  }

  /// Scrolls the text to the current match.
  void _revealMatch() {
    if (_match < 0) return;
    final offset = _matches[_match].start;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.context?.findAncestorStateOfType<EditableTextState>()?.bringIntoView(TextPosition(offset: offset));
    });
  }

  void _setZen(bool on) {
    setState(() => _zen = on);
    if (Device.isAndroid) {
      SystemChrome.setEnabledSystemUIMode(on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    }
    if (on) _hidePopup();
  }

  Future<void> _load() async {
    unawaited(_loadTags());
    final path = _path;
    if (path == null) {
      _text.text = widget.initialText;
      setState(() => _loading = false);
      unawaited(_loadFolderSettings());
      if (widget.initialFiles.isNotEmpty) await _attachFiles(widget.initialFiles);
      if (_type != NoteType.NOTE_TYPE_CHECKLIST) _focus.requestFocus();
      return;
    }
    try {
      final note = await AppScope.read(context).api.getNote(GetNoteRequest(notebookId: widget.notebook.id, path: path));
      _setNote(note);
      setState(() {
        _loading = false;
      });
      unawaited(_loadBacklinks());
    } catch (e) {
      setState(() {
        _loading = false;
        _error = errorText(e);
      });
    }
  }

  /// For a new note: the editor settings of the folder it goes into.
  Future<void> _loadFolderSettings() async {
    try {
      final res = await AppScope.read(context).api.getFolderSettings(
        GetFolderSettingsRequest(
          notebookId: widget.notebook.id,
          folder: widget.folder.isEmpty ? widget.notebook.defaultFolder : widget.folder,
        ),
      );
      if (mounted && _path == null) {
        setState(() => _settings = res.inherited.editor.deepCopy()..mergeFromMessage(res.own.editor));
      }
    } catch (_) {}
  }

  Future<void> _loadBacklinks() async {
    final path = _path;
    if (path == null) return;
    try {
      final res = await AppScope.read(
        context,
      ).api.getBacklinks(GetBacklinksRequest(notebookId: widget.notebook.id, path: path));
      if (mounted) setState(() => _backlinks = res.notes);
    } catch (_) {}
  }

  void _setNote(Note note) {
    _note = note;
    _path = note.summary.path;
    _type = note.summary.type;
    if (note.hasEditor()) _settings = note.editor;
    _baseRevision = note.revision;
    _baseContent = _raw ? note.raw : note.body;
    _text.value = TextEditingValue(text: _baseContent);
    _last = _text.value;
    _previewText.value = _baseContent;
  }

  bool get _dirty => _text.text != _baseContent || _tags != null;

  /// Takes over the file when it changed meanwhile, e.g. restored from the
  /// history; closes when it is gone.
  /// With [always] it takes over what else changed too, like the conflict
  /// copies next to it.
  Future<void> _reloadIfChanged({bool always = false}) async {
    final path = _path;
    if (path == null) return;
    try {
      final note = await AppScope.read(context).api.getNote(GetNoteRequest(notebookId: widget.notebook.id, path: path));
      if (mounted && !_dirty && (always || note.revision != _baseRevision)) setState(() => _setNote(note));
    } on GrpcError catch (e) {
      if (mounted && e.code == StatusCode.notFound) Navigator.pop(context, true);
    } catch (_) {}
  }

  /// Saves if anything changed. Returns false when saving failed.
  Future<bool> _save() async {
    if (!_dirty || _saving || _error != null) return true;
    if (_path == null && _text.text.trim().isEmpty) return true;
    _tidy();
    final state = AppScope.read(context);
    _saving = true;
    final content = _text.text;
    try {
      final res = await state.api.saveNote(
        SaveNoteRequest(
          notebookId: widget.notebook.id,
          path: _path ?? '',
          folder: widget.folder,
          content: content,
          raw: _raw,
          baseRevision: _baseRevision,
          baseContent: _baseContent,
          tags: _tags == null ? null : TagList(tags: _tags),
          type: _path == null ? _type : null,
        ),
      );
      _savedSomething = true;
      _tags = null;
      _note = res.note;
      if (res.note.hasEditor()) _settings = res.note.editor;
      _path = res.note.summary.path;
      _baseRevision = res.note.revision;
      final saved = _raw ? res.note.raw : res.note.body;
      // Typing may have continued while saving; only take over the saved
      // text (e.g. merged with a sync) if it did not.
      if (_text.text == content && saved != content) {
        final sel = _text.selection;
        _text.value = TextEditingValue(
          text: saved,
          selection: sel.isValid && sel.end <= saved.length ? sel : TextSelection.collapsed(offset: saved.length),
        );
      }
      _baseContent = saved;
      if (mounted) {
        setState(() {});
        if (res.conflictCopy.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'The note changed elsewhere in the same place. The other version is in ${res.conflictCopy}.',
              ),
            ),
          );
        }
      }
      return true;
    } catch (e) {
      if (mounted) showError(context, e);
      return false;
    } finally {
      _saving = false;
    }
  }

  /// Tidies the text as the editor settings say, the cursor staying on its
  /// line.
  void _tidy() {
    final old = _text.value;
    final tidied = tidyNote(old.text, _settings, raw: _raw);
    if (tidied == old.text) return;
    final sel = old.selection;
    _adjusting = true;
    try {
      _text.value = TextEditingValue(
        text: tidied,
        selection: sel.isValid
            ? TextSelection(
                baseOffset: keepLine(old.text, tidied, sel.baseOffset),
                extentOffset: keepLine(old.text, tidied, sel.extentOffset),
              )
            : sel,
      );
    } finally {
      _adjusting = false;
    }
  }

  Future<void> _close() async {
    if (await _save() && mounted) Navigator.pop(context, _savedSomething);
  }

  Future<void> _editTags() async {
    final current = _tags ?? _note?.frontMatterTags ?? const [];
    final controller = TextEditingController(text: current.join(', '));
    final res = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tags'),
        content: SizedBox(
          width: 400,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              // The tags that fit what is being typed after the last comma.
              final parts = controller.text.split(',');
              final typed = parts.last.trim().replaceFirst('#', '').toLowerCase();
              final taken = {for (final t in parts) t.trim().toLowerCase()};
              final offer = _allTags
                  .where((t) => !taken.contains(t.toLowerCase()) && t.toLowerCase().startsWith(typed))
                  .take(12);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'work, ideas',
                      helperText: 'Comma separated, stored in the front matter. #tags in the text count too.',
                      helperMaxLines: 2,
                    ),
                    onSubmitted: (v) => Navigator.pop(context, v),
                  ),
                  if (offer.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in offer)
                          ActionChip(
                            label: Text(t),
                            onPressed: () {
                              parts.last = parts.length == 1 ? t : ' $t';
                              final text = '${parts.join(',')}, ';
                              controller.value = TextEditingValue(
                                text: text,
                                selection: TextSelection.collapsed(offset: text.length),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Set')),
        ],
      ),
    );
    controller.dispose();
    if (res == null) return;
    setState(() {
      _tags = res.split(',').map((t) => t.trim().replaceFirst(RegExp('^#'), '')).where((t) => t.isNotEmpty).toList();
    });
  }

  /// The note's tags in the front matter, with the changes not saved yet.
  List<String> get _currentTags => _tags ?? _note?.frontMatterTags ?? const [];

  /// Gives the note [tags] and saves it.
  Future<void> _setTags(List<String> tags) async {
    setState(() => _tags = tags);
    await _save();
  }

  Future<void> _addTag() async {
    final current = _currentTags;
    final tag = await pickTag(context, all: _allTags, taken: current);
    if (tag == null || !mounted) return;
    if (!_allTags.any((t) => t.toLowerCase() == tag.toLowerCase())) _allTags = [..._allTags, tag];
    await _setTags([...current, tag]);
  }

  Future<void> _toggleRaw() async {
    if (!await _save()) return;
    setState(() => _raw = !_raw);
    if (_note != null) _setNote(_note!);
  }

  /// Saves first, so the note exists, then changes its front matter.
  Future<void> _updateMeta({bool? pinned, NoteType? type, String? color}) async {
    if (_path == null && _text.text.trim().isEmpty) {
      if (type != null) setState(() => _type = type);
      if (pinned != null || color != null) showError(context, 'Write something first');
      return;
    }
    if (!await _save() || !mounted) return;
    final state = AppScope.read(context);
    try {
      final note = await state.api.updateNoteMeta(
        UpdateNoteMetaRequest(notebookId: widget.notebook.id, path: _path, pinned: pinned, type: type, color: color),
      );
      _savedSomething = true;
      setState(() => _setNote(note));
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _menu(String action) async {
    switch (action) {
      case 'raw':
        await _toggleRaw();
      case 'pin':
        await _updateMeta(pinned: !(_note?.summary.pinned ?? false));
      case 'tag':
        await _addTag();
      case 'color':
        final color = await pickColor(context, current: _note?.summary.color ?? '');
        if (color != null && mounted) await _updateMeta(color: color);
      case 'archive':
        if (_text.text.trim().isEmpty && _path == null) return;
        if (!await _save() || !mounted || _note == null) return;
        final archived = _note!.summary.archived;
        if (!await archiveNotes(context, [_note!.summary], archive: !archived) || !mounted) return;
        _savedSomething = true;
        if (archived) {
          await _reloadIfChanged(always: true);
        } else {
          Navigator.pop(context, true);
        }
      case 'checklist':
        await _updateMeta(
          type: _type == NoteType.NOTE_TYPE_CHECKLIST ? NoteType.NOTE_TYPE_MARKDOWN : NoteType.NOTE_TYPE_CHECKLIST,
        );
      case 'rename':
        if (_path == null || !await _save() || !mounted) return;
        final note = await renameFile(context, _path!);
        if (note != null) {
          _savedSomething = true;
          setState(() => _setNote(note));
        }
      case 'move':
        if (_path == null || !await _save() || !mounted) return;
        final moved = await moveNotes(context, [_path!]);
        if (moved == null || !mounted) return;
        _savedSomething = true;
        try {
          final note = await AppScope.read(
            context,
          ).api.getNote(GetNoteRequest(notebookId: widget.notebook.id, path: moved.single));
          setState(() => _setNote(note));
        } catch (e) {
          if (mounted) showError(context, e);
        }
      case 'history':
        if (_path == null || !await _save() || !mounted) return;
        await Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(path: _path)));
        // A restore may have changed the note.
        if (mounted && !_dirty) await _reloadIfChanged();
      case 'web':
        openWeb(_note!.webUrl);
      case 'share':
        await shareNote(context, title: _title, text: _text.text.trim());
      case 'find':
        _openFind();
      case 'outline':
        _showOutline();
      case 'export':
        await exportNote(
          context,
          notebookId: widget.notebook.id,
          folder: _folder,
          title: _title,
          text: _text.text,
          frontMatter: _raw ? null : _frontMatter,
        );
      case 'zen':
        _setZen(true);
      case 'discard':
        final yes = await confirm(
          context,
          title: 'Discard changes?',
          text: 'The note goes back to how it was when last saved.',
          action: 'Discard',
        );
        if (!yes || !mounted) return;
        setState(() {
          _tags = null;
          _text.value = TextEditingValue(text: _baseContent);
        });
      case 'delete':
        if (_path == null) {
          _text.clear();
          _baseContent = '';
          if (mounted) Navigator.pop(context, false);
          return;
        }
        final summary = _note?.summary ?? NoteSummary(path: _path, title: _path);
        if (await deleteNotes(context, [summary]) && mounted) {
          _baseContent = _text.text;
          _tags = null;
          Navigator.pop(context, true);
        }
    }
  }

  /// Asks for images (camera or gallery on Android, files elsewhere) and
  /// attaches them.
  Future<void> _pickImages() async {
    final picked = <NewFile>[];
    if (Device.isAndroid) {
      final source = await showModalBottomSheet<Object>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('From gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.content_paste),
                title: const Text('Paste from clipboard'),
                onTap: () => Navigator.pop(context, 'clipboard'),
              ),
            ],
          ),
        ),
      );
      if (source == null) return;
      if (source == 'clipboard') {
        final files = await Device.clipboardFiles();
        if (files.isEmpty) {
          if (mounted) showError(context, 'No image on the clipboard');
          return;
        }
        await _attachFiles([for (final f in files) (f.$1, Future.value(f.$2))]);
        return;
      }
      if (source is! ImageSource) return;
      final picker = ImagePicker();
      final files = source == ImageSource.camera
          ? [?await picker.pickImage(source: source, maxWidth: 2560, maxHeight: 2560, imageQuality: 85)]
          : await picker.pickMultiImage(maxWidth: 2560, maxHeight: 2560, imageQuality: 85);
      for (final f in files) {
        picked.add((f.name, f.readAsBytes()));
      }
    } else {
      final files = await FilePicker.pickFiles(type: FileType.image);
      for (final f in files) {
        picked.add((f.name, f.readAsBytes()));
      }
    }
    await _attachFiles(picked);
  }

  /// Stores files next to the note and inserts links to them at the cursor;
  /// returns how many it stored.
  Future<int> _attachFiles(List<NewFile> files) async {
    if (files.isEmpty) return 0;
    var stored = 0;
    final state = AppScope.read(context);
    setState(() => _attaching = true);
    try {
      for (final (name, bytes) in files) {
        final res = await state.api.addAttachment(
          AddAttachmentRequest(
            notebookId: widget.notebook.id,
            notePath: _path ?? '',
            folder: _path == null ? widget.folder : '',
            fileName: name,
            data: await bytes,
          ),
          options: state.long,
        );
        _savedSomething = true;
        stored++;
        // The preview shows no cursor, so links go to the end there.
        if (!_text.selection.isValid || _preview) {
          _text.selection = TextSelection.collapsed(offset: _text.text.length);
        }
        // A paragraph of its own, or Markdown shows an image inside the
        // text next to it.
        final before = _text.text.substring(0, _text.selection.start);
        final after = _text.text.substring(_text.selection.end);
        final gap = before.trim().isEmpty || before.endsWith('\n\n') ? '' : (before.endsWith('\n') ? '\n' : '\n\n');
        _text.insert('$gap${res.markdown}\n${after.isEmpty || after.startsWith('\n') ? '' : '\n'}');
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _attaching = false);
    }
    return stored;
  }

  /// Files dropped onto the editor: attached like picked ones, and dropped
  /// images are shown right away in the preview.
  Future<void> _dropFiles(List<NewFile> files) async {
    final stored = await _attachFiles(files);
    final images = files.take(stored).any((f) => isImageName(f.$1));
    if (images && mounted && _type != NoteType.NOTE_TYPE_CHECKLIST) setState(() => _preview = true);
  }

  void _showImagePreview(String target, Offset at) {
    final uri = Uri.tryParse(target);
    if (uri == null || !mounted) return;
    _popup.show(
      context,
      key: 'image $target',
      at: at,
      size: const Size(240, 180),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: NoteImage(notebookId: widget.notebook.id, folder: _folder, uri: uri, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  /// The page behind a web link; for the mouse a moment after it stopped
  /// on the link.
  void _showLinkPreview(String url, Offset at, {bool hover = false}) {
    if (!mounted || !AppScope.read(context).linkPreviews) return;
    showLinkPopup(_popup, context, url, at, delay: hover ? const Duration(milliseconds: 400) : Duration.zero);
  }

  static bool _isTouch(PointerEvent e) => e.kind == PointerDeviceKind.touch || e.kind == PointerDeviceKind.stylus;

  void _onPointerDown(PointerDownEvent e) {
    _hidePopup();
    final keys = HardwareKeyboard.instance;
    _clickLink = null;
    if (e.kind == PointerDeviceKind.mouse && (keys.isControlPressed || keys.isMetaPressed)) {
      final editable = _focus.context?.findAncestorStateOfType<EditableTextState>();
      if (editable != null) _clickLink = _text.linkAt(editable.renderEditable.getPositionForPoint(e.position).offset);
    }
    if (!_isTouch(e)) {
      _lastTouch = null;
      return;
    }
    final last = _lastTouch;
    // A real double tap lands where the first tap did.
    final far =
        last != null &&
        e.timeStamp - last.time < kDoubleTapTimeout * 2 &&
        (e.position - last.position).distance > kTouchSlop;
    _farSecondTap = far ? e.position : null;
    _lastTouch = (position: e.position, time: e.timeStamp);
    if (far) {
      // A double tap selects right away; a long press selects on purpose.
      Timer(kDoubleTapTimeout, () {
        if (_farSecondTap == e.position) _farSecondTap = null;
      });
    }
  }

  void _onPointerUp(PointerUpEvent e) {
    if (_clickLink case final link?) {
      _clickLink = null;
      // After the text field has put the cursor where the click was.
      scheduleMicrotask(() => _followLink(link));
      return;
    }
    final touch = _isTouch(e);
    if (!touch && e.kind != PointerDeviceKind.mouse) return;
    // After the text field has handled the tap or click.
    scheduleMicrotask(() {
      if (touch) _farSecondTap = null;
      _showTappedLink(e.position);
    });
  }

  void _moveCursorTo(Offset global) {
    final editable = _focus.context?.findAncestorStateOfType<EditableTextState>();
    if (editable == null) return;
    final position = editable.renderEditable.getPositionForPoint(global);
    _text.selection = TextSelection.collapsed(offset: position.offset, affinity: position.affinity);
    // The double tap opens the toolbar for the word after selecting it.
    WidgetsBinding.instance.addPostFrameCallback((_) => editable.hideToolbar());
  }

  /// Tapping or clicking into an image link shows the image, into a web
  /// link a preview of the page; phones have no hover.
  void _showTappedLink(Offset at) {
    final sel = _text.selection;
    final editable = _focus.context?.findAncestorStateOfType<EditableTextState>();
    if (!mounted || _preview || editable == null || (sel.isValid && !sel.isCollapsed)) return;
    final offset = editable.renderEditable.getPositionForPoint(at).offset;
    if (_text.imageLinkAt(offset) case final image?) {
      _showImagePreview(image, at);
      _tappedLink = image;
    } else if (_text.linkAt(offset) case final link? when isWebLink(link)) {
      _showLinkPreview(link, at);
      _tappedLink = link;
    }
  }

  /// The image or the page behind the link at [offset] in the text.
  String? _linkTargetAt(int offset) => _text.imageLinkAt(offset) ?? _text.linkAt(offset);

  void _hidePopup() {
    _popup.hide();
    _tappedLink = null;
  }

  Future<void> _insertNoteLink() async {
    final note = await pickNote(context);
    if (note == null) return;
    _text.insert('[[${p.posix.basenameWithoutExtension(note.path)}]]');
  }

  /// Follows a link in the preview: to an existing note, or offers to
  /// create it.
  Future<void> _openLink(String target) async {
    final state = AppScope.read(context);
    // [[Note#Heading]] opens the note.
    if (target.contains('#') && !target.startsWith('#')) target = target.substring(0, target.indexOf('#'));
    final from = _path ?? p.posix.join(_folder, 'new.md');
    try {
      final res = await state.api.resolveLink(
        ResolveLinkRequest(notebookId: widget.notebook.id, fromPath: from, target: target),
      );
      if (!mounted) return;
      if (res.path.isNotEmpty) {
        await _openOther(path: res.path);
        return;
      }
      final name = p.posix.basenameWithoutExtension(Uri.decodeComponent(target));
      final create = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('No note “$name”'),
          content: const Text('Create it?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Create')),
          ],
        ),
      );
      if (create == true) await _openOther(newTitle: name);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _openOther({String? path, String? newTitle}) async {
    if (!await _save() || !mounted) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          notebook: widget.notebook,
          path: path,
          folder: _folder,
          initialText: newTitle == null ? '' : '# $newTitle\n\n',
        ),
      ),
    );
    if (changed == true) {
      _savedSomething = true;
      unawaited(_loadBacklinks());
    }
  }

  /// Wide enough for the preview beside the text.
  bool get _wide => MediaQuery.sizeOf(context).width >= 900;

  /// The note's front matter as last saved, for the preview.
  String? get _frontMatter => _note == null ? null : splitFrontMatter(_note!.raw).$1;

  String get _title {
    if (_note != null) return _note!.summary.title;
    if (_type == NoteType.NOTE_TYPE_JOURNAL) return formatDateTime(DateTime.now());
    if (_type == NoteType.NOTE_TYPE_CHECKLIST) return 'New checklist';
    return _path == null ? 'New note' : p.posix.basename(_path!);
  }

  @override
  Widget build(BuildContext context) {
    final checklist = _type == NoteType.NOTE_TYPE_CHECKLIST && !_raw;
    if (_popup.key != null && (_preview || checklist)) {
      // The text with the link is gone; its exit event will not come.
      WidgetsBinding.instance.addPostFrameCallback((_) => _hidePopup());
    }
    final pinned = _note?.summary.pinned ?? false;
    final theme = Theme.of(context);
    final background = noteColor(context, _note?.summary.color ?? '');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_zen) {
          _setZen(false);
        } else if (_finding) {
          _closeFind();
        } else {
          _close();
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _save(),
          const SingleActivator(LogicalKeyboardKey.keyB, control: true): () => _text.wrap('**'),
          const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _text.wrap('*'),
          const SingleActivator(LogicalKeyboardKey.keyE, control: true): () => setState(() => _preview = !_preview),
          const SingleActivator(LogicalKeyboardKey.keyK, control: true): _insertNoteLink,
          const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
            if (!checklist && !_loading && _error == null) _openFind();
          },
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_finding) {
              _closeFind();
            } else if (_zen) {
              _setZen(false);
            }
          },
        },
        child: Scaffold(
          backgroundColor: background,
          appBar: _zen
              ? null
              : AppBar(
                  backgroundColor: background,
                  leading: BackButton(onPressed: _close),
                  title: GestureDetector(
                    onTap: _path == null ? null : () => _menu('rename'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        if (_path != null)
                          Text(
                            p.posix.basename(_path!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  actions: [
                    IconButton(
                      tooltip: pinned ? 'Unpin' : 'Pin to top',
                      icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
                      isSelected: pinned,
                      onPressed: _loading || _error != null ? null : () => _menu('pin'),
                    ),
                    if (!checklist && _wide)
                      IconButton(
                        tooltip: AppScope.of(context).splitView ? 'Hide the preview beside' : 'Preview beside',
                        icon: Icon(
                          AppScope.of(context).splitView ? Icons.vertical_split : Icons.vertical_split_outlined,
                        ),
                        onPressed: _loading || _error != null
                            ? null
                            : () {
                                final state = AppScope.read(context);
                                state.setSplitView(!state.splitView);
                                setState(() => _preview = false);
                              },
                      ),
                    if (!checklist)
                      IconButton(
                        tooltip: _preview ? 'Edit' : 'Preview',
                        icon: Icon(_preview ? Icons.edit_outlined : Icons.visibility_outlined),
                        onPressed: _loading || _error != null ? null : () => setState(() => _preview = !_preview),
                      ),
                    if (!_raw)
                      IconButton(
                        tooltip: 'Tags',
                        icon: Badge(
                          isLabelVisible: _tags != null,
                          smallSize: 6,
                          child: const Icon(Icons.label_outline),
                        ),
                        onPressed: _loading || _error != null ? null : _editTags,
                      ),
                    PopupMenuButton<String>(
                      onSelected: _menu,
                      itemBuilder: (_) => [
                        if (!checklist) const PopupMenuItem(value: 'find', child: Text('Find in note')),
                        if (!checklist) const PopupMenuItem(value: 'outline', child: Text('Outline')),
                        if (!checklist) const PopupMenuItem(value: 'zen', child: Text('Zen mode')),
                        const PopupMenuItem(value: 'share', child: Text('Share')),
                        const PopupMenuItem(value: 'export', child: Text('Export or print')),
                        PopupMenuItem(value: 'pin', child: Text(pinned ? 'Unpin' : 'Pin to top')),
                        if (!_raw) const PopupMenuItem(value: 'tag', child: Text('Add tag')),
                        PopupMenuItem(
                          value: 'archive',
                          child: Text(_note?.summary.archived == true ? 'Unarchive' : 'Archive'),
                        ),
                        PopupMenuItem(
                          value: 'color',
                          child: Row(
                            children: [
                              const Expanded(child: Text('Colour')),
                              if (noteColor(context, _note?.summary.color ?? '') case final c?)
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: theme.colorScheme.outline),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        CheckedPopupMenuItem(
                          value: 'checklist',
                          checked: _type == NoteType.NOTE_TYPE_CHECKLIST,
                          child: const Text('Checklist'),
                        ),
                        CheckedPopupMenuItem(value: 'raw', checked: _raw, child: const Text('Edit whole file')),
                        if (_path != null) const PopupMenuItem(value: 'rename', child: Text('Rename file')),
                        if (_path != null) const PopupMenuItem(value: 'move', child: Text('Move to folder')),
                        if (_path != null) const PopupMenuItem(value: 'history', child: Text('History')),
                        if (_note?.webUrl.isNotEmpty == true)
                          PopupMenuItem(value: 'web', child: Text(openOnLabel(context))),
                        if (_path != null && _dirty)
                          const PopupMenuItem(value: 'discard', child: Text('Discard changes')),
                        PopupMenuItem(value: 'delete', child: Text(_path == null ? 'Discard' : 'Delete')),
                      ],
                    ),
                  ],
                  bottom: _attaching
                      ? const PreferredSize(
                          preferredSize: Size.fromHeight(3),
                          child: LinearProgressIndicator(minHeight: 3),
                        )
                      : null,
                ),
          body: FileDropTarget(
            label: 'Add to the note',
            enabled: !_loading && _error == null,
            onDrop: _dropFiles,
            child: _zen
                ? Stack(
                    children: [
                      SafeArea(child: _body(checklist)),
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            tooltip: 'Leave zen mode',
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                            icon: const Icon(Icons.fullscreen_exit),
                            onPressed: () => _setZen(false),
                          ),
                        ),
                      ),
                    ],
                  )
                : _body(checklist),
          ),
        ),
      ),
    );
  }

  Widget _body(bool checklist) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
      );
    }
    final banner = _conflictBanner();
    if (banner != null && !_zen) {
      return Column(
        children: [
          banner,
          Expanded(child: _content(checklist)),
        ],
      );
    }
    return _content(checklist);
  }

  /// Offers to compare when the note has a conflict copy, is one, or still
  /// has conflict markers.
  Widget? _conflictBanner() {
    final note = _note;
    if (note == null || _path == null) return null;
    final String text;
    if (note.conflictOf.isNotEmpty) {
      text = 'This is a conflict copy of ${p.posix.basename(note.conflictOf)}: the version of another device or edit.';
    } else if (note.conflictCopies.isNotEmpty) {
      text = note.conflictCopies.length == 1
          ? 'This note has a conflict copy with another version of it.'
          : 'This note has ${note.conflictCopies.length} conflict copies with other versions of it.';
    } else if (note.summary.conflict) {
      text = 'This note has conflict markers (<<<<<<< … >>>>>>>) where two versions differ.';
    } else {
      return null;
    }
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Icon(Icons.call_split, color: theme.colorScheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
            ),
            TextButton(onPressed: _resolve, child: const Text('Compare')),
          ],
        ),
      ),
    );
  }

  Future<void> _resolve() async {
    if (!await _save() || !mounted) return;
    final resolved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ConflictScreen(path: _path!)),
    );
    if (resolved != true || !mounted) return;
    _savedSomething = true;
    // A copy that was opened is gone now; the note has the result.
    await _reloadIfChanged(always: true);
  }

  /// The preview of [text]; [beside] the text, without the front matter,
  /// which is above the text then.
  Widget _previewOf(String text, {bool beside = false}) => NotePreview(
    markdownKey: _markdownKey,
    notebookId: widget.notebook.id,
    folder: _folder,
    text: text,
    frontMatter: _raw || beside ? null : _frontMatter,
    backlinks: _backlinks,
    onOpenLink: _openLink,
    onOpenNote: (n) => _openOther(path: n.path),
    onToggleCheckbox: (i) => setState(() => _text.toggleCheckbox(i)),
  );

  /// The front matter above the text, which leaves it out.
  Widget? _frontMatterPanel() {
    final front = _raw || _zen ? null : _frontMatter;
    if (front == null) return null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: FrontMatterTable(
        yaml: front,
        onEdit: _toggleRaw,
        valueBuilder: _frontMatterValue,
        maxHeight: MediaQuery.sizeOf(context).height / 4,
      ),
    );
  }

  /// The front matter entries the editor can change in place: pinned and
  /// archived as switches, the colour and type as pickers, and the tags
  /// as chips to remove and add.
  Widget? _frontMatterValue(FrontMatterEntry e) {
    final summary = _note?.summary;
    if (summary == null) return null;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    Widget toggle(bool value, VoidCallback onChanged) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        height: 22,
        child: FittedBox(
          child: Switch(value: value, onChanged: (_) => onChanged()),
        ),
      ),
    );
    Widget dropDown(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Icon(Icons.arrow_drop_down, size: 18, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
    switch (e.key) {
      case 'pinned':
        return toggle(summary.pinned, () => _menu('pin'));
      case 'archived':
        return toggle(summary.archived, () => _menu('archive'));
      case 'color':
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: 'Change the colour',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _menu('color'),
              child: dropDown(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      decoration: BoxDecoration(
                        color: noteColor(context, summary.color) ?? theme.colorScheme.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.colorScheme.outline),
                      ),
                    ),
                    Text(colorLabel(summary.color), style: style),
                  ],
                ),
              ),
            ),
          ),
        );
      case 'type' || 'editorType':
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: PopupMenuButton<NoteType>(
            tooltip: 'Change the type',
            initialValue: _type,
            onSelected: (t) => _updateMeta(type: t),
            itemBuilder: (_) => [for (final (t, label) in _types) PopupMenuItem(value: t, child: Text(label))],
            child: dropDown(Text(_typeLabel(_type), style: style)),
          ),
        );
    }
    // The tags: the entry that has the note's front matter tags.
    final tags = _tagsOf(e);
    final current = _note!.frontMatterTags;
    if (current.isEmpty || !listEquals(tags, current) || _tags != null) return null;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in current) FrontMatterChip(label: t, onDeleted: () => _setTags([...current]..remove(t))),
        FrontMatterChip(label: '', icon: Icons.add, tooltip: 'Add tag', onTap: _addTag),
      ],
    );
  }

  static const _types = [
    (NoteType.NOTE_TYPE_MARKDOWN, 'Note'),
    (NoteType.NOTE_TYPE_CHECKLIST, 'Checklist'),
    (NoteType.NOTE_TYPE_JOURNAL, 'Journal'),
  ];

  static String _typeLabel(NoteType t) => _types.firstWhere((e) => e.$1 == t, orElse: () => _types.first).$2;

  /// An entry's values as tags: its list, or its value split at commas
  /// and spaces, without #.
  static List<String> _tagsOf(FrontMatterEntry e) => [
    for (final t in e.items.isNotEmpty ? e.items : e.value.split(RegExp(r'[\s,]+')))
      if (t.trim().replaceFirst('#', '') case final tag when tag.isNotEmpty) tag,
  ];

  Widget _content(bool checklist) {
    if (checklist) {
      final panel = _frontMatterPanel();
      final list = ChecklistEditor(controller: _text, listMarker: _listMarker);
      return panel == null
          ? list
          : Column(
              children: [
                panel,
                Expanded(child: list),
              ],
            );
    }
    if (_preview) {
      return GestureDetector(onDoubleTap: () => setState(() => _preview = false), child: _previewOf(_text.text));
    }
    final theme = Theme.of(context);
    final android = Device.isAndroid;
    Widget field = Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          undoController: _undo,
          scrollController: _textScroll,
          expands: true,
          maxLines: null,
          minLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          textAlignVertical: TextAlignVertical.top,
          style: theme.textTheme.bodyLarge,
          inputFormatters: [if (_settings.alignTables) TextInputFormatter.withFunction(keepTableAligned)],
          // Images the keyboard inserts, like screenshots from its
          // clipboard.
          contentInsertionConfiguration: android
              ? ContentInsertionConfiguration(
                  onContentInserted: (c) {
                    final data = c.data;
                    if (data == null) return;
                    final ext = c.mimeType.split('/').last.replaceAll('jpeg', 'jpg');
                    _attachFiles([('inserted.$ext', Future.value(data))]);
                  },
                )
              : null,
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            hintText: _path != null
                ? null
                : _type == NoteType.NOTE_TYPE_JOURNAL
                ? 'What happened today?'
                : '# Title\n\nWrite here…',
          ),
        ),
      ),
    );
    final textField = field;
    field = LayoutBuilder(
      builder: (context, constraints) {
        // Within the padding, less the room for the cursor at the end.
        _text.wrapWidth = constraints.maxWidth - 32 - 3;
        return Stack(
          children: [
            Positioned.fill(child: textField),
            Positioned.fill(
              child: WideTables(
                controller: _text,
                focus: _focus,
                scroll: _textScroll,
                background: noteColor(context, _note?.summary.color ?? '') ?? theme.scaffoldBackgroundColor,
              ),
            ),
          ],
        );
      },
    );
    if (_zen) {
      // Lines of a readable length on wide screens.
      field = Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: field),
      );
    }
    final editor = Column(
      children: [
        if (_finding && !_zen) _findBar(theme),
        ?_frontMatterPanel(),
        Expanded(child: field),
        if (!_zen && AppScope.of(context).linkPreviews && MediaQuery.viewInsetsOf(context).bottom == 0)
          LinkPreviewStrip(controller: _text),
        // Taps on these bars and the toolbar keep the text focused.
        if (_tagSuggestions.isNotEmpty || (_cursorLink != null && !_zen))
          TextFieldTapRegion(
            child: Material(
              color: theme.colorScheme.surfaceContainerLow,
              child: SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      if (_cursorLink case final link? when !_zen)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: const Icon(Icons.open_in_new, size: 16),
                            label: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: Text('Open ${_linkLabel(link)}', overflow: TextOverflow.ellipsis),
                            ),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _followLink(link),
                          ),
                        ),
                      for (final t in _tagSuggestions)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: const Icon(Icons.tag, size: 16),
                            label: Text(t),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _completeTag(t),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_inTable && !_zen) TextFieldTapRegion(child: _TableBar(controller: _text)),
        if (!_zen)
          TextFieldTapRegion(
            child: _Toolbar(
              controller: _text,
              undo: _undo,
              listMarker: _listMarker,
              onImage: _pickImages,
              onNoteLink: _insertNoteLink,
            ),
          ),
      ],
    );
    if (_zen || !_wide || !AppScope.of(context).splitView) return editor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: editor),
        const VerticalDivider(width: 1),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _previewText,
            builder: (context, text, _) => _previewOf(text, beside: true),
          ),
        ),
      ],
    );
  }

  /// A link as the chip that opens it says it.
  static String _linkLabel(String href) {
    if (href.startsWith('wiki:')) return Uri.decodeComponent(href.substring(5));
    if (href.startsWith('#')) return Uri.decodeComponent(href.substring(1));
    return href.replaceFirst(RegExp(r'^https?://(www\.)?'), '');
  }

  Widget _findBar(ThemeData theme) {
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _find,
                focusNode: _findFocus,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(hintText: 'Find in note', border: InputBorder.none),
                onChanged: (_) => _updateMatches(),
                onSubmitted: (_) {
                  _stepMatch(1);
                  _findFocus.requestFocus();
                },
              ),
            ),
            Text(
              _matches.isEmpty ? (_find.text.isEmpty ? '' : 'No matches') : '${_match + 1} of ${_matches.length}',
              style: theme.textTheme.bodySmall,
            ),
            IconButton(
              tooltip: 'Previous',
              icon: const Icon(Icons.keyboard_arrow_up),
              onPressed: _matches.isEmpty ? null : () => _stepMatch(-1),
            ),
            IconButton(
              tooltip: 'Next',
              icon: const Icon(Icons.keyboard_arrow_down),
              onPressed: _matches.isEmpty ? null : () => _stepMatch(1),
            ),
            IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: _closeFind),
          ],
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.undo,
    required this.listMarker,
    required this.onImage,
    required this.onNoteLink,
  });

  final MarkdownController controller;
  final UndoHistoryController undo;

  /// "-", "*" or "+".
  final String listMarker;
  final VoidCallback onImage, onNoteLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget button(IconData icon, String tip, VoidCallback onPressed) =>
        IconButton(icon: Icon(icon), tooltip: tip, onPressed: onPressed, visualDensity: VisualDensity.compact);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ValueListenableBuilder<UndoHistoryValue>(
                valueListenable: undo,
                builder: (context, value, _) => Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.undo),
                      tooltip: 'Undo',
                      visualDensity: VisualDensity.compact,
                      onPressed: value.canUndo ? undo.undo : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.redo),
                      tooltip: 'Redo',
                      visualDensity: VisualDensity.compact,
                      onPressed: value.canRedo ? undo.redo : null,
                    ),
                  ],
                ),
              ),
              button(Icons.title, 'Heading (again for smaller)', controller.cycleHeading),
              button(Icons.format_bold, 'Bold', () => controller.wrap('**')),
              button(Icons.format_italic, 'Italic', () => controller.wrap('*')),
              button(Icons.format_strikethrough, 'Strikethrough', () => controller.wrap('~~')),
              button(Icons.check_box_outlined, 'Checkbox', () => controller.toggleLinePrefix('$listMarker [ ] ')),
              button(Icons.format_list_bulleted, 'List', () => controller.toggleLinePrefix('$listMarker ')),
              button(Icons.format_list_numbered, 'Numbered list', () => controller.toggleLinePrefix('1. ')),
              button(Icons.format_indent_increase, 'Indent list item (Tab)', () => controller.indentList()),
              button(
                Icons.format_indent_decrease,
                'Outdent list item (Shift+Tab)',
                () => controller.indentList(out: true),
              ),
              button(Icons.image_outlined, 'Image', onImage),
              button(Icons.note_alt_outlined, 'Link to note', onNoteLink),
              button(Icons.link, 'Link', () => controller.wrap('[', '](https://)')),
              button(Icons.format_quote, 'Quote', () => controller.toggleLinePrefix('> ')),
              button(Icons.code, 'Code', () => controller.wrap('`')),
              button(Icons.data_object, 'Code block', controller.codeBlock),
              button(Icons.table_chart_outlined, 'Table', controller.insertTable),
              button(Icons.horizontal_rule, 'Horizontal line', () => controller.insertBlock('---')),
              button(Icons.toc, 'Table of contents', () => controller.insertBlock('[TOC]')),
              button(Icons.tag, 'Tag', () => controller.wrap('#', '')),
            ],
          ),
        ),
      ),
    );
  }
}

/// What to do with the table the cursor is in.
class _TableBar extends StatelessWidget {
  const _TableBar({required this.controller});

  final MarkdownController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: controller, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final theme = Theme.of(context);
    final table = controller.table;
    final align = table == null ? ColumnAlign.none : table.aligns[table.column];
    Widget button(IconData icon, String label, void Function(MarkdownTable t) edit) => TextButton.icon(
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      onPressed: () => controller.editTable(edit),
    );
    // The menus' items count as part of the text, which keeps the focus
    // (and on phones the keyboard); moving keeps the menu open, to move
    // on.
    Widget item(IconData icon, String label, void Function(MarkdownTable t) edit, {bool keepOpen = false}) =>
        TextFieldTapRegion(
          child: MenuItemButton(
            leadingIcon: Icon(icon, size: 18),
            requestFocusOnHover: false,
            closeOnActivate: !keepOpen,
            onPressed: () => controller.editTable(edit),
            child: Text(label),
          ),
        );
    Widget menu(IconData icon, String label, List<Widget> items) => MenuAnchor(
      menuChildren: items,
      builder: (context, menu, _) => TextButton.icon(
        icon: Icon(icon, size: 18),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(label), const Icon(Icons.arrow_drop_down, size: 18)],
        ),
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            button(Icons.keyboard_tab, 'Next cell', (t) => t.step()),
            menu(Icons.table_rows_outlined, 'Row', [
              item(Icons.align_vertical_top, 'Add above', (t) => t.insertRow(above: true)),
              item(Icons.align_vertical_bottom, 'Add below', (t) => t.insertRow()),
              item(Icons.arrow_upward, 'Move up', (t) => t.moveRow(up: true), keepOpen: true),
              item(Icons.arrow_downward, 'Move down', (t) => t.moveRow(), keepOpen: true),
              item(Icons.delete_outline, 'Delete', (t) => t.deleteRow()),
            ]),
            menu(Icons.view_column_outlined, 'Column', [
              item(Icons.north, 'Sort ascending', (t) => t.sort()),
              item(Icons.south, 'Sort descending', (t) => t.sort(descending: true)),
              item(Icons.align_horizontal_left, 'Add left', (t) => t.insertColumn(left: true)),
              item(Icons.align_horizontal_right, 'Add right', (t) => t.insertColumn()),
              item(Icons.arrow_back, 'Move left', (t) => t.moveColumn(left: true), keepOpen: true),
              item(Icons.arrow_forward, 'Move right', (t) => t.moveColumn(), keepOpen: true),
              item(Icons.delete_outline, 'Delete', (t) => t.deleteColumn()),
            ]),
            button(
              switch (align) {
                ColumnAlign.left => Icons.format_align_left,
                ColumnAlign.center => Icons.format_align_center,
                ColumnAlign.right => Icons.format_align_right,
                ColumnAlign.none => Icons.format_align_justify,
              },
              'Align',
              (t) => t.cycleAlign(),
            ),
            button(Icons.auto_fix_high, 'Line up', (_) {}),
          ],
        ),
      ),
    );
  }
}
