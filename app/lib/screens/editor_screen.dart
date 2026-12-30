import 'dart:async';
import 'dart:math';
import 'dart:ui' show BoxHeightStyle;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:grpc/grpc_or_grpcweb.dart' show GrpcError, StatusCode;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/folding.dart' show FoldKind;
import '../markdown/formatting.dart';
import '../markdown/note_markdown.dart';
import '../markdown/syntax.dart' show FrontMatterEntry, splitFrontMatter;
import '../markdown/table_editing.dart' show ColumnAlign, MarkdownTable, keepTableAligned, lineUpTableAt;
import '../markdown/word_count.dart';
import '../platform/platform.dart';
import '../state.dart';
import '../widgets/audio_player.dart' show formatAudioTime;
import '../widgets/checklist_editor.dart';
import '../widgets/code_languages.dart';
import '../widgets/document_map.dart';
import '../widgets/file_drop.dart';
import '../widgets/fold_gutter.dart';
import '../widgets/line_numbers.dart';
import '../widgets/link_completion.dart';
import '../widgets/inline_images.dart';
import '../widgets/link_preview.dart';
import '../widgets/menu_entry.dart';
import '../widgets/wide_tables.dart';
import '../widgets/markdown_controller.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_colors.dart';
import '../widgets/note_export.dart';
import '../widgets/note_picker.dart';
import '../widgets/note_preview.dart';
import '../widgets/reminder_dialog.dart';
import '../widgets/note_views.dart' show formatDateTime;
import '../widgets/notebook_files.dart' show showNotebookFile;
import '../widgets/pointer_popup.dart';
import '../widgets/paragraph_clicks.dart';
import '../widgets/tag_picker.dart';
import '../widgets/voice_recorder.dart';
import 'blame_screen.dart';
import 'conflict_screen.dart';
import 'graph_screen.dart';
import 'history_screen.dart';

/// Edits notes: the ones it opens with and the ones opened from them, each
/// in a tab, and where there is room two side by side. Returns whether it
/// saved anything.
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
    this.others = const [],
    this.recordVoice = false,
    this.select,
  });

  /// The note it opens with, as for [NoteEditor].
  final Notebook notebook;
  final String? path;
  final String folder;
  final List<String> tags;
  final NoteType type;
  final String initialText;
  final List<NewFile> initialFiles;
  final bool raw;

  /// More notes to open, in tabs after the first.
  final List<String> others;

  /// The new note starts with recording a voice note into it.
  final bool recordVoice;

  /// What to select in the note once it shows, as for [NoteEditor].
  final TextSpot? select;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

/// A note open in the [EditorScreen], with what it was opened with.
class _Pane {
  _Pane({
    this.path,
    this.folder = '',
    this.tags = const [],
    this.type = NoteType.NOTE_TYPE_MARKDOWN,
    this.initialText = '',
    this.initialFiles = const [],
    this.raw = false,
    this.recordVoice = false,
    this.select,
  });

  final String? path;
  final String folder;
  final List<String> tags;
  final NoteType type;
  final String initialText;
  final List<NewFile> initialFiles;
  final bool raw;
  final bool recordVoice;
  final TextSpot? select;

  final key = GlobalKey<NoteEditorState>();
  NoteEditorState? get editor => key.currentState;

  /// The note's title as its editor shows it, for its tab.
  String title = '';

  /// Its tab, to scroll to.
  final tabKey = GlobalKey();

  /// The note it edits now, which may be saved meanwhile.
  String? get openPath => editor?.path ?? path;

  String get tabTitle => title.isNotEmpty
      ? title
      : path == null
      ? 'New note'
      : p.posix.basename(path!);
}

class _EditorScreenState extends State<EditorScreen> {
  late final _panes = [
    _Pane(
      path: widget.path,
      folder: widget.folder,
      tags: widget.tags,
      type: widget.type,
      initialText: widget.initialText,
      initialFiles: widget.initialFiles,
      raw: widget.raw,
      recordVoice: widget.recordVoice,
      select: widget.select,
    ),
    for (final path in widget.others)
      if (path != widget.path) _Pane(path: path),
  ];

  /// The tab the back button and the shortcuts go to; with two notes on a
  /// narrow screen the one shown, the other one being the reference below
  /// it.
  late _Pane _active = _panes.first;

  /// The two notes side by side, or the note and its reference on a
  /// phone, one of them the active one; null while only that one shows.
  (_Pane, _Pane)? _pair;

  /// The tabs in the order they were last active, the active one last: a
  /// tab closed goes back to the one before.
  late final _history = [_active];

  /// Whether a pane closed meanwhile saved anything.
  bool _changed = false;

  /// The active pane is in zen mode and has the whole screen.
  bool _zen = false;

  /// The first pane's share of the width, when two are side by side.
  late double _split = AppScope.read(context).notesSplit;

  /// Whether the screen is wide enough for two side by side, as last laid
  /// out.
  bool _room = false;

  /// The reference below the note on a narrow screen: open, or only its
  /// header, and its share of the height when open.
  bool _referenceOpen = true;
  double _referenceShare = 0.4;

  /// The narrowest a note gets beside another.
  static const _minPane = 360.0;

  /// The notes on screen: the two, or only the active one.
  List<_Pane> get _visible => switch (_pair) {
    (final a, final b) when !_zen => [a, b],
    _ => [_active],
  };

  /// The note beside or below the active one.
  _Pane? get _partner => switch (_pair) {
    (final a, final b) => a == _active ? b : a,
    null => null,
  };

  /// The two with [other] in place of the one beside [from], which is on
  /// screen.
  (_Pane, _Pane) _besideOf(_Pane from, _Pane other) => switch (_pair) {
    (_, final b) when b == from => (other, from),
    _ => (from, other),
  };

  /// The tab with the note at [path].
  _Pane? _find(String? path) => path == null ? null : _panes.where((p) => p.openPath == path).firstOrNull;

  /// Changes what shows; notes no longer on screen are saved, as when
  /// leaving them.
  void _show(VoidCallback change) {
    final before = _visible;
    setState(() {
      change();
      _history
        ..remove(_active)
        ..add(_active);
    });
    for (final pane in before) {
      if (_panes.contains(pane) && !_visible.contains(pane)) unawaited(pane.editor?.save());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_active.tabKey.currentContext case final tab?) {
        Scrollable.ensureVisible(tab, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
        Scrollable.ensureVisible(tab, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
      }
    });
  }

  /// Makes [pane] the active one, shown in place of [at] (the active one)
  /// if it is not on screen; side by side its text gets the focus, on a
  /// phone that would bring up the keyboard.
  void _activate(_Pane pane, {_Pane? at}) {
    _show(() {
      if (_pair case (final a, final b) when pane != a && pane != b) {
        final slot = at ?? _active;
        _pair = slot == a ? (pane, b) : (a, pane);
      }
      _active = pane;
    });
    if (_room) WidgetsBinding.instance.addPostFrameCallback((_) => pane.editor?.focus());
  }

  /// The other one of the two on screen.
  void _swap() {
    if (_partner case final other?) _activate(other);
  }

  /// The next tab, or with [step] -1 the one before.
  void _cycle(int step) {
    if (_panes.length > 1) _activate(_panes[(_panes.indexOf(_active) + step) % _panes.length]);
  }

  void _close(_Pane pane, bool changed) {
    _changed |= changed;
    if (_panes.length == 1) {
      Navigator.pop(context, _changed);
      return;
    }
    final at = _panes.indexOf(pane);
    final partner = _partner;
    setState(() {
      _panes.remove(pane);
      _history.remove(pane);
      if (_pair case (final a, final b) when pane == a || pane == b) {
        // The other one stays, alone.
        _pair = null;
        _active = pane == _active ? partner! : _active;
      } else if (pane == _active) {
        _active = _history.lastOrNull ?? _panes[min(at, _panes.length - 1)];
      }
    });
    _activate(_active);
  }

  /// Opens a note beside [from], the other one on screen going back to its
  /// tab. A note open already is shown. On a phone the note opened is the
  /// one to edit, and [from] the reference below it.
  Future<void> _openBeside(_Pane from, {String? path, String? newTitle}) async {
    if (_find(path) case final open?) {
      if (open == from) return;
      _show(() {
        _pair = _besideOf(from, open);
        _referenceOpen = true;
      });
      _activate(open);
      return;
    }
    final next = _newPane(from, path: path, newTitle: newTitle);
    _show(() {
      _panes.insert(_panes.indexOf(from) + 1, next);
      _pair = _besideOf(from, next);
      if (!_room) _active = next;
      _referenceOpen = true;
    });
  }

  /// Opens a note in a new tab after [from], in its place on screen. A
  /// note open already is shown.
  void _openTab(_Pane from, {String? path, String? newTitle}) {
    if (_find(path) case final open?) {
      _activate(open, at: from);
      return;
    }
    final next = _newPane(from, path: path, newTitle: newTitle);
    setState(() => _panes.insert(_panes.indexOf(from) + 1, next));
    _activate(next, at: from);
  }

  /// Asks for a note and opens it in a new tab.
  Future<void> _pickTab() async {
    final note = await pickNote(context, title: 'Open in a new tab');
    if (note != null && mounted) _openTab(_active, path: note.path);
  }

  /// Opens a note in place of [pane], which is saved first. A note open
  /// already is shown. With [edit] it is the one to edit on a phone too,
  /// not the reference.
  Future<void> _openInstead(_Pane pane, {String? path, String? newTitle, String? folder, bool edit = false}) async {
    if (_find(path) case final open?) {
      if (!_visible.contains(open)) {
        _show(() {
          if (_pair case (final a, final b)) _pair = a == pane ? (open, b) : (a, open);
          if (_active == pane || (edit && !_room)) _active = open;
          _referenceOpen = true;
        });
      } else if (_room || edit || open == _active) {
        _activate(open);
      } else {
        setState(() => _referenceOpen = true);
      }
      return;
    }
    if (pane.editor case final editor?) {
      if (!await editor.save() || !mounted) return;
      _changed |= editor.savedSomething;
    }
    final at = _panes.indexOf(pane);
    if (at < 0) return;
    final next = _newPane(pane, path: path, newTitle: newTitle, folder: folder);
    _show(() {
      _panes[at] = next;
      _history.remove(pane);
      if (_pair case (final a, final b)) _pair = a == pane ? (next, b) : (a, next);
      if (_active == pane || (edit && !_room)) _active = next;
      _referenceOpen = true;
    });
  }

  _Pane _newPane(_Pane from, {String? path, String? newTitle, String? folder}) => _Pane(
    path: path,
    folder: folder ?? from.editor?.folder ?? '',
    initialText: newTitle == null ? '' : '# $newTitle\n\n',
  );

  /// A pane saved: the others may show what changed, like a new backlink.
  void _saved(_Pane from) {
    for (final pane in _panes) {
      if (pane != from) unawaited(pane.editor?.refresh());
    }
  }

  void _back() {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (!_room && !_zen && _pair != null && _referenceOpen && !keyboard) {
      // The reference first, as a sheet would.
      setState(() => _referenceOpen = false);
    } else {
      _active.editor?.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The keyboard, which the scaffold below takes out of the MediaQuery.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final tabs = _panes.length > 1 && !_zen;
    final visible = _visible;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.backslash, control: true): () => _active.editor?.pickBeside(),
          const SingleActivator(LogicalKeyboardKey.tab, control: true): () => _cycle(1),
          const SingleActivator(LogicalKeyboardKey.tab, control: true, shift: true): () => _cycle(-1),
          const SingleActivator(LogicalKeyboardKey.keyW, control: true): () => _active.editor?.close(),
        },
        // The panes have scaffolds of their own; this one shows the snack
        // bars once, across all.
        child: Scaffold(
          body: Column(
            children: [
              if (tabs)
                _TabStrip(
                  tabs: [
                    for (final p in _panes)
                      (key: p.tabKey, title: p.tabTitle, active: p == _active, shown: visible.contains(p)),
                  ],
                  onSelect: (i) => _activate(_panes[i]),
                  onClose: (i) => _panes[i].editor?.close(),
                  onAdd: _pickTab,
                ),
              Expanded(
                // The scaffold's MediaQuery has no keyboard in it, this
                // context's has: the panes' scaffolds would make room for
                // it a second time.
                child: MediaQuery(
                  data: MediaQuery.of(context).removePadding(removeTop: tabs).removeViewInsets(removeBottom: true),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final room = _room = width >= 2 * _minPane + _SplitHandle.width;
                      Widget pane(_Pane pane, {NoteReference? reference}) {
                        final hidden = !visible.contains(pane);
                        return ExcludeFocus(
                          excluding: hidden,
                          child: TickerMode(
                            enabled: !hidden,
                            child: Listener(
                              onPointerDown: (_) {
                                if (_active != pane && reference == null && !hidden) _show(() => _active = pane);
                              },
                              child: NoteEditor(
                                key: pane.key,
                                notebook: widget.notebook,
                                path: pane.path,
                                folder: pane.folder,
                                tags: pane.tags,
                                type: pane.type,
                                initialText: pane.initialText,
                                initialFiles: pane.initialFiles,
                                recordVoice: pane.recordVoice,
                                select: pane.select,
                                raw: pane.raw,
                                inSplit: _panes.length > 1,
                                reference: reference,
                                onClose: (changed) => _close(pane, changed),
                                onSaved: () => _saved(pane),
                                onTitle: (title) {
                                  if (mounted && title != pane.title) setState(() => pane.title = title);
                                },
                                onOpenBeside: _zen
                                    ? null
                                    : ({path, newTitle}) => _openBeside(pane, path: path, newTitle: newTitle),
                                onOpenInstead: ({path, newTitle}) => _openInstead(pane, path: path, newTitle: newTitle),
                                onOpenTab: ({path, newTitle}) => _openTab(pane, path: path, newTitle: newTitle),
                                onZen: (on) => setState(() => _zen = on),
                              ),
                            ),
                          ),
                        );
                      }

                      // The notes not on screen stay open, their editors
                      // kept as they are.
                      final hidden = [
                        for (final p in _panes)
                          if (!visible.contains(p)) Positioned.fill(child: Offstage(child: pane(p))),
                      ];
                      Widget shown;
                      if (_pair case (final first, final second) when !_zen) {
                        if (!room) {
                          // A phone: the note, and the other one's preview
                          // below it, only its header while typing.
                          final other = _partner!;
                          final height = constraints.maxHeight;
                          final open = _referenceOpen && !keyboard;
                          final tallest = max(_ReferenceHeader.height, height - 160);
                          final double size = open
                              ? (height * _referenceShare).clamp(min(_ReferenceHeader.height + 80, tallest), tallest)
                              : _ReferenceHeader.height;
                          shown = Column(
                            children: [
                              // The reference is at the bottom of the screen,
                              // not the note: no room kept for the system's
                              // navigation bar.
                              Expanded(
                                child: MediaQuery.removePadding(
                                  context: context,
                                  removeBottom: true,
                                  child: pane(_active),
                                ),
                              ),
                              SizedBox(
                                height: size,
                                child: pane(
                                  other,
                                  reference: NoteReference(
                                    open: open,
                                    header: (title) => _ReferenceHeader(
                                      title: title,
                                      open: open,
                                      onToggle: () {
                                        if (keyboard) FocusManager.instance.primaryFocus?.unfocus();
                                        setState(() => _referenceOpen = !open);
                                      },
                                      onDragStart: () {
                                        if (keyboard) FocusManager.instance.primaryFocus?.unfocus();
                                      },
                                      onDrag: (dy) => setState(() {
                                        _referenceOpen = true;
                                        _referenceShare = ((size - dy) / height).clamp(0.0, 1.0);
                                      }),
                                      onDragEnd: () {
                                        // Dragged nearly shut: only the header.
                                        if (size < _ReferenceHeader.height + 60) {
                                          setState(() {
                                            _referenceOpen = false;
                                            _referenceShare = 0.4;
                                          });
                                        }
                                      },
                                      onSwap: _swap,
                                      onClose: () => other.editor?.close(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          final shared = width - _SplitHandle.width;
                          final left = (shared * _split).clamp(_minPane, shared - _minPane);
                          shown = Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(width: left, child: pane(first)),
                              _SplitHandle(
                                onDrag: (dx) => setState(() => _split = ((left + dx) / shared).clamp(0, 1)),
                                onEnd: () => AppScope.read(context).setNotesSplit(_split),
                                onReset: () {
                                  setState(() => _split = 0.5);
                                  AppScope.read(context).setNotesSplit(_split);
                                },
                              ),
                              Expanded(child: pane(second)),
                            ],
                          );
                        }
                      } else {
                        shown = pane(_active);
                      }
                      return Stack(
                        children: [
                          Positioned.fill(child: shown),
                          ...hidden,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The open notes as tabs along the top: a tab tapped shows its note, its
/// cross or a middle click closes it; the plus opens another note.
class _TabStrip extends StatelessWidget {
  const _TabStrip({required this.tabs, required this.onSelect, required this.onClose, required this.onAdd});

  static const height = 40.0;

  /// Each tab: whether its note is the active one, or on screen beside it.
  final List<({Key key, String title, bool active, bool shown})> tabs;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onClose;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainer,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (i, tab) in tabs.indexed)
                      Listener(
                        key: tab.key,
                        onPointerDown: (e) {
                          if (e.buttons == kMiddleMouseButton) onClose(i);
                        },
                        child: Material(
                          color: tab.active ? colors.surface : Colors.transparent,
                          child: InkWell(
                            onTap: () => onSelect(i),
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 220),
                              padding: const EdgeInsets.only(left: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    width: 2,
                                    color: tab.active
                                        ? colors.primary
                                        : tab.shown
                                        ? colors.outline
                                        : Colors.transparent,
                                  ),
                                  right: BorderSide(color: colors.outlineVariant),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      tab.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        color: tab.active || tab.shown ? colors.onSurface : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Close',
                                    iconSize: 16,
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.close),
                                    onPressed: () => onClose(i),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Open a note in a new tab',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add),
                onPressed: onAdd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The header of the reference below a note on a phone: tapped it opens
/// and closes, dragged it gets taller or shorter; its buttons edit the
/// reference instead and close it.
class _ReferenceHeader extends StatelessWidget {
  const _ReferenceHeader({
    required this.title,
    required this.open,
    required this.onToggle,
    required this.onDragStart,
    required this.onDrag,
    required this.onDragEnd,
    required this.onSwap,
    required this.onClose,
  });

  static const height = 48.0;

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onDragStart;
  final ValueChanged<double> onDrag;
  final VoidCallback onDragEnd;
  final VoidCallback onSwap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // The finger's whole way, not from where it became a drag.
      dragStartBehavior: DragStartBehavior.down,
      onTap: onToggle,
      onVerticalDragStart: (_) => onDragStart(),
      onVerticalDragUpdate: (d) => onDrag(d.delta.dy),
      onVerticalDragEnd: (_) => onDragEnd(),
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(open ? Icons.expand_more : Icons.expand_less, color: theme.colorScheme.onSurfaceVariant),
              ),
              Expanded(
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
              ),
              IconButton(tooltip: 'Edit this note instead', icon: const Icon(Icons.swap_vert), onPressed: onSwap),
              IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: onClose),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line between two notes side by side: dragged to share the width
/// differently, double clicked to share it evenly.
class _SplitHandle extends StatelessWidget {
  const _SplitHandle({required this.onDrag, required this.onEnd, required this.onReset});

  static const width = 6.0;

  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
        onHorizontalDragEnd: (_) => onEnd(),
        onDoubleTap: onReset,
        child: ColoredBox(
          color: theme.colorScheme.surface,
          child: VerticalDivider(width: width, thickness: 1, color: theme.colorScheme.outlineVariant),
        ),
      ),
    );
  }
}

/// Edits one note: as Markdown, as a checklist or as a journal entry. The
/// text is saved (and committed) when leaving the editor and when the app
/// goes to the background; the notes list then syncs.
///
/// One pane of an [EditorScreen], which shows two side by side when there
/// is room; it says through the callbacks when it closes and what it opens.
class NoteEditor extends StatefulWidget {
  const NoteEditor({
    super.key,
    required this.notebook,
    this.path,
    this.folder = '',
    this.tags = const [],
    this.type = NoteType.NOTE_TYPE_MARKDOWN,
    this.initialText = '',
    this.initialFiles = const [],
    this.raw = false,
    this.recordVoice = false,
    this.select,
    required this.onClose,
    this.onSaved,
    this.onOpenBeside,
    this.onOpenInstead,
    this.onOpenTab,
    this.onTitle,
    this.onZen,
    this.inSplit = false,
    this.reference,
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

  /// A new note starts with recording a voice note into it.
  final bool recordVoice;

  /// What to select once the note shows: a line of its file and a range in
  /// it, like a broken link.
  final TextSpot? select;

  /// The editor is done, with whether it saved anything.
  final ValueChanged<bool> onClose;

  /// The editor saved something, which may change the other pane's note.
  final VoidCallback? onSaved;

  /// Opens a note in the other pane, or a new one with the title; null
  /// when there is no room for two.
  final void Function({String? path, String? newTitle})? onOpenBeside;

  /// Opens a note, or a new one with the title, in place of this one.
  final void Function({String? path, String? newTitle})? onOpenInstead;

  /// Opens a note, or a new one with the title, in a new tab.
  final void Function({String? path, String? newTitle})? onOpenTab;

  /// The note's title changed, as the app bar shows it.
  final ValueChanged<String>? onTitle;

  /// Zen mode went on or off.
  final ValueChanged<bool>? onZen;

  /// Another note is open too: closing goes back to it.
  final bool inSplit;

  /// Set while the note is the reference below another one on a phone.
  final NoteReference? reference;

  @override
  State<NoteEditor> createState() => NoteEditorState();
}

/// A place in a note's file: the line (from 0) and a range in it.
typedef TextSpot = ({int line, int start, int end});

/// How a note shows as the reference below another one: under the
/// [header], which gets its title, its preview while [open]. Its links open
/// in its place.
class NoteReference {
  const NoteReference({required this.header, required this.open});

  final Widget Function(String title) header;
  final bool open;
}

class NoteEditorState extends State<NoteEditor> with WidgetsBindingObserver {
  /// The room left of the text for the fold arrows, and left of them for
  /// the line numbers when they are on.
  static const _foldGutter = 20.0;
  double _numbersWidth = 0;
  double get _gutter => _foldGutter + _numbersWidth;

  /// How wide [AppState.wrapColumn] characters of text are, for the style
  /// it was measured in.
  (TextStyle, TextScaler, int, double)? _columnWidth;

  final _text = MarkdownController();
  final _focus = FocusNode();
  final _undo = UndoHistoryController();
  TextEditingValue _last = TextEditingValue.empty;

  /// Where the table row the typing changed starts, to line up its table
  /// when the cursor leaves the row.
  int? _editedRow;

  /// Find in note: the search, its matches and the current one.
  bool _finding = false;
  final _find = TextEditingController();
  final _findFocus = FocusNode();
  List<TextRange> _matches = const [];
  int _match = -1;

  /// Only the text, without app bar and toolbar.
  bool _zen = false;

  /// The notebook's tags, to offer when adding one.
  List<String> _allTags = const [];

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

  /// The mouse is over the text, which shows all the fold arrows.
  final _hovering = ValueNotifier(false);

  /// Looks for broken links in the note a moment after typing.
  Timer? _linksTimer;
  int _linksCheck = 0;

  /// The Markdown checks: which run is the latest, the text it checked
  /// (which the fixes are for), and the problems at the cursor.
  int _lintCheck = 0;
  String? _lintText;
  List<MarkdownProblem> _cursorProblems = const [];
  bool? _lintWasOn;

  /// Checks the spelling a moment after typing; the misspelled word at the
  /// cursor and the suggestions for it; words ignored until the note is
  /// closed; whether spelling was checked last time (it can be switched
  /// off).
  Timer? _spellTimer;
  int _spellRun = 0;
  TextRange? _cursorWord;
  final _suggestions = <String, List<String>?>{};
  final _ignored = <String>{};
  bool? _spellWasOn;

  /// The notes and files links can point to, to complete links with, and
  /// when they were loaded; the headings of notes, by path.
  List<LinkTarget>? _targets;
  DateTime? _targetsAt;
  final _outlines = <String, List<({int level, String text, String id, int offset})>>{};

  /// The suggestions for the link destination being typed, and where they
  /// show; the destination where Escape closed them, or a suggestion was
  /// taken (as long as it stays as taken).
  ({LinkSpot spot, List<LinkSuggestion> items, int selected})? _completion;
  Offset? _completionAt;
  bool _completionAbove = false;
  ({int start, String? typed})? _completionClosed;
  final _fieldKey = GlobalKey();

  /// The link around the cursor, offered to open, and whether the cursor
  /// is in a table, which shows the table's toolbar.
  String? _cursorLink;
  bool _inTable = false;
  bool _inList = false;

  /// Phones and tablets, where the keyboard takes up the screen.
  static bool get _screenKeyboard =>
      defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  /// Whether the keyboard shows, and whether the keyboard button opened it
  /// while [AppState.keyboardOnTap] is off: then it stays until it closes.
  bool _keyboardShows = false;
  bool _keyboardOpened = false;

  /// Whether the text wants no keyboard, as of the last build. Android
  /// takes a new keyboard type only when the text connects to the keyboard
  /// anew, so for a frame after it changed the text is read only, which
  /// disconnects it.
  bool? _noKeyboard;
  bool _reconnecting = false;

  /// What the preview next to the text shows, a moment behind the typing.
  final _previewText = ValueNotifier<String>('');
  Timer? _previewTimer;

  /// The link under a Ctrl+click, followed when the button goes up.
  String? _clickLink;

  /// Stops taking pasted files (the web).
  void Function()? _stopPaste;

  /// The scrolling of the text, which tables too wide for it follow; with
  /// room above the text for the front matter, which scrolls with it.
  final _textScroll = _InsetScrollController();

  /// The scrolling of the preview instead of the text, and of the
  /// checklist.
  final _previewScroll = ScrollController();
  final _listScroll = ScrollController();

  /// The scrolling of the preview beside the text, which follows the
  /// text's, or leads it while the user scrolls it.
  final _besideScroll = ScrollController();
  bool _besideLeads = false;
  bool _scrollingAlong = false;

  /// Where the headings are in the text, unscrolled, for the text and the
  /// width it was laid out for.
  (String, double, Map<String, double>)? _textHeadings;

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

  /// The pane itself, which takes the focus when its text does not show,
  /// for the shortcuts.
  final _paneFocus = FocusNode(skipTraversal: true);

  /// The editor's width, which decides whether the preview fits beside the
  /// text.
  double _width = 0;

  /// The note's file, once it has one.
  String? get path => _path;

  /// The folder the note is in, or goes into.
  String get folder => _folder;

  /// Whether the editor saved anything so far.
  bool get savedSomething => _savedSomething;

  /// Saves if anything changed. Returns false when saving failed.
  Future<bool> save() => _save();

  /// What the back button does: leaves zen mode or find, or closes.
  void back() {
    if (_zen) {
      _setZen(false);
    } else if (_finding) {
      _closeFind();
    } else {
      _close();
    }
  }

  /// Saves and closes.
  Future<void> close() => _close();

  /// Puts the focus into the text, or onto the pane when it shows none.
  void focus() {
    if (_focus.context != null) {
      _focus.requestFocus();
    } else {
      _paneFocus.requestFocus();
    }
  }

  /// Something else saved: takes over the note if it changed and is not
  /// being edited, and its backlinks.
  Future<void> refresh() async {
    await _reloadIfChanged();
    await _loadBacklinks();
  }

  /// Asks for a note and opens it beside.
  Future<void> pickBeside() async {
    if (widget.onOpenBeside == null) return;
    final note = await pickNote(context, title: 'Open beside');
    if (note == null || !mounted) return;
    widget.onOpenBeside?.call(path: note.path);
  }

  void _markSaved() {
    _savedSomething = true;
    widget.onSaved?.call();
    AppScope.read(context).remindersMayHaveChanged();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _path = widget.path;
    _type = widget.type;
    _raw = widget.raw;
    if (widget.tags.isNotEmpty) _tags = List.of(widget.tags);
    _text.addListener(_onText);
    _textScroll.addListener(() {
      if (!_besideLeads) _scrollAlong();
    });
    _besideScroll.addListener(() {
      if (_besideLeads) _scrollAlong();
    });
    _text.onImageEnter = _showImagePreview;
    _text.onImageExit = _hidePopup;
    _text.onLinkEnter = (url, at) => _showLinkPreview(url, at, hover: true);
    _text.onLinkExit = _hidePopup;
    _stopPaste = Device.onPasteFiles(_pastedFiles);
    WidgetsBinding.instance.addPostFrameCallback((_) => didChangeMetrics());
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hidePopup();
    _stopPaste?.call();
    _previewTimer?.cancel();
    _linksTimer?.cancel();
    _spellTimer?.cancel();
    _hovering.dispose();
    _previewText.dispose();
    if (_zen && Device.isAndroid) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _text.dispose();
    _textScroll.dispose();
    _previewScroll.dispose();
    _listScroll.dispose();
    _besideScroll.dispose();
    _focus.dispose();
    _paneFocus.dispose();
    _undo.dispose();
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    _rememberPosition();
    super.deactivate();
  }

  @override
  void didChangeMetrics() {
    if (!_screenKeyboard || !mounted) return;
    final shows = View.of(context).viewInsets.bottom > 0;
    if (shows == _keyboardShows) return;
    setState(() {
      _keyboardShows = shows;
      // Once closed, tapping the text leaves it closed again.
      if (!shows) _keyboardOpened = false;
    });
  }

  /// The keyboard button: closes the keyboard or opens it, also where
  /// tapping the text does not.
  void _toggleKeyboard() {
    if (_keyboardShows) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      return;
    }
    if (!AppScope.read(context).keyboardOnTap) setState(() => _keyboardOpened = true);
    _showKeyboard();
  }

  void _showKeyboard() {
    if (_focus.context?.findAncestorStateOfType<EditableTextState>() case final editable?) {
      editable.requestKeyboard();
    } else {
      _focus.requestFocus();
    }
  }

  /// Holding the keyboard button: whether tapping the text opens the
  /// keyboard. Off closes it, on opens it.
  Future<void> _switchKeyboardOnTap() async {
    final app = AppScope.read(context);
    final on = !app.keyboardOnTap;
    HapticFeedback.mediumImpact();
    setState(() => _keyboardOpened = false);
    await app.setKeyboardOnTap(on);
    if (!mounted) return;
    if (on) {
      _showKeyboard();
    } else {
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            on
                ? 'Tapping the text opens the keyboard'
                : 'Tapping the text leaves the keyboard closed: the keyboard button opens it',
          ),
        ),
      );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _rememberPosition();
      unawaited(_save());
    }
  }

  /// What shows now: the text, its preview or the checklist, and its
  /// scrolling.
  (String, ScrollController) get _view => _type == NoteType.NOTE_TYPE_CHECKLIST && !_raw
      ? ('list', _listScroll)
      : _preview
      ? ('preview', _previewScroll)
      : ('text', _textScroll);

  /// The width of the scrolled view, which wraps the lines. From its render
  /// object, as this is also asked while the editor closes, during a build.
  static double _viewWidth(ScrollPosition position) => switch (position.context.storageContext.findRenderObject()) {
    final RenderBox box when box.hasSize => box.size.width,
    _ => 0,
  };

  /// Keeps where the note is scrolled to, to come back there next time.
  void _rememberPosition() {
    final path = _path;
    if (path == null || widget.reference != null || _loading || _error != null) return;
    final (view, scroll) = _view;
    if (!scroll.hasClients) return;
    final position = scroll.position;
    if (!position.hasContentDimensions) return;
    final max = position.maxScrollExtent;
    if (view == 'text' || view == 'preview') {
      AppScope.read(context).setNoteFolds(widget.notebook.id, path, _text.foldedLines);
    }
    AppScope.read(context).setNotePosition(widget.notebook.id, path, (
      view: view,
      pixels: position.pixels,
      fraction: max > 0 ? (position.pixels / max).clamp(0, 1) : 0,
      width: _viewWidth(position),
    ));
  }

  /// Scrolls to where the note was left last time: to the same pixel when
  /// it shows as it did then, else as far down the whole.
  void _restorePosition() {
    final path = _path;
    if (path == null || widget.reference != null) return;
    final saved = AppScope.read(context).notePosition(widget.notebook.id, path);
    if (saved == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final (view, scroll) = _view;
      if (!mounted || !scroll.hasClients || !scroll.position.hasContentDimensions) return;
      final position = scroll.position;
      final max = position.maxScrollExtent;
      final same = saved.view == view && (saved.width - _viewWidth(position)).abs() < 1;
      // A checklist's rows are laid out lazily, so its end is a guess.
      final to = same ? (view == 'list' ? saved.pixels : min(saved.pixels, max)) : saved.fraction * max;
      // At the top, the text shows its front matter.
      scroll.jumpTo(to <= 0 ? position.minScrollExtent : to);
    });
  }

  /// The text's [ScrollMarks], while it shows; from the top of the front
  /// matter above it, like [_textPixels].
  ScrollMarks? _textMarks() {
    final editable = _focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable;
    if (editable == null || !editable.attached || !editable.hasSize || !_textScroll.hasClients) return null;
    final position = _textScroll.position;
    if (!position.hasContentDimensions) return null;
    final text = _text.text, width = editable.size.width;
    var headings = _textHeadings;
    if (headings == null || headings.$1 != text || headings.$2 != width) {
      headings = _textHeadings = (
        text,
        width,
        {
          for (final h in _text.outline())
            h.id: editable.getLocalRectForCaret(TextPosition(offset: h.offset)).top + position.pixels,
        },
      );
    }
    final inset = _textScroll.inset;
    return (
      headings: {for (final h in headings.$3.entries) h.key: h.value + inset},
      end: position.maxScrollExtent + inset,
    );
  }

  /// How far the text is scrolled from the top of the front matter.
  double get _textPixels => _textScroll.offset + _textScroll.inset;

  /// Scrolls the preview beside the text to show what the text shows, or
  /// the text to the preview while the user scrolls that.
  void _scrollAlong() {
    if (_scrollingAlong || !_besideScroll.hasClients || !_textScroll.hasClients) return;
    if (!AppScope.read(context).scrollTogether) return;
    final (from, to) = _besideLeads ? (_besideScroll, _textScroll) : (_textScroll, _besideScroll);
    if (!to.position.hasContentDimensions) return;
    final text = _textMarks(), preview = _markdownKey.currentState?.scrollMarks();
    if (text == null || preview == null) return;
    final inset = _textScroll.inset;
    final pixels = _besideLeads
        ? scrollAlong(preview, text, from.offset, to.position.maxScrollExtent + inset) - inset
        : scrollAlong(text, preview, _textPixels, to.position.maxScrollExtent);
    if ((pixels - to.offset).abs() < 0.5) return;
    _scrollingAlong = true;
    try {
      to.jumpTo(pixels);
    } finally {
      _scrollingAlong = false;
    }
  }

  /// Follows the text or the preview beside it when either changes its
  /// size, or what it shows.
  bool _onScrollMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) _scrollAlong();
    return false;
  }

  /// Switches between the text and its preview; at the same place if they
  /// scroll together.
  void _setPreview(bool on) {
    if (on == _preview) return;
    final from = _preview ? _previewScroll : _textScroll;
    final marks = !AppScope.read(context).scrollTogether || !from.hasClients
        ? null
        : _preview
        ? _markdownKey.currentState?.scrollMarks()
        : _textMarks();
    final pixels = !from.hasClients
        ? 0.0
        : _preview
        ? from.offset
        : _textPixels;
    setState(() => _preview = on);
    if (marks == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _preview != on) return;
      final scroll = on ? _previewScroll : _textScroll;
      final to = on ? _markdownKey.currentState?.scrollMarks() : _textMarks();
      if (to == null || !scroll.hasClients) return;
      final inset = on ? 0.0 : _textScroll.inset;
      scroll.jumpTo(scrollAlong(marks, to, pixels, scroll.position.maxScrollExtent + inset) - inset);
    });
  }

  /// Back to the top of what shows.
  void _toTop() {
    final (view, scroll) = _view;
    if (!scroll.hasClients) return;
    // The cursor too: the text gets the focus back from the menu and would
    // scroll back to it.
    if (view == 'text') _text.selection = const TextSelection.collapsed(offset: 0);
    scroll.animateTo(
      scroll.position.minScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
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
    final old = _last;
    if (changed) {
      _besideLeads = false;
      _last = _text.value;
      _adjusting = true;
      try {
        if (_text.continueList(old) ||
            (AppScope.read(context).autoPair && _text.autoPair(old)) ||
            _text.linkPastedUrl(old) ||
            _text.pasteListItems(old)) {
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
    if (_settings.alignTables) _lineUpLeftTable(changed ? old : null);
    if (changed && _finding) _updateMatches(keep: true);
    if (changed) {
      _checkLinksSoon();
      _spellTimer?.cancel();
      _spellTimer = Timer(const Duration(milliseconds: 800), _checkSpelling);
    }
    _updateCursorInfo();
    _updateCompletion();
  }

  /// Lines up the table of the row the typing changed once the cursor has
  /// left that row, by a line break, the arrows or a tap: so that rows
  /// written anew, typed pipes and the delimiter row get lined up too,
  /// which [keepTableAligned] leaves alone. [old] is the text before a
  /// change, null when only the cursor moved.
  void _lineUpLeftTable(TextEditingValue? old) {
    int lineStart(String text, int at) => at <= 0 ? 0 : text.lastIndexOf('\n', at - 1) + 1;
    var v = _text.value;
    if (!v.selection.isValid) {
      _editedRow = null;
      return;
    }
    var row = _editedRow;
    if (row != null && old != null) {
      // A change before the row moves it: then it is no more known.
      var p = 0;
      final a = old.text, b = v.text;
      while (p < row && p < a.length && p < b.length && a.codeUnitAt(p) == b.codeUnitAt(p)) {
        p++;
      }
      if (p < row || row > b.length) row = null;
    }
    if (row != null && row != lineStart(v.text, v.selection.baseOffset)) {
      final left = row;
      row = null;
      if (lineUpTableAt(v, left) case final lined?) {
        _adjusting = true;
        try {
          _text.value = lined;
        } finally {
          _adjusting = false;
        }
        _last = v = _text.value;
      }
    }
    if (old != null && v.selection.isCollapsed && MarkdownTable.at(v.text, v.selection.baseOffset) != null) {
      row = lineStart(v.text, v.selection.baseOffset);
    }
    _editedRow = row;
  }

  /// Looks for broken links a moment after the typing stopped.
  void _checkLinksSoon() {
    _linksTimer?.cancel();
    _linksTimer = Timer(const Duration(milliseconds: 800), () {
      _checkLinks();
      _checkMarkdown();
    });
  }

  /// Marks the Markdown mistakes of the text, as markdownlint finds them.
  Future<void> _checkMarkdown() async {
    if (!mounted || _loading || _error != null) return;
    final app = AppScope.read(context);
    final check = ++_lintCheck;
    if (!app.markdownChecks || (_type == NoteType.NOTE_TYPE_CHECKLIST && !_raw)) {
      if (_text.markdownProblems.isNotEmpty) _text.setMarkdownProblems(const []);
      _updateCursorInfo();
      return;
    }
    final text = _text.text;
    try {
      final res = await app.api.getMarkdownProblems(
        GetMarkdownProblemsRequest(
          notebookId: widget.notebook.id,
          path: _path ?? p.posix.join(_folder, 'untitled.md'),
          text: text,
        ),
      );
      if (!mounted || check != _lintCheck || _text.text != text) return;
      final starts = _text.lineStarts;
      _lintText = text;
      _text.setMarkdownProblems([
        for (final m in res.problems)
          if (m.line < starts.length)
            if ((starts[m.line] + m.start, starts[m.line] + m.end) case (final a, final b))
              // An empty range (a missing line break) marks what is before it.
              (
                range: a < b
                    ? TextRange(start: a, end: min(b, text.length))
                    : TextRange(start: max(0, a - 1), end: min(max(a, 1), text.length)),
                problem: m,
              ),
      ]);
      _updateCursorInfo(always: true);
    } catch (_) {
      // Then nothing is marked.
    }
  }

  /// Mends a problem as its fix says, after checking again when the text
  /// changed since it was found.
  Future<void> _applyFix(MarkdownProblem problem) async {
    var fix = problem.hasFix() ? problem.fix : null;
    if (_text.text != _lintText) {
      await _checkMarkdown();
      final at = _text.selection.isValid ? _text.selection.baseOffset : 0;
      fix = _text.problemsAt(at).where((p) => p.rule == problem.rule && p.hasFix()).map((p) => p.fix).firstOrNull;
    }
    final text = _text.text;
    if (fix == null || !mounted || fix.end > text.length || fix.start > fix.end) return;
    _text.value = TextEditingValue(
      text: text.replaceRange(fix.start, fix.end, fix.text),
      selection: TextSelection.collapsed(offset: fix.start + fix.text.length),
    );
    _focus.requestFocus();
  }

  /// Marks the links of the text that find nothing.
  Future<void> _checkLinks() async {
    if (!mounted || _loading || _error != null) return;
    final text = _text.text;
    final check = ++_linksCheck;
    try {
      final res = await AppScope.read(context).api.getBrokenLinks(
        GetBrokenLinksRequest(
          notebookId: widget.notebook.id,
          // A new note is checked where it will be.
          path: _path ?? p.posix.join(_folder, 'untitled.md'),
          text: text,
        ),
      );
      if (!mounted || check != _linksCheck || _text.text != text) return;
      final starts = _text.lineStarts;
      _text.setBrokenLinks([
        for (final l in res.links)
          if (l.line < starts.length)
            (range: TextRange(start: starts[l.line] + l.start, end: starts[l.line] + l.end), reason: l.reason),
      ]);
      _updateCursorInfo(always: true);
    } catch (_) {
      // Then nothing is marked.
    }
  }

  /// Marks the words the dictionaries do not know.
  Future<void> _checkSpelling() async {
    if (!mounted || _loading || _error != null) return;
    final app = AppScope.read(context);
    final run = ++_spellRun;
    if (!app.spellCheck || (_type == NoteType.NOTE_TYPE_CHECKLIST && !_raw)) {
      if (_text.misspellings.isNotEmpty) _text.setMisspellings(const []);
      return;
    }
    final text = _text.text;
    try {
      final res = await app.api.checkSpelling(
        CheckSpellingRequest(
          notebookId: widget.notebook.id,
          path: _path ?? p.posix.join(_folder, 'untitled.md'),
          text: text,
          languages: app.spellLanguages,
        ),
      );
      if (!mounted || run != _spellRun || _text.text != text) return;
      _text.setMisspellings([
        for (final w in res.words)
          if (!_ignored.contains(w.word)) TextRange(start: w.start, end: w.end),
      ]);
      _updateCursorInfo(always: true);
    } catch (_) {
      // Then nothing is marked.
    }
  }

  /// The suggestions for a misspelled word, loaded once.
  List<String>? _suggestionsFor(String word) {
    if (_suggestions.containsKey(word)) return _suggestions[word];
    _suggestions[word] = null;
    final app = AppScope.read(context);
    app.api
        .suggestSpelling(
          SuggestSpellingRequest(
            notebookId: widget.notebook.id,
            path: _path ?? p.posix.join(_folder, 'untitled.md'),
            word: word,
            languages: app.spellLanguages,
            text: _raw ? _text.text : '',
          ),
        )
        .then(
          (res) {
            if (!mounted) return;
            setState(() => _suggestions[word] = res.suggestions);
          },
          onError: (_) {
            if (mounted) setState(() => _suggestions[word] = const []);
          },
        );
    return null;
  }

  /// Puts [spelling] in place of the misspelled word [at].
  void _respell(TextRange at, String spelling) {
    final text = _text.text;
    if (at.end > text.length) return;
    _text.value = TextEditingValue(
      text: text.replaceRange(at.start, at.end, spelling),
      selection: TextSelection.collapsed(offset: at.start + spelling.length),
    );
    _focus.requestFocus();
  }

  /// Takes a word as right: in the notebook's words, or until the note is
  /// closed.
  Future<void> _acceptWord(String word, {required bool keep}) async {
    _text.setMisspellings([
      for (final r in _text.misspellings)
        if (r.end > _text.text.length || r.textInside(_text.text) != word) r,
    ]);
    _updateCursorInfo(always: true);
    if (!keep) {
      _ignored.add(word);
      return;
    }
    try {
      await AppScope.read(context).api.addWord(AddWordRequest(notebookId: widget.notebook.id, word: word));
      _markSaved();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// Offers notes, files and headings for the link destination the cursor
  /// is in.
  void _updateCompletion() {
    final sel = _text.selection;
    final spot = !_loading && _error == null && !_preview && _focus.hasFocus && sel.isValid && sel.isCollapsed
        ? linkSpotAt(_text.text, sel.baseOffset)
        : null;
    final closed = _completionClosed;
    if (spot == null ||
        (closed != null && spot.start == closed.start && (closed.typed == null || closed.typed == spot.typed))) {
      if (spot == null) _completionClosed = null;
      if (_completion != null) setState(() => _completion = null);
      return;
    }
    final hash = spot.typed.indexOf('#');
    List<LinkSuggestion> items;
    if (hash >= 0) {
      final target = spot.typed.substring(0, hash);
      final outline = target.isEmpty ? _text.outline() : _outlineOf(target);
      if (outline == null) return; // loading
      items = headingSuggestions(outline, target, spot.typed.substring(hash + 1));
    } else {
      final targets = _linkTargets();
      if (targets == null) return; // loading
      items = pathSuggestions(targets, _folder, spot.typed, image: spot.image, self: _path);
    }
    // Nothing to offer, or only what is there already.
    if (items.isEmpty || (items.length == 1 && items.single.insert == spot.typed)) {
      if (_completion != null) setState(() => _completion = null);
      return;
    }
    final keep = _completion?.spot.start == spot.start ? _completion!.selected : 0;
    setState(() => _completion = (spot: spot, items: items, selected: min(keep, items.length - 1)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeCompletion());
  }

  /// Puts the suggestions below the cursor, or above it near the bottom.
  void _placeCompletion() {
    final render = _focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable;
    final field = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final sel = _text.selection;
    if (!mounted || _completion == null || render == null || field == null || !render.attached || !sel.isValid) return;
    final caret = render.getLocalRectForCaret(TextPosition(offset: sel.extentOffset));
    final below = field.globalToLocal(render.localToGlobal(caret.bottomLeft));
    final above = field.globalToLocal(render.localToGlobal(caret.topLeft));
    final up = below.dy + 240 > field.size.height && above.dy > field.size.height - below.dy;
    final at = Offset(below.dx.clamp(8.0, max(8.0, field.size.width - 228)), up ? above.dy : below.dy);
    if (at != _completionAt || up != _completionAbove) {
      setState(() {
        _completionAt = at;
        _completionAbove = up;
      });
    }
  }

  /// The notebook's notes and files, loaded once and again after a while.
  List<LinkTarget>? _linkTargets() {
    final at = _targetsAt;
    if (at == null || DateTime.now().difference(at) > const Duration(seconds: 30)) {
      _targetsAt = DateTime.now();
      AppScope.read(context).api.listLinkTargets(ListLinkTargetsRequest(notebookId: widget.notebook.id)).then((res) {
        if (!mounted) return;
        final first = _targets == null;
        _targets = res.targets;
        if (first) _updateCompletion();
      }, onError: (_) {});
    }
    return _targets;
  }

  /// The headings of the note a link destination points to, loaded once.
  List<({int level, String text, String id, int offset})>? _outlineOf(String target) {
    String decoded;
    try {
      decoded = Uri.decodeComponent(target);
    } catch (_) {
      decoded = target;
    }
    final path = p.posix.normalize(decoded.startsWith('/') ? decoded.substring(1) : p.posix.join(_folder, decoded));
    if (_outlines[path] case final o?) return o;
    _outlines[path] = const [];
    AppScope.read(context).api.getNote(GetNoteRequest(notebookId: widget.notebook.id, path: path)).then((note) {
      if (!mounted) return;
      _outlines[path] = MarkdownController(text: note.body).outline();
      _updateCompletion();
    }, onError: (_) {});
    return null;
  }

  /// Puts the suggestion [index] in place of what was typed.
  void _pickCompletion(int index) {
    final c = _completion;
    if (c == null || index >= c.items.length) return;
    final insert = c.items[index].insert;
    final end = _text.selection.baseOffset;
    final text = _text.text;
    final next = text.substring(c.spot.start, end) == c.spot.typed ? end : c.spot.start + c.spot.typed.length;
    _text.value = TextEditingValue(
      text: text.replaceRange(c.spot.start, next, insert),
      selection: TextSelection.collapsed(offset: c.spot.start + insert.length),
    );
    // Until more is typed, like # for the headings.
    _completionClosed = (start: c.spot.start, typed: insert);
    setState(() => _completion = null);
  }

  /// The link, the table and the list around the cursor.
  void _updateCursorInfo({bool always = false}) {
    final sel = _text.selection;
    final editing = sel.isValid && !_preview && _type != NoteType.NOTE_TYPE_CHECKLIST;
    final link = editing && sel.isCollapsed ? _text.linkAt(sel.baseOffset) : null;
    final inTable = editing && _text.table != null;
    final inList = editing && _text.inList;
    final word = editing && link == null ? _text.misspellingAt(sel) : null;
    final problems = editing && sel.isCollapsed ? _text.problemsAt(sel.baseOffset) : const <MarkdownProblem>[];
    if (always ||
        link != _cursorLink ||
        inTable != _inTable ||
        inList != _inList ||
        word != _cursorWord ||
        !listEquals(problems, _cursorProblems)) {
      setState(() {
        _cursorLink = link;
        _inTable = inTable;
        _inList = inList;
        _cursorWord = word;
        _cursorProblems = problems;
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

  /// Makes the editor's text a point bigger (1) or smaller (-1), or the
  /// usual size (0).
  void _zoomText(int step) {
    final app = AppScope.read(context);
    final size = step == 0 ? AppState.defaultFontSize : app.editorFontSize + step;
    unawaited(app.setEditorFontSize(size));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 1), content: Text('Text size ${app.editorFontSize.round()}')),
      );
  }

  /// Tab and Shift+Tab move between table cells and indent list items,
  /// Tab elsewhere inserts spaces or a tab, as the editor settings say;
  /// Alt and the arrows move lines, list items and table rows and columns,
  /// Alt+Shift and up or down copies lines; Ctrl+V pastes images on Linux.
  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    _besideLeads = false;
    final keys = HardwareKeyboard.instance;
    // The link suggestions take the arrows, Enter, Tab and Escape.
    if (_completion case final c? when !keys.isControlPressed && !keys.isAltPressed && !keys.isMetaPressed) {
      switch (e.logicalKey) {
        case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp:
          final step = e.logicalKey == LogicalKeyboardKey.arrowDown ? 1 : -1;
          setState(() => _completion = (spot: c.spot, items: c.items, selected: (c.selected + step) % c.items.length));
          return KeyEventResult.handled;
        case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter || LogicalKeyboardKey.tab:
          _pickCompletion(c.selected);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.escape:
          _completionClosed = (start: c.spot.start, typed: null);
          setState(() => _completion = null);
          return KeyEventResult.handled;
      }
    }
    if (e.logicalKey == LogicalKeyboardKey.tab && !keys.isControlPressed && !keys.isAltPressed && !keys.isMetaPressed) {
      final back = keys.isShiftPressed;
      // Elsewhere Tab indents as code does; the focus stays in the text.
      if (!_text.editTable((t) => t.step(back: back)) && !_text.indentList(out: back) && !back) {
        _text.insert(_settings.indentWithTabs ? '\t' : ' ' * (_settings.indentSize > 0 ? _settings.indentSize : 4));
      }
      return KeyEventResult.handled;
    }
    // As in code editors: Alt and up or down move the lines (in a table
    // its row), with Shift too they copy them; left and right move the
    // cursor's table column.
    if (keys.isAltPressed && !keys.isControlPressed && !keys.isMetaPressed) {
      final copy = keys.isShiftPressed;
      switch (e.logicalKey) {
        case LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowDown:
          _text.moveLines(up: e.logicalKey == LogicalKeyboardKey.arrowUp, copy: copy);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowRight
            when !copy && _text.editTable((t) => t.moveColumn(left: e.logicalKey == LogicalKeyboardKey.arrowLeft)):
          return KeyEventResult.handled;
      }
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
  /// another note, [beside] this one or with Shift held.
  Future<void> _followLink(String href, {bool? beside}) async {
    if (href.startsWith('#')) {
      _jumpTo(href.substring(1));
    } else if (href.startsWith('wiki:')) {
      await _openLink(Uri.decodeComponent(href.substring(5)), beside: beside);
    } else if (Uri.tryParse(href) case final uri? when uri.hasScheme) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await _openLink(href, beside: beside);
    }
  }

  /// Whether a link to [href] can open beside: one to another note.
  bool _opensBeside(String href) => widget.onOpenBeside != null && !href.startsWith('#') && !isWebLink(href);

  /// Shows the heading [fragment] (its id or text): scrolled to in the
  /// preview, the cursor put on it in the text.
  void _jumpTo(String fragment) {
    _markdownKey.currentState?.scrollTo(fragment);
    if (_preview) return;
    final at = _text.headingOffset(fragment);
    if (at == null) return;
    _text.reveal(at);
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

  /// Folds or unfolds the region at the cursor: the one whose first line it
  /// is on, else the innermost one around it.
  void _foldAtCursor(bool fold) {
    if (_preview || _type == NoteType.NOTE_TYPE_CHECKLIST && !_raw) return;
    final sel = _text.selection;
    final at = sel.isValid ? sel.extentOffset : 0;
    if (fold) {
      // Already folded: the one around it next.
      var r = _text.regionAt(at);
      while (r != null && _text.isFolded(r)) {
        final starts = _text.lineStarts;
        r = r.header > 0 ? _text.regionAt(starts[r.header] - 1) : null;
      }
      if (r != null) _text.fold(r);
    } else {
      final r = _text.regionAt(at);
      if (r != null && _text.isFolded(r)) _text.unfold(r);
    }
    setState(() {});
  }

  void _foldAll(bool fold) {
    if (_preview || _type == NoteType.NOTE_TYPE_CHECKLIST && !_raw) return;
    fold ? _text.foldAll() : _text.unfoldAll();
    setState(() {});
  }

  /// The words and characters of the note, and of the selection.
  Future<void> _showCount() async {
    final text = _text.text;
    final sel = _text.selection;
    final all = TextCount.of(text);
    final part = sel.isValid && !sel.isCollapsed ? TextCount.of(sel.textInside(text)) : null;
    await showDialog<void>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        TableRow row(String label, int whole, int? selected) => TableRow(
          children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(label)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('$whole', textAlign: TextAlign.end, style: theme.textTheme.titleSmall),
            ),
            if (part != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('${selected ?? ''}', textAlign: TextAlign.end, style: theme.textTheme.titleSmall),
              ),
          ],
        );
        return AlertDialog(
          title: const Text('Word count'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Table(
                columnWidths: {
                  0: const FlexColumnWidth(),
                  1: const IntrinsicColumnWidth(),
                  if (part != null) 2: const IntrinsicColumnWidth(),
                },
                children: [
                  if (part != null)
                    TableRow(
                      children: [
                        const SizedBox.shrink(),
                        Text('Note', textAlign: TextAlign.end, style: theme.textTheme.labelSmall),
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text('Selection', textAlign: TextAlign.end, style: theme.textTheme.labelSmall),
                        ),
                      ],
                    ),
                  row('Words', all.words, part?.words),
                  row('Characters', all.characters, part?.characters),
                  row('Without spaces', all.charactersNoSpaces, part?.charactersNoSpaces),
                  row('Paragraphs', all.paragraphs, part?.paragraphs),
                  row('Lines', all.lines, part?.lines),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                all.readingMinutes == 0
                    ? 'Nothing to read yet'
                    : 'About ${plural(all.readingMinutes, 'minute')} to read',
                style: theme.textTheme.bodySmall,
              ),
              ListenableBuilder(
                listenable: AppScope.read(context),
                builder: (context, _) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show while writing'),
                  value: AppScope.read(context).wordCount,
                  onChanged: AppScope.read(context).setWordCount,
                ),
              ),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
        );
      },
    );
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
    _text.reveal(offset);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.context?.findAncestorStateOfType<EditableTextState>()?.bringIntoView(TextPosition(offset: offset));
    });
  }

  void _setZen(bool on) {
    setState(() => _zen = on);
    widget.onZen?.call(on);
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
      if (widget.recordVoice && Device.canRecordAudio) {
        // Once the editor shows, under the recorder's sheet.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _recordVoice();
        });
      } else if (_type != NoteType.NOTE_TYPE_CHECKLIST) {
        _focus.requestFocus();
      }
      return;
    }
    try {
      final note = await AppScope.read(context).api.getNote(GetNoteRequest(notebookId: widget.notebook.id, path: path));
      if (!mounted) return;
      _setNote(note);
      _text.restoreFolds(AppScope.read(context).noteFolds(widget.notebook.id, path));
      setState(() {
        _loading = false;
      });
      if (widget.select case final spot?) {
        _selectSpot(note, spot);
      } else {
        _restorePosition();
      }
      unawaited(_loadBacklinks());
      unawaited(_checkLinks());
      unawaited(_checkMarkdown());
      unawaited(_checkSpelling());
    } catch (e) {
      if (mounted && e is GrpcError && e.code == StatusCode.notFound) {
        AppScope.read(context).notesGone(widget.notebook.id, [path]);
      }
      setState(() {
        _loading = false;
        _error = errorText(e);
      });
    }
  }

  /// Selects [spot] of the note's file in the text, which may be the body
  /// without the front matter.
  void _selectSpot(Note note, TextSpot spot) {
    var line = spot.line;
    if (!_raw) {
      final at = note.raw.lastIndexOf(note.body);
      if (at > 0) line -= '\n'.allMatches(note.raw.substring(0, at)).length;
    }
    final starts = _text.lineStarts;
    if (line < 0 || line >= starts.length) return;
    final lineEnd = line + 1 < starts.length ? starts[line + 1] - 1 : _text.text.length;
    final start = min(starts[line] + spot.start, lineEnd), end = min(starts[line] + spot.end, lineEnd);
    _text.reveal(start);
    _text.selection = TextSelection(baseOffset: start, extentOffset: end);
    _focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.context?.findAncestorStateOfType<EditableTextState>()?.bringIntoView(TextPosition(offset: start));
    });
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
    AppScope.read(context).noteOpened(widget.notebook.id, note.summary.path, note.summary.title);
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
      if (mounted && e.code == StatusCode.notFound) widget.onClose(true);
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
      _markSaved();
      _tags = null;
      _note = res.note;
      if (res.note.hasEditor()) _settings = res.note.editor;
      _path = res.note.summary.path;
      state.noteOpened(widget.notebook.id, _path!, res.note.summary.title);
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
    if (await _save() && mounted) widget.onClose(_savedSomething);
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
                      helperText: 'Comma separated, stored in the front matter.',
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
  Future<void> _updateMeta({bool? pinned, NoteType? type, String? color, String? remind}) async {
    if (_path == null && _text.text.trim().isEmpty) {
      if (type != null) setState(() => _type = type);
      if (pinned != null || color != null || remind != null) showError(context, 'Write something first');
      return;
    }
    if (!await _save() || !mounted) return;
    final state = AppScope.read(context);
    try {
      final note = await state.api.updateNoteMeta(
        UpdateNoteMetaRequest(
          notebookId: widget.notebook.id,
          path: _path,
          pinned: pinned,
          type: type,
          color: color,
          remind: remind,
        ),
      );
      _markSaved();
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
      case 'remind':
        final summary = _note?.summary;
        final remind = await pickReminder(context, summary?.hasReminder() == true ? summary!.reminder : null);
        if (remind == null || !mounted) return;
        await _updateMeta(remind: remind);
        if (remind.isNotEmpty) unawaited(Device.askForNotifications());
      case 'archive':
        if (_text.text.trim().isEmpty && _path == null) return;
        if (!await _save() || !mounted || _note == null) return;
        final archived = _note!.summary.archived;
        if (!await archiveNotes(context, [_note!.summary], archive: !archived) || !mounted) return;
        _markSaved();
        if (archived) {
          await _reloadIfChanged(always: true);
        } else {
          widget.onClose(true);
        }
      case 'checklist':
        await _updateMeta(
          type: _type == NoteType.NOTE_TYPE_CHECKLIST ? NoteType.NOTE_TYPE_MARKDOWN : NoteType.NOTE_TYPE_CHECKLIST,
        );
      case 'rename':
        if (_path == null || !await _save() || !mounted) return;
        final note = await renameFile(context, _path!);
        if (note != null) {
          _markSaved();
          setState(() => _setNote(note));
        }
      case 'move':
        if (_path == null || !await _save() || !mounted) return;
        final moved = await moveNotes(context, [_path!]);
        if (moved == null || !mounted) return;
        _markSaved();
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
      case 'blame':
        if (_path == null || !await _save() || !mounted) return;
        final sel = _text.selection;
        // The line of the cursor, in the file.
        var line = sel.isValid ? _text.lineOf(sel.baseOffset) : 0;
        if (!_raw && _note != null) {
          final at = _note!.raw.lastIndexOf(_note!.body);
          if (at > 0) line += '\n'.allMatches(_note!.raw.substring(0, at)).length;
        }
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlameScreen(path: _path!, line: line),
          ),
        );
        if (mounted && !_dirty) await _reloadIfChanged();
      case 'fold':
        _foldAll(true);
      case 'unfold':
        _foldAll(false);
      case 'foldSections':
        _text.unfoldAll();
        _text.foldSections();
      case 'count':
        await _showCount();
      case 'graph':
        if (_path == null || !await _save() || !mounted) return;
        await Navigator.push(context, MaterialPageRoute(builder: (_) => GraphScreen(focus: _path)));
        if (mounted && !_dirty) await _reloadIfChanged();
      case 'web':
        openWeb(_note!.webUrl);
      case 'share':
        await shareNote(context, title: _title, text: _text.text.trim());
      case 'top':
        _toTop();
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
      case 'beside':
        await pickBeside();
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
          if (mounted) widget.onClose(false);
          return;
        }
        final summary = _note?.summary ?? NoteSummary(path: _path, title: _path);
        if (await deleteNotes(context, [summary]) && mounted) {
          _baseContent = _text.text;
          _tags = null;
          widget.onClose(true);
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

  /// Records a voice note into the note at the cursor.
  Future<void> _recordVoice() async {
    final voice = await recordVoice(context);
    if (voice == null || !mounted) return;
    await _attachFiles([(voice.name, Future.value(voice.data))], label: 'Voice note ${formatAudioTime(voice.length)}');
  }

  /// Stores files next to the note and inserts links to them at the cursor,
  /// with [label] as their text when given; returns how many it stored.
  Future<int> _attachFiles(List<NewFile> files, {String? label}) async {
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
        _markSaved();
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
        final markdown = label == null
            ? res.markdown
            : res.markdown.replaceFirstMapped(RegExp(r'^(!?)\[[^\]]*\]'), (m) => '${m[1]}[$label]');
        _text.insert('$gap$markdown\n${after.isEmpty || after.startsWith('\n') ? '' : '\n'}');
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
    if (uri == null || !mounted || isAudioName(uri.path)) return;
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
      // Unless it shows below the link already.
      if (_text.inlineImages.any((i) => i.shown && i.start <= offset && offset <= i.end)) return;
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
  /// create it; [beside] this one or with Shift held.
  Future<void> _openLink(String target, {bool? beside}) async {
    beside ??= HardwareKeyboard.instance.isShiftPressed;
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
        await _openOther(path: res.path, beside: beside);
        return;
      }
      if (res.file.isNotEmpty) {
        if (await _save() && mounted) await showNotebookFile(context, widget.notebook.id, res.file);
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
      if (create == true) await _openOther(newTitle: name, beside: beside);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// Opens another note, or a new one with the title: [beside] this one,
  /// in its place while it is a reference, else in a new tab.
  Future<void> _openOther({String? path, String? newTitle, bool beside = false}) async {
    if (!await _save() || !mounted) return;
    if (widget.onOpenInstead case final open? when widget.reference != null) {
      open(path: path, newTitle: newTitle);
      return;
    }
    if (widget.onOpenBeside case final open? when beside) {
      open(path: path, newTitle: newTitle);
      return;
    }
    if (widget.onOpenTab case final open?) {
      open(path: path, newTitle: newTitle);
      return;
    }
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
      _markSaved();
      unawaited(_loadBacklinks());
    }
  }

  /// Wide enough for the preview beside the text.
  bool get _wide => _width >= 900;

  /// The notes opened lately other than this one, to open in its place.
  List<RecentNote> get _otherRecent => [
    for (final n in AppScope.read(context).recentNotes(widget.notebook.id))
      if (n.path != _path) n,
  ];

  /// The note's front matter as last saved, for the preview.
  String? get _frontMatter => _note == null ? null : splitFrontMatter(_note!.raw).$1;

  String get _title {
    if (_note != null) return _note!.summary.title;
    if (_type == NoteType.NOTE_TYPE_JOURNAL) return formatDateTime(DateTime.now());
    if (_type == NoteType.NOTE_TYPE_CHECKLIST) return 'New checklist';
    return _path == null ? 'New note' : p.posix.basename(_path!);
  }

  /// The title last told [NoteEditor.onTitle].
  String? _toldTitle;

  @override
  Widget build(BuildContext context) {
    final spellOn = AppScope.of(context).spellCheck;
    if (_spellWasOn != null && spellOn != _spellWasOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkSpelling());
    }
    _spellWasOn = spellOn;
    final lintOn = AppScope.of(context).markdownChecks;
    if (_lintWasOn != null && lintOn != _lintWasOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkMarkdown());
    }
    _lintWasOn = lintOn;
    if (_title case final title when title != _toldTitle) {
      _toldTitle = title;
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onTitle?.call(title));
    }
    final checklist = _type == NoteType.NOTE_TYPE_CHECKLIST && !_raw;
    if (widget.reference case final reference?) return _referenceView(reference);
    if (_popup.key != null && (_preview || checklist)) {
      // The text with the link is gone; its exit event will not come.
      WidgetsBinding.instance.addPostFrameCallback((_) => _hidePopup());
    }
    final pinned = _note?.summary.pinned ?? false;
    final theme = Theme.of(context);
    final background = noteColor(context, _note?.summary.color ?? '');
    // Back goes to the EditorScreen, which calls back().
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _save(),
            const SingleActivator(LogicalKeyboardKey.keyB, control: true): () => _text.wrap('**'),
            const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _text.wrap('*'),
            const SingleActivator(LogicalKeyboardKey.keyE, control: true): () => _setPreview(!_preview),
            const SingleActivator(LogicalKeyboardKey.keyK, control: true): _insertNoteLink,
            // The text size, as in code editors.
            for (final key in [LogicalKeyboardKey.equal, LogicalKeyboardKey.add, LogicalKeyboardKey.numpadAdd])
              SingleActivator(key, control: true): () => _zoomText(1),
            const SingleActivator(LogicalKeyboardKey.equal, control: true, shift: true): () => _zoomText(1),
            for (final key in [LogicalKeyboardKey.minus, LogicalKeyboardKey.numpadSubtract])
              SingleActivator(key, control: true): () => _zoomText(-1),
            for (final key in [LogicalKeyboardKey.digit0, LogicalKeyboardKey.numpad0])
              SingleActivator(key, control: true): () => _zoomText(0),
            // Folding, as in code editors: Ctrl+Shift+[ and ], with Alt
            // too for everything.
            for (final key in [LogicalKeyboardKey.bracketLeft, LogicalKeyboardKey.braceLeft])
              SingleActivator(key, control: true, shift: true): () => _foldAtCursor(true),
            for (final key in [LogicalKeyboardKey.bracketRight, LogicalKeyboardKey.braceRight])
              SingleActivator(key, control: true, shift: true): () => _foldAtCursor(false),
            for (final key in [LogicalKeyboardKey.bracketLeft, LogicalKeyboardKey.braceLeft])
              SingleActivator(key, control: true, shift: true, alt: true): () => _foldAll(true),
            for (final key in [LogicalKeyboardKey.bracketRight, LogicalKeyboardKey.braceRight])
              SingleActivator(key, control: true, shift: true, alt: true): () => _foldAll(false),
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
          child: Focus(
            focusNode: _paneFocus,
            child: Listener(
              // A click into the pane makes it the one the keys go to.
              onPointerDown: (_) {
                if (!_paneFocus.hasFocus) _paneFocus.requestFocus();
              },
              child: Scaffold(
                backgroundColor: background,
                appBar: _zen
                    ? null
                    : AppBar(
                        backgroundColor: background,
                        leading: widget.inSplit
                            ? IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: _close)
                            : BackButton(onPressed: _close),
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
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        actions: [
                          if (widget.onOpenInstead case final open? when _otherRecent.isNotEmpty)
                            PopupMenuButton<String>(
                              tooltip: 'Recent notes',
                              icon: const Icon(Icons.schedule),
                              onSelected: (path) => open(path: path),
                              itemBuilder: (_) => [
                                for (final n in _otherRecent)
                                  PopupMenuItem(
                                    value: n.path,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                        Text(
                                          n.path,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          // Narrow, the menu has it, leaving room for the title.
                          if (_width >= 600)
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
                              onPressed: _loading || _error != null ? null : () => _setPreview(!_preview),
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
                              const PopupMenuItem(
                                value: 'top',
                                child: MenuEntry(Icons.vertical_align_top, 'To the top'),
                              ),
                              if (!checklist)
                                const PopupMenuItem(value: 'find', child: MenuEntry(Icons.search, 'Find in note')),
                              if (!checklist)
                                const PopupMenuItem(value: 'outline', child: MenuEntry(Icons.toc, 'Outline')),
                              if (!checklist && !_preview)
                                _text.anyFolded
                                    ? const PopupMenuItem(
                                        value: 'unfold',
                                        child: MenuEntry(Icons.unfold_more, 'Unfold all'),
                                      )
                                    : const PopupMenuItem(
                                        value: 'fold',
                                        child: MenuEntry(Icons.unfold_less, 'Fold all'),
                                      ),
                              if (!checklist && !_preview && _text.foldRegions.any((r) => r.kind == FoldKind.heading))
                                const PopupMenuItem(
                                  value: 'foldSections',
                                  child: MenuEntry(Icons.format_list_bulleted, 'Fold sections'),
                                ),
                              const PopupMenuItem(value: 'count', child: MenuEntry(Icons.numbers, 'Word count')),
                              if (!checklist)
                                const PopupMenuItem(value: 'zen', child: MenuEntry(Icons.open_in_full, 'Zen mode')),
                              if (widget.onOpenBeside != null)
                                const PopupMenuItem(
                                  value: 'beside',
                                  child: MenuEntry(Icons.vertical_split_outlined, 'Open note beside'),
                                ),
                              const PopupMenuItem(value: 'share', child: MenuEntry(Icons.share_outlined, 'Share')),
                              const PopupMenuItem(
                                value: 'export',
                                child: MenuEntry(Icons.print_outlined, 'Export or print'),
                              ),
                              PopupMenuItem(
                                value: 'pin',
                                child: MenuEntry(
                                  pinned ? Icons.push_pin : Icons.push_pin_outlined,
                                  pinned ? 'Unpin' : 'Pin to top',
                                ),
                              ),
                              if (!_raw)
                                const PopupMenuItem(value: 'tag', child: MenuEntry(Icons.label_outline, 'Add tag')),
                              PopupMenuItem(
                                value: 'remind',
                                child: _note?.summary.hasReminder() == true
                                    ? MenuEntry(
                                        Icons.alarm,
                                        'Reminder',
                                        trailing: Icon(Icons.alarm, size: 18, color: theme.colorScheme.primary),
                                      )
                                    : const MenuEntry(Icons.alarm, 'Remind me'),
                              ),
                              PopupMenuItem(
                                value: 'archive',
                                child: _note?.summary.archived == true
                                    ? const MenuEntry(Icons.unarchive_outlined, 'Unarchive')
                                    : const MenuEntry(Icons.archive_outlined, 'Archive'),
                              ),
                              PopupMenuItem(
                                value: 'color',
                                child: MenuEntry(
                                  Icons.palette_outlined,
                                  'Colour',
                                  trailing: switch (noteColor(context, _note?.summary.color ?? '')) {
                                    final c? => Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: c,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: theme.colorScheme.outline),
                                      ),
                                    ),
                                    null => null,
                                  },
                                ),
                              ),
                              PopupMenuItem(
                                value: 'checklist',
                                child: MenuEntry(
                                  Icons.checklist,
                                  'Checklist',
                                  checked: _type == NoteType.NOTE_TYPE_CHECKLIST,
                                ),
                              ),
                              PopupMenuItem(
                                value: 'raw',
                                child: MenuEntry(Icons.data_object, 'Edit whole file', checked: _raw),
                              ),
                              if (_path != null)
                                const PopupMenuItem(
                                  value: 'rename',
                                  child: MenuEntry(Icons.drive_file_rename_outline, 'Rename file'),
                                ),
                              if (_path != null)
                                const PopupMenuItem(
                                  value: 'move',
                                  child: MenuEntry(Icons.drive_file_move_outline, 'Move to folder'),
                                ),
                              if (_path != null)
                                const PopupMenuItem(value: 'history', child: MenuEntry(Icons.history, 'History')),
                              if (_path != null)
                                const PopupMenuItem(
                                  value: 'blame',
                                  child: MenuEntry(Icons.manage_history, 'Line history'),
                                ),
                              if (_path != null)
                                const PopupMenuItem(
                                  value: 'graph',
                                  child: MenuEntry(Icons.hub_outlined, 'Graph of links'),
                                ),
                              if (_note?.webUrl.isNotEmpty == true)
                                PopupMenuItem(value: 'web', child: MenuEntry(Icons.public, openOnLabel(context))),
                              if (_path != null && _dirty)
                                const PopupMenuItem(value: 'discard', child: MenuEntry(Icons.undo, 'Discard changes')),
                              PopupMenuItem(
                                value: 'delete',
                                child: MenuEntry(
                                  Icons.delete_outline,
                                  _path == null ? 'Discard' : 'Delete',
                                  destructive: true,
                                ),
                              ),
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
                  // The same widgets in zen mode, so the text stays scrolled
                  // where it was.
                  child: Stack(
                    children: [
                      SafeArea(left: _zen, top: _zen, right: _zen, bottom: _zen, child: _body(checklist)),
                      if (_zen)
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
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The note as the reference below another one: its preview under the
  /// header, which is all of it while closed.
  Widget _referenceView(NoteReference reference) {
    if (_popup.key != null) WidgetsBinding.instance.addPostFrameCallback((_) => _hidePopup());
    final Widget preview;
    if (!reference.open) {
      preview = const SizedBox.shrink();
    } else if (_loading) {
      preview = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      preview = Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
      );
    } else {
      preview = _previewOf(_text.text);
    }
    return Material(
      color: noteColor(context, _note?.summary.color ?? '') ?? Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          reference.header(_title),
          Expanded(child: preview),
        ],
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
    _markSaved();
    // A copy that was opened is gone now; the note has the result.
    await _reloadIfChanged(always: true);
  }

  /// The preview of [text]; [beside] the text, without the front matter,
  /// which is above the text then.
  Widget _previewOf(String text, {bool beside = false, ScrollController? scroll}) => NotePreview(
    markdownKey: _markdownKey,
    scrollController: scroll,
    notebookId: widget.notebook.id,
    folder: _folder,
    text: text,
    frontMatter: _raw || beside ? null : _frontMatter,
    backlinks: _backlinks,
    onOpenLink: _openLink,
    onOpenNote: (n) => _openOther(path: n.path, beside: HardwareKeyboard.instance.isShiftPressed),
    onToggleCheckbox: (i) => setState(() => _text.toggleCheckbox(i)),
  );

  /// The front matter above the text, which leaves it out; it scrolls
  /// away with the text.
  Widget? _frontMatterPanel() {
    final front = _raw || _zen ? null : _frontMatter;
    if (front == null) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: FrontMatterTable(yaml: front, onEdit: _toggleRaw, valueBuilder: _frontMatterValue),
    );
  }

  /// Makes [height] of room above the text. The text lays out again: it
  /// shows where it was before that, even if its scrolling changed.
  void _setTextInset(double height) {
    if (height == _textScroll.inset) return;
    _textScroll.inset = height;
    _focus.context?.findAncestorStateOfType<EditableTextState>()?.renderEditable.markNeedsLayout();
  }

  /// [panel] in the room [_textScroll] keeps above the text, scrolled
  /// with it; drags and the wheel over it scroll the text.
  Widget _overText(Widget? panel, {required double top}) {
    if (panel == null) {
      if (_textScroll.inset != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _setTextInset(0);
        });
      }
      return const SizedBox.shrink();
    }
    Drag? drag;
    final measured = _Measured(
      onHeight: (h) {
        if (mounted) _setTextInset(h);
      },
      child: Listener(
        onPointerSignal: (e) {
          if (e is! PointerScrollEvent || e.scrollDelta.dy == 0 || !_textScroll.hasClients) return;
          GestureBinding.instance.pointerSignalResolver.register(e, (e) {
            _textScroll.position.pointerScroll((e as PointerScrollEvent).scrollDelta.dy);
          });
        },
        child: GestureDetector(
          onVerticalDragStart: (d) {
            if (_textScroll.hasClients) drag = _textScroll.position.drag(d, () => drag = null);
          },
          onVerticalDragUpdate: (d) => drag?.update(d),
          onVerticalDragEnd: (d) => drag?.end(d),
          onVerticalDragCancel: () => drag?.cancel(),
          child: panel,
        ),
      ),
    );
    return Positioned.fill(
      top: top,
      child: ClipRect(
        child: ListenableBuilder(
          listenable: _textScroll,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _textScroll.hasClients ? -_textScroll.offset - _textScroll.inset : 0),
            child: child,
          ),
          child: OverflowBox(alignment: Alignment.topCenter, minHeight: 0, maxHeight: double.infinity, child: measured),
        ),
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
      case 'remind' when summary.hasReminder() && summary.reminder.text == _unquoted(e.value):
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: 'Change the reminder',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _menu('remind'),
              child: dropDown(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.alarm, size: 14, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Flexible(child: Text(reminderLabel(summary.reminder), style: style)),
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

  /// A front matter value without its quotes.
  static String _unquoted(String v) => v.trim().replaceAll(RegExp(r"""^["']|["']$"""), '').trim();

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
      return ChecklistEditor(
        controller: _text,
        listMarker: _listMarker,
        scrollController: _listScroll,
        header: switch (_frontMatterPanel()) {
          final panel? => Padding(padding: const EdgeInsets.only(top: 8), child: panel),
          null => null,
        },
      );
    }
    if (_preview) {
      return GestureDetector(
        onDoubleTap: () => _setPreview(false),
        child: _previewOf(_text.text, scroll: _previewScroll),
      );
    }
    final theme = Theme.of(context);
    final android = Device.isAndroid;
    final app = AppScope.of(context);
    final style = app.editorStyle(theme.textTheme.bodyLarge!);
    final scaler = MediaQuery.textScalerOf(context);
    final noKeyboard = _screenKeyboard && !app.keyboardOnTap && !_keyboardOpened;
    if (_noKeyboard != null && _noKeyboard != noKeyboard && !_reconnecting) {
      _reconnecting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _reconnecting = false);
      });
    }
    _noKeyboard = noKeyboard;
    final numberStyle = style.copyWith(
      fontSize: style.fontSize! * 0.8,
      height: 1,
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.normal,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    _numbersWidth = app.lineNumbers ? LineNumbers.widthFor(_text.lineStarts.length, numberStyle, scaler) : 0;
    // The room right of the text: to wrap after the chosen number of
    // characters, or at the edge.
    double rightOf(double width) {
      if (app.wrapColumn <= 0) return 16;
      var measured = _columnWidth;
      if (measured == null || measured.$1 != style || measured.$2 != scaler || measured.$3 != app.wrapColumn) {
        // As wide as so many characters of ordinary text are on average.
        const sample = 'The quick brown fox jumps over the lazy dog, then ';
        final painter = TextPainter(
          text: TextSpan(text: sample, style: style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        measured = _columnWidth = (style, scaler, app.wrapColumn, painter.width / sample.length * app.wrapColumn);
        painter.dispose();
      }
      return max(16.0, width - _gutter - measured.$4 - 3);
    }

    Widget fieldWith(double right) => Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: ParagraphClicks(
          controller: _text,
          child: TextField(
            controller: _text,
            focusNode: _focus,
            undoController: _undo,
            scrollController: _textScroll,
            expands: true,
            maxLines: null,
            minLines: null,
            // Without a keyboard the cursor and the selection's menu stay.
            keyboardType: noKeyboard ? TextInputType.none : TextInputType.multiline,
            readOnly: _reconnecting,
            showCursor: true,
            textCapitalization: TextCapitalization.sentences,
            textAlignVertical: TextAlignVertical.top,
            style: style,
            // The text's box is only as high as the text, which the room for
            // the front matter above it pushes down: the editor clips it
            // instead, where it ends.
            clipBehavior: Clip.none,
            // Each line as high as its text, so folded lines take no room.
            strutStyle: const _NoStrut(),
            // Boxes as high as their lines, which the wide tables, the line
            // numbers and the fold arrows go by: with the space between
            // lines, phones and computers put them lower in small text, and
            // a wide code block's strip over its closing fence.
            selectionHeightStyle: BoxHeightStyle.max,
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
              // On the left, room for the fold arrows.
              contentPadding: EdgeInsets.fromLTRB(_gutter, 12, right, 16),
              hintText: _path != null
                  ? null
                  : _type == NoteType.NOTE_TYPE_JOURNAL
                  ? 'What happened today?'
                  : '# Title\n\nWrite here…',
            ),
          ),
        ),
      ),
    );
    Widget field = LayoutBuilder(
      builder: (context, constraints) {
        final right = rightOf(constraints.maxWidth);
        // Within the padding, less the room for the cursor at the end.
        _text.wrapWidth = constraints.maxWidth - _gutter - right - 3;
        _text.images = app.editorImages != EditorImages.off;
        _text.imagesFolded = app.editorImages == EditorImages.folded;
        var textField = fieldWith(right);
        if (app.documentMap) {
          // The map is the scroll bar.
          textField = ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: textField,
          );
        }
        return MouseRegion(
          onEnter: (_) => _hovering.value = true,
          onExit: (_) => _hovering.value = false,
          child: Stack(
            key: _fieldKey,
            // All of the room, also when nothing in it has a size (no
            // front matter above the text).
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: ClipRect(child: textField)),
              Positioned.fill(
                child: WideTables(
                  controller: _text,
                  focus: _focus,
                  scroll: _textScroll,
                  background: noteColor(context, _note?.summary.color ?? '') ?? theme.scaffoldBackgroundColor,
                ),
              ),
              Positioned.fill(
                child: InlineImages(
                  controller: _text,
                  focus: _focus,
                  scroll: _textScroll,
                  hovering: _hovering,
                  gutter: _foldGutter,
                  background: noteColor(context, _note?.summary.color ?? '') ?? theme.scaffoldBackgroundColor,
                  notebookId: widget.notebook.id,
                  folder: _folder,
                ),
              ),
              if (app.lineNumbers)
                Positioned.fill(
                  child: LineNumbers(
                    controller: _text,
                    focus: _focus,
                    scroll: _textScroll,
                    style: numberStyle,
                    right: _foldGutter,
                    hidden: _text.hiddenLines,
                  ),
                ),
              Positioned.fill(
                child: FoldGutter(
                  controller: _text,
                  focus: _focus,
                  scroll: _textScroll,
                  hovering: _hovering,
                  width: _foldGutter,
                ),
              ),
              // Where the text starts, below the field's padding.
              _overText(_frontMatterPanel(), top: 12),
              if (app.wordCount && !_zen)
                Positioned(
                  right: 12,
                  bottom: 4,
                  child: IgnorePointer(child: _WordCount(controller: _text)),
                ),
              if ((_completion, _completionAt) case (final c?, final at?))
                Positioned(
                  left: at.dx,
                  top: _completionAbove ? null : at.dy + 2,
                  bottom: _completionAbove ? constraints.maxHeight - at.dy + 2 : null,
                  child: LinkCompletionList(items: c.items, selected: c.selected, onPick: _pickCompletion),
                ),
            ],
          ),
        );
      },
    );
    if (app.documentMap) {
      field = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: field),
          SizedBox(
            width: _width >= 600 ? 72 : 40,
            child: DocumentMap(controller: _text, focus: _focus, scroll: _textScroll),
          ),
        ],
      );
    }
    // Lines of a readable length on wide screens in zen mode; always in the
    // same place, so the text stays scrolled where it was.
    field = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _zen ? 760 : double.infinity),
        child: field,
      ),
    );
    final editor = Column(
      children: [
        if (_finding && !_zen) _findBar(theme),
        // Keyed, to keep its place while the bars around it come and go.
        Expanded(key: const ValueKey('text'), child: field),
        // The view's: the EditorScreen's scaffold takes the keyboard out of
        // the MediaQuery.
        if (!_zen && AppScope.of(context).linkPreviews && View.of(context).viewInsets.bottom == 0)
          LinkPreviewStrip(controller: _text, scroll: _textScroll),
        // Taps on these bars and the toolbar keep the text focused.
        if (_cursorWord case final at? when !_zen && at.end <= _text.text.length)
          TextFieldTapRegion(child: _spellingBar(theme, at)),
        if (_cursorLink case final link? when !_zen)
          TextFieldTapRegion(
            child: Material(
              color: theme.colorScheme.surfaceContainerLow,
              child: Container(
                width: double.infinity,
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_text.selection.isValid ? _text.brokenAt(_text.selection.baseOffset) : null case final why?)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.link_off, size: 16, color: theme.colorScheme.error),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Text(
                              why,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.open_in_new, size: 16),
                      label: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: Text('Open ${_linkLabel(link)}', overflow: TextOverflow.ellipsis),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _followLink(link),
                    ),
                    if (_opensBeside(link))
                      ActionChip(
                        avatar: const Icon(Icons.vertical_split_outlined, size: 16),
                        label: const Text('Beside'),
                        tooltip: 'Open beside (Shift+click)',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _followLink(link, beside: true),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (_cursorProblems.isNotEmpty && !_zen) TextFieldTapRegion(child: _lintBar(theme, _cursorProblems)),
        if (_inTable && !_zen) TextFieldTapRegion(child: _TableBar(controller: _text)),
        if (_inList && !_zen)
          TextFieldTapRegion(
            child: _ListBar(controller: _text, listMarker: _listMarker),
          ),
        if (!_zen)
          TextFieldTapRegion(
            child: _Toolbar(
              keyboard: _screenKeyboard
                  ? (
                      shows: _keyboardShows,
                      onTap: AppScope.of(context).keyboardOnTap,
                      toggle: _toggleKeyboard,
                      switchOnTap: _switchKeyboardOnTap,
                    )
                  : null,
              controller: _text,
              undo: _undo,
              listMarker: _listMarker,
              onImage: _pickImages,
              onNoteLink: _insertNoteLink,
              onVoice: Device.canRecordAudio ? _recordVoice : null,
            ),
          ),
      ],
    );
    // The preview beside comes and goes after the text, which stays
    // scrolled where it was.
    final beside = !_zen && _wide && AppScope.of(context).splitView;
    // Whichever the user scrolls or types in leads the other.
    Widget leading(bool leads, Widget child) => Listener(
      onPointerDown: (_) => _besideLeads = leads,
      onPointerSignal: (_) => _besideLeads = leads,
      onPointerPanZoomStart: (_) => _besideLeads = leads,
      child: child,
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onScrollMetrics,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: leading(false, editor)),
          if (beside) ...[
            const VerticalDivider(width: 1),
            Expanded(
              child: leading(
                true,
                ValueListenableBuilder<String>(
                  valueListenable: _previewText,
                  builder: (context, text, _) => _previewOf(text, beside: true, scroll: _besideScroll),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// A link as the chip that opens it says it.
  static String _linkLabel(String href) {
    if (href.startsWith('wiki:')) return Uri.decodeComponent(href.substring(5));
    if (href.startsWith('#')) return Uri.decodeComponent(href.substring(1));
    return href.replaceFirst(RegExp(r'^https?://(www\.)?'), '');
  }

  /// The misspelled word at the cursor: its suggestions to put in its
  /// place, adding it to the notebook's words, or ignoring it.
  Widget _spellingBar(ThemeData theme, TextRange at) {
    final word = at.textInside(_text.text);
    final suggestions = _suggestionsFor(word);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          children: [
            Icon(Icons.spellcheck, size: 18, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: ScrollConfiguration(
                // Dragged with the mouse too.
                behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      if (suggestions == null)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      else if (suggestions.isEmpty)
                        Text('No suggestions for "$word"', style: theme.textTheme.bodySmall)
                      else
                        for (final s in suggestions)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              label: Text(s),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _respell(at, s),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Add "$word" to the notebook\'s words',
              icon: const Icon(Icons.library_add_outlined),
              onPressed: () => _acceptWord(word, keep: true),
            ),
            IconButton(
              tooltip: 'Ignore "$word" in this note for now',
              icon: const Icon(Icons.visibility_off_outlined),
              onPressed: () => _acceptWord(word, keep: false),
            ),
          ],
        ),
      ),
    );
  }

  /// What is wrong at the cursor (the first two problems), each with its
  /// fix and a link to the rule's description.
  Widget _lintBar(ThemeData theme, List<MarkdownProblem> problems) {
    final color = MarkdownController.lintColor(theme.colorScheme);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final problem in problems.take(2))
              Row(
                children: [
                  Icon(Icons.rule, size: 18, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: problem.message),
                          TextSpan(
                            text: '  ${problem.rule} ${problem.alias}',
                            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (problem.hasFix())
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ActionChip(
                        avatar: const Icon(Icons.auto_fix_high, size: 16),
                        label: Text(problem.fix.title.isEmpty ? 'Fix' : problem.fix.title),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _applyFix(problem),
                      ),
                    ),
                  IconButton(
                    tooltip: 'About ${problem.rule} (markdownlint\'s description)',
                    icon: const Icon(Icons.help_outline, size: 20),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://github.com/DavidAnson/markdownlint/blob/main/doc/${problem.rule.toLowerCase()}.md',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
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

/// The text's scrolling, with [inset] of room above the text for what
/// scrolls with it, like the front matter: it starts at minus [inset].
/// No strut at all, which only a font size of 0 gives, and StrutStyle
/// does not allow: StrutStyle.disabled takes the text's size, and its
/// height, as the least; a strut merely too small to count puts the
/// cursor around the baseline instead of along the text.
class _NoStrut extends StrutStyle {
  const _NoStrut() : super(height: 1, leading: 0);

  @override
  double? get fontSize => 0;

  @override
  StrutStyle inheritFromTextStyle(TextStyle? other) => this;

  @override
  StrutStyle merge(StrutStyle? other) => this;
}

class _InsetScrollController extends ScrollController {
  double _inset = 0;
  double get inset => _inset;

  /// Stays at the top when it was there, else where it is.
  set inset(double value) {
    if (value == _inset) return;
    final old = _inset;
    _inset = value;
    for (final p in positions) {
      (p as _InsetScrollPosition)._inset(old);
    }
    notifyListeners();
  }

  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics, ScrollContext context, ScrollPosition? oldPosition) =>
      _InsetScrollPosition(
        controller: this,
        physics: physics,
        context: context,
        initialPixels: initialScrollOffset,
        keepScrollOffset: keepScrollOffset,
        oldPosition: oldPosition,
        debugLabel: debugLabel,
      );
}

class _InsetScrollPosition extends ScrollPositionWithSingleContext {
  _InsetScrollPosition({
    required this.controller,
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  final _InsetScrollController controller;

  /// What the text has to scroll, without the inset.
  (double, double)? _content;

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    _content = (minScrollExtent, maxScrollExtent);
    return super.applyContentDimensions(minScrollExtent - controller.inset, maxScrollExtent);
  }

  void _inset(double old) {
    final content = _content;
    if (content == null || !hasPixels) return;
    final top = pixels <= content.$1 - old + 0.5;
    super.applyContentDimensions(content.$1 - controller.inset, content.$2);
    if (top) jumpTo(minScrollExtent);
  }
}

/// Tells [onHeight] its child's height, after the frames that change it.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onHeight = onHeight;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);

  ValueChanged<double> onHeight;
  double? _height;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _height) return;
    _height = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    this.keyboard,
    required this.controller,
    required this.undo,
    required this.listMarker,
    required this.onImage,
    required this.onNoteLink,
    this.onVoice,
  });

  final MarkdownController controller;
  final UndoHistoryController undo;

  /// "-", "*" or "+".
  final String listMarker;
  final VoidCallback onImage, onNoteLink;

  /// Records a voice note, where the microphone can be used.
  final VoidCallback? onVoice;

  /// On phones, the keyboard button: whether the keyboard shows and
  /// whether tapping the text opens it; tapping the button opens or closes
  /// it, holding it switches whether tapping the text does.
  final ({bool shows, bool onTap, VoidCallback toggle, VoidCallback switchOnTap})? keyboard;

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
              if (keyboard case final k?)
                // No tooltip: holding the button switches tapping the text.
                MergeSemantics(
                  child: Semantics(
                    label: k.shows ? 'Close the keyboard' : 'Open the keyboard',
                    hint: k.onTap
                        ? 'Hold to keep it closed on tapping the text'
                        : 'Hold to open it on tapping the text',
                    onLongPress: k.switchOnTap,
                    child: GestureDetector(
                      onLongPress: k.switchOnTap,
                      child: IconButton(
                        icon: Badge(
                          // A dot while tapping the text leaves it closed.
                          isLabelVisible: !k.onTap && !k.shows,
                          smallSize: 7,
                          child: Icon(
                            k.shows
                                ? Icons.keyboard_hide_outlined
                                : k.onTap
                                ? Icons.keyboard_outlined
                                : Icons.keyboard_alt_outlined,
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                        onPressed: k.toggle,
                      ),
                    ),
                  ),
                ),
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
              button(
                Icons.check_box_outlined,
                'Checkbox',
                () => controller.toggleList(ListKind.checkbox, bullet: listMarker),
              ),
              button(
                Icons.format_list_bulleted,
                'List',
                () => controller.toggleList(ListKind.bullet, bullet: listMarker),
              ),
              button(
                Icons.format_list_numbered,
                'Numbered list',
                () => controller.toggleList(ListKind.numbered, bullet: listMarker),
              ),
              button(Icons.arrow_upward, 'Move line up (Alt+Up)', () => controller.moveLines(up: true)),
              button(Icons.arrow_downward, 'Move line down (Alt+Down)', () => controller.moveLines()),
              button(Icons.image_outlined, 'Image', onImage),
              if (onVoice case final onVoice?) button(Icons.mic_none, 'Voice note', onVoice),
              button(Icons.note_alt_outlined, 'Link to note', onNoteLink),
              button(Icons.link, 'Link', () => controller.wrap('[', '](https://)')),
              button(Icons.format_quote, 'Quote', () => controller.toggleLinePrefix('> ')),
              button(Icons.code, 'Code', () => controller.wrap('`')),
              CodeBlockButton(controller: controller),
              button(Icons.table_chart_outlined, 'Table', controller.insertTable),
              button(Icons.horizontal_rule, 'Horizontal line', () => controller.insertBlock('---')),
              button(Icons.toc, 'Table of contents', () => controller.insertBlock('[TOC]')),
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
            IconButton(
              icon: const Icon(Icons.arrow_upward, size: 18),
              tooltip: 'Move row up (Alt+Up)',
              visualDensity: VisualDensity.compact,
              onPressed: () => controller.editTable((t) => t.moveRow(up: true)),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_downward, size: 18),
              tooltip: 'Move row down (Alt+Down)',
              visualDensity: VisualDensity.compact,
              onPressed: () => controller.editTable((t) => t.moveRow()),
            ),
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

/// What to do with the list item the cursor is on, or the selected ones.
class _ListBar extends StatelessWidget {
  const _ListBar({required this.controller, required this.listMarker});

  final MarkdownController controller;

  /// "-", "*" or "+", for numbered items made bullets.
  final String listMarker;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: controller, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final theme = Theme.of(context);
    final item = controller.listItem;
    Widget button(IconData icon, String tip, VoidCallback? onPressed, {bool? selected}) => IconButton(
      icon: Icon(icon, size: 18),
      tooltip: tip,
      isSelected: selected,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
    Widget kind(IconData icon, String tip, ListKind kind) =>
        button(icon, tip, () => controller.setListKind(kind, bullet: listMarker), selected: item?.kind == kind);
    const gap = SizedBox(height: 24, child: VerticalDivider(width: 16));
    // As wide as the toolbar below, though its buttons are fewer.
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              button(
                Icons.format_indent_decrease,
                'Outdent (Shift+Tab)',
                item?.canOutdent ?? false ? () => controller.indentList(out: true) : null,
              ),
              button(
                Icons.format_indent_increase,
                'Indent (Tab)',
                item?.canIndent ?? false ? () => controller.indentList() : null,
              ),
              button(Icons.arrow_upward, 'Move item up (Alt+Up)', () => controller.moveLines(up: true)),
              button(Icons.arrow_downward, 'Move item down (Alt+Down)', () => controller.moveLines()),
              gap,
              kind(Icons.format_list_bulleted, 'Bullets', ListKind.bullet),
              kind(Icons.format_list_numbered, 'Numbers', ListKind.numbered),
              kind(Icons.checklist, 'Checkboxes', ListKind.checkbox),
              if (item case (kind: ListKind.checkbox, :final checked, canIndent: _, canOutdent: _)) ...[
                gap,
                TextButton.icon(
                  icon: Icon(checked ? Icons.check_box_outline_blank : Icons.check_box_outlined, size: 18),
                  label: Text(checked ? 'Untick' : 'Tick'),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: controller.toggleListCheck,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The words of the note, or of the selection, small in a corner.
class _WordCount extends StatefulWidget {
  const _WordCount({required this.controller});

  final MarkdownController controller;

  @override
  State<_WordCount> createState() => _WordCountState();
}

class _WordCountState extends State<_WordCount> {
  String _counted = '';
  TextSelection _selection = const TextSelection.collapsed(offset: -1);
  String _label = '';
  Timer? _later;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _count();
  }

  @override
  void dispose() {
    _later?.cancel();
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final c = widget.controller;
    if (c.text == _counted && c.selection == _selection) return;
    // Long notes are counted a moment after the typing.
    if (c.text.length > 20000) {
      _later?.cancel();
      _later = Timer(const Duration(milliseconds: 300), _count);
    } else {
      _count();
    }
  }

  void _count() {
    if (!mounted) return;
    final c = widget.controller;
    final sel = c.selection;
    final all = TextCount.of(c.text);
    var label = plural(all.words, 'word');
    if (sel.isValid && !sel.isCollapsed) {
      label = '${TextCount.of(sel.textInside(c.text)).words} of $label';
    } else {
      label = '$label · ${plural(all.characters, 'character')}';
    }
    _counted = c.text;
    _selection = sel;
    if (label != _label) setState(() => _label = label);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(_label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
  }
}
