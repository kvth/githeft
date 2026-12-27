import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/code_highlight.dart' show monoFont, monoFallback;
import '../state.dart';
import '../widgets/code_editing.dart';
import '../widgets/file_view.dart';
import '../widgets/line_numbers.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_actions.dart';
import '../widgets/notebook_files.dart' show FileMenuButton;
import '../widgets/paragraph_clicks.dart';

/// A text file that is no note, like code, data or a log, as plain text
/// to edit: coloured in its language, Tab indenting as .editorconfig or
/// the file itself does, lines keeping their indentation, find, and CSV or
/// TSV also as a table. It saves like a note: on leaving, when the app goes
/// to the background and with Ctrl+S, merging edits a sync made meanwhile.
class TextFileScreen extends StatefulWidget {
  const TextFileScreen({
    super.key,
    required this.notebookId,
    required this.path,
    required this.file,
    required this.content,
  });

  final String notebookId;
  final String path;

  /// The file as read, with its revision and .editorconfig settings.
  final GetFileResponse file;
  final TextContent content;

  @override
  State<TextFileScreen> createState() => _TextFileScreenState();
}

class _TextFileScreenState extends State<TextFileScreen> with WidgetsBindingObserver {
  late final String? _language = languageOf(widget.path);
  late final CodeEditingController _text = CodeEditingController(text: widget.content.text, language: _language);
  final _undo = UndoHistoryController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _find = TextEditingController();
  final _findFocus = FocusNode();

  /// The text as last saved or read, and the file's revision then.
  late String _saved = widget.content.text;
  late String _revision = widget.file.revision;
  late final String _indent = indentUnit(widget.content.text, widget.file.editor, language: _language);

  bool _saving = false;
  bool _savedSomething = false;
  bool _deleted = false;
  bool _finding = false;
  List<TextRange> _matches = const [];
  int _match = -1;

  /// CSV and TSV files open as a table.
  late bool _table = _isTable;

  bool get _isTable => fileKindOf(widget.path) == FileKind.table;
  bool get _dirty => _text.text != _saved;
  String get _name => p.posix.basename(widget.path);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.onKeyEvent = _onKey;
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _text.dispose();
    _undo.dispose();
    _focus.dispose();
    _scroll.dispose();
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) unawaited(_save());
  }

  String? _lastText;

  void _changed() {
    if (_text.text == _lastText) return;
    _lastText = _text.text;
    setState(() {});
    if (_finding) _updateMatches(keep: true);
  }

  /// Tab and Shift+Tab indent and outdent instead of moving the focus.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || event.logicalKey != LogicalKeyboardKey.tab) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) return KeyEventResult.ignored;
    _indentLines(out: keys.isShiftPressed);
    return KeyEventResult.handled;
  }

  void _indentLines({bool out = false}) {
    _text.value = indentLines(_text.value, _indent, out: out);
  }

  /// Saves if anything changed. Returns false when saving failed.
  Future<bool> _save() async {
    if (!_dirty || _saving || _deleted) return true;
    final tidied = tidyText(_text.text, widget.file.editor);
    if (tidied != _text.text) {
      final sel = _text.selection;
      _text.value = TextEditingValue(
        text: tidied,
        selection: sel.isValid && sel.end <= tidied.length ? sel : TextSelection.collapsed(offset: tidied.length),
      );
    }
    if (!_dirty) return true;
    final state = AppScope.read(context);
    final text = _text.text;
    setState(() => _saving = true);
    try {
      final res = await state.api.saveFile(
        SaveFileRequest(
          notebookId: widget.notebookId,
          path: widget.path,
          text: widget.content.encode(text),
          baseRevision: _revision,
          baseText: widget.content.encode(_saved),
        ),
      );
      _savedSomething = true;
      _revision = res.revision;
      final saved = widget.content.decodeText(res.text);
      // Typing may have gone on meanwhile; only take the saved text (merged
      // with a sync) if it did not.
      if (_text.text == text && saved != text) {
        final sel = _text.selection;
        _text.value = TextEditingValue(
          text: saved,
          selection: sel.isValid && sel.end <= saved.length ? sel : TextSelection.collapsed(offset: saved.length),
        );
      }
      _saved = saved;
      state.changed();
      if (mounted && res.conflictCopy.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('The file changed elsewhere in the same place. The other version is in ${res.conflictCopy}.'),
          ),
        );
      }
      return true;
    } catch (e) {
      if (mounted) showError(context, e);
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _close() async {
    if (await _save() && mounted) Navigator.pop(context, _savedSomething);
  }

  /// The file as stored after saving, for opening it elsewhere.
  Future<Uint8List?> _data() async {
    if (!await _save()) return null;
    return Uint8List.fromList(utf8.encode(widget.content.encode(_text.text)));
  }

  void _openFind() {
    final sel = _text.selection;
    if (sel.isValid && !sel.isCollapsed && !sel.textInside(_text.text).contains('\n')) {
      _find.text = sel.textInside(_text.text);
    }
    _find.selection = TextSelection(baseOffset: 0, extentOffset: _find.text.length);
    setState(() {
      _finding = true;
      _table = false;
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
    _text.mark(const [], -1);
    if (match != null) _text.selection = TextSelection(baseOffset: match.start, extentOffset: match.end);
    _focus.requestFocus();
  }

  /// Finds the search in the text; the current match becomes the first
  /// one after the cursor, or with [keep] stays where it was.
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
    _text.mark(matches, index);
    if (!keep) _revealMatch();
  }

  void _stepMatch(int by) {
    if (_matches.isEmpty) return;
    setState(() => _match = (_match + by) % _matches.length);
    _text.mark(_matches, _match);
    _revealMatch();
  }

  void _revealMatch() {
    if (_match < 0) return;
    final offset = _matches[_match].start;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.context?.findAncestorStateOfType<EditableTextState>()?.bringIntoView(TextPosition(offset: offset));
    });
  }

  void _discard() {
    _text.value = TextEditingValue(text: _saved, selection: const TextSelection.collapsed(offset: 0));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);
    final mono = app.codeStyle(
      theme.textTheme.bodyMedium!.copyWith(fontFamily: monoFont, fontFamilyFallback: monoFallback),
    );
    final numberStyle = mono.copyWith(height: 1, color: theme.colorScheme.onSurfaceVariant);
    final numbers = app.lineNumbers
        ? LineNumbers.widthFor('\n'.allMatches(_text.text).length + 1, numberStyle, MediaQuery.textScalerOf(context))
        : 0.0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_finding) {
          _closeFind();
        } else {
          _close();
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _save(),
          const SingleActivator(LogicalKeyboardKey.keyF, control: true): _openFind,
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_finding) _closeFind();
          },
        },
        // Takes Ctrl+S and Ctrl+F before the text has the focus.
        child: Focus(
          autofocus: true,
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    _saving
                        ? 'Saving…'
                        : _dirty
                        ? 'Edited'
                        : p.posix.dirname(widget.path) == '.'
                        ? 'Text file'
                        : p.posix.dirname(widget.path),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              actions: [
                if (_isTable)
                  IconButton(
                    tooltip: _table ? 'Edit as text' : 'Show as table',
                    icon: Icon(_table ? Icons.edit_note : Icons.table_chart_outlined),
                    onPressed: () => setState(() => _table = !_table),
                  ),
                if (!_table) IconButton(tooltip: 'Find (Ctrl+F)', icon: const Icon(Icons.search), onPressed: _openFind),
                FileMenuButton(
                  notebookId: widget.notebookId,
                  path: widget.path,
                  mimeType: widget.file.mimeType.isEmpty ? 'text/plain' : widget.file.mimeType,
                  data: _data,
                  items: [
                    PopupMenuItem(value: 'save', enabled: _dirty, child: const MenuEntry(Icons.save_alt, 'Save now')),
                    PopupMenuItem(
                      value: 'discard',
                      enabled: _dirty,
                      child: const MenuEntry(Icons.undo, 'Discard changes'),
                    ),
                  ],
                  onSelected: (v) {
                    if (v == 'save') _save();
                    if (v == 'discard') _discard();
                  },
                  onDeleted: () {
                    _deleted = true;
                    Navigator.pop(context, true);
                  },
                ),
              ],
            ),
            body: Column(
              children: [
                if (_finding) _findBar(theme),
                Expanded(
                  child: _table
                      ? CsvTableView(text: _text.text, tabs: p.extension(widget.path).toLowerCase() == '.tsv')
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: ParagraphClicks(
                                controller: _text,
                                child: TextField(
                                  controller: _text,
                                  focusNode: _focus,
                                  undoController: _undo,
                                  scrollController: _scroll,
                                  expands: true,
                                  maxLines: null,
                                  minLines: null,
                                  keyboardType: TextInputType.multiline,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  smartDashesType: SmartDashesType.disabled,
                                  smartQuotesType: SmartQuotesType.disabled,
                                  inputFormatters: [AutoIndentFormatter()],
                                  textAlignVertical: TextAlignVertical.top,
                                  style: mono,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.fromLTRB(16 + numbers, 12, 16, 24),
                                  ),
                                ),
                              ),
                            ),
                            if (app.lineNumbers)
                              Positioned.fill(
                                child: LineNumbers(
                                  controller: _text,
                                  focus: _focus,
                                  scroll: _scroll,
                                  style: numberStyle,
                                  right: 12,
                                ),
                              ),
                          ],
                        ),
                ),
                if (!_table) _toolbar(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toolbar(ThemeData theme) {
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              tooltip: 'Indent (Tab)',
              icon: const Icon(Icons.format_indent_increase),
              onPressed: () => _indentLines(),
            ),
            IconButton(
              tooltip: 'Outdent (Shift+Tab)',
              icon: const Icon(Icons.format_indent_decrease),
              onPressed: () => _indentLines(out: true),
            ),
            const Spacer(),
            ValueListenableBuilder<UndoHistoryValue>(
              valueListenable: _undo,
              builder: (context, value, _) => Row(
                children: [
                  IconButton(
                    tooltip: 'Undo (Ctrl+Z)',
                    icon: const Icon(Icons.undo),
                    onPressed: value.canUndo ? _undo.undo : null,
                  ),
                  IconButton(
                    tooltip: 'Redo (Ctrl+Shift+Z)',
                    icon: const Icon(Icons.redo),
                    onPressed: value.canRedo ? _undo.redo : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
                decoration: const InputDecoration(hintText: 'Find in file', border: InputBorder.none),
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
