import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';

/// Edits a note as a checklist: "- [ ] item" lines become checkboxes, other
/// lines stay plain text. It reads and writes the Markdown in [controller]
/// line by line, so markers, indentation and other lines are kept as they
/// are.
///
/// Items indented below another one are its sub-items: they move and get
/// checked with it. Checked items can be listed at the bottom; that only
/// changes how they are shown, the file keeps its order.
class ChecklistEditor extends StatefulWidget {
  const ChecklistEditor({
    super.key,
    required this.controller,
    this.listMarker = '-',
    this.scrollController,
    this.header,
    this.floating,
  });

  final TextEditingController controller;

  final ScrollController? scrollController;

  /// Above the items, scrolling with them.
  final Widget? header;

  /// Shown over the list, like a button in a corner: a Positioned.
  final Widget? floating;

  /// The bullet of new items while the list has none.
  final String listMarker;

  @override
  State<ChecklistEditor> createState() => _ChecklistEditorState();
}

class _Line {
  _Line(this.prefix, this.checked, String text) : text = TextEditingController(text: text);

  /// "- " or "  * " before the checkbox; for plain lines empty.
  String prefix;

  /// Null for lines that are no checklist items.
  bool? checked;
  final TextEditingController text;
  final focus = FocusNode();
  final key = UniqueKey();

  bool get isItem => checked != null;

  /// How deep the item is nested: two spaces (or a tab) of indentation per
  /// level, as Markdown nests "- " lists.
  int get level {
    if (!isItem) return 0;
    var width = 0;
    for (final c in prefix.codeUnits) {
      if (c == 0x20) {
        width++;
      } else if (c == 0x09) {
        width += 4;
      } else {
        break;
      }
    }
    return width ~/ 2;
  }

  set level(int level) => prefix = '${'  ' * level}${prefix.trimLeft()}';

  String serialize() => isItem ? '$prefix[${checked! ? 'x' : ' '}] ${text.text}' : text.text;

  void dispose() {
    text.dispose();
    focus.dispose();
  }
}

final _item = RegExp(r'^(\s*[-*+]\s+)\[([ xX])\]\s?(.*)$');

class _ChecklistEditorState extends State<ChecklistEditor> {
  final _lines = <_Line>[];
  bool _trailingNewline = false;

  /// The item last typed in, for indenting.
  _Line? _focused;

  /// Whether the checked items at the bottom are unfolded.
  bool _showChecked = true;

  @override
  void initState() {
    super.initState();
    _parse(widget.controller.text);
    widget.controller.addListener(_external);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_external);
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  void _parse(String text) {
    _disposeLater(List.of(_lines));
    _lines.clear();
    _focused = null;
    _trailingNewline = text.endsWith('\n');
    final body = _trailingNewline ? text.substring(0, text.length - 1) : text;
    for (final line in body.isEmpty ? <String>[] : body.split('\n')) {
      final m = _item.firstMatch(line);
      _add(m == null ? _Line('', null, line) : _Line(m.group(1)!, m.group(2)!.trim().isNotEmpty, m.group(3)!));
    }
  }

  void _add(_Line line, [int? at]) {
    line.focus.addListener(() {
      if (line.focus.hasFocus && _focused != line) setState(() => _focused = line);
    });
    _lines.insert(at ?? _lines.length, line);
  }

  String _serialize() => _lines.map((l) => l.serialize()).join('\n') + (_trailingNewline ? '\n' : '');

  /// The text changed from outside (a save merged other edits): start over.
  void _external() {
    if (widget.controller.text != _serialize()) setState(() => _parse(widget.controller.text));
  }

  void _write() {
    final text = _serialize();
    if (text != widget.controller.text) widget.controller.text = text;
  }

  String get _marker => _lines.where((l) => l.isItem).firstOrNull?.prefix.trimLeft() ?? '${widget.listMarker} ';

  /// Where the item at [i] and its sub-items end (exclusive).
  int _blockEnd(int i) {
    final level = _lines[i].level;
    var j = i + 1;
    while (j < _lines.length && _lines[j].isItem && _lines[j].level > level) {
      j++;
    }
    return j;
  }

  /// Whether the item at [i] is no sub-item of another.
  bool _isTop(int i) {
    final level = _lines[i].level;
    for (var j = i - 1; j >= 0 && level > 0; j--) {
      if (!_lines[j].isItem) return true;
      if (_lines[j].level < level) return false;
    }
    return true;
  }

  bool get _toBottom => AppScope.read(context).checkedToBottom;

  /// The lines as shown: the open ones in order, then the checked items with
  /// their sub-items when they go to the bottom.
  ({List<_Line> open, List<_Line> done}) _split() {
    if (!_toBottom) return (open: _lines, done: const []);
    final open = <_Line>[], done = <_Line>[];
    for (var i = 0; i < _lines.length;) {
      if (_lines[i].checked == true && _isTop(i)) {
        final end = _blockEnd(i);
        done.addAll(_lines.sublist(i, end));
        i = end;
      } else {
        open.add(_lines[i++]);
      }
    }
    return (open: open, done: done);
  }

  void _focus(_Line line) => WidgetsBinding.instance.addPostFrameCallback((_) => line.focus.requestFocus());

  void _insertItem(int index, {int level = 0, String text = ''}) {
    final line = _Line('${'  ' * level}$_marker', false, text);
    setState(() => _add(line, index));
    _write();
    _focus(line);
  }

  /// A new item at the end of the open ones.
  void _appendItem() {
    final open = _split().open;
    _insertItem(open.isEmpty ? 0 : _lines.indexOf(open.last) + 1);
  }

  /// Enter in an item: a new one below it, as the first sub-item when it has
  /// some.
  void _enter(_Line line) {
    final i = _lines.indexOf(line);
    if (i < 0) return;
    final next = i + 1 < _lines.length ? _lines[i + 1] : null;
    final hasSubItems = next != null && next.isItem && next.level > line.level;
    _insertItem(i + 1, level: line.isItem ? line.level + (hasSubItems ? 1 : 0) : 0);
  }

  void _remove(_Line line) {
    final i = _lines.indexOf(line);
    setState(() => _lines.remove(line));
    if (_focused == line) _focused = null;
    _disposeLater([line]);
    _write();
    // Back to the end of the item before, as backspace does in text.
    final before = _lines.take(i).lastWhere((l) => l.isItem, orElse: () => line);
    if (before != line) {
      _focus(before);
      before.text.selection = TextSelection.collapsed(offset: before.text.text.length);
    }
  }

  /// Checks or unchecks an item with its sub-items; unchecking a sub-item
  /// unchecks the items it is below too.
  void _toggle(_Line line, bool checked) {
    final i = _lines.indexOf(line);
    setState(() {
      for (final l in _lines.sublist(i, _blockEnd(i))) {
        if (l.isItem) l.checked = checked;
      }
      if (!checked) {
        var level = line.level;
        for (var j = i - 1; j >= 0 && level > 0 && _lines[j].isItem; j--) {
          if (_lines[j].level < level) {
            _lines[j].checked = false;
            level = _lines[j].level;
          }
        }
      }
    });
    _write();
  }

  bool _canIndent(_Line? line) {
    if (line == null || !line.isItem) return false;
    final i = _lines.indexOf(line);
    return i > 0 && _lines[i - 1].isItem && _lines[i - 1].level >= line.level;
  }

  bool _canOutdent(_Line? line) => line != null && line.isItem && line.level > 0;

  /// Moves an item with its sub-items a level deeper or back out.
  void _shift(_Line line, int by) {
    if (by > 0 ? !_canIndent(line) : !_canOutdent(line)) return;
    final i = _lines.indexOf(line);
    setState(() {
      for (final l in _lines.sublist(i, _blockEnd(i))) {
        l.level = (l.level + by).clamp(0, 99);
      }
    });
    _write();
    _focus(line);
  }

  void _uncheckAll() {
    setState(() {
      for (final l in _lines.where((l) => l.checked == true)) {
        l.checked = false;
      }
    });
    _write();
  }

  void _deleteChecked() {
    final gone = _lines.where((l) => l.checked == true).toList();
    if (gone.isEmpty) return;
    setState(() => _lines.removeWhere((l) => l.checked == true));
    if (gone.contains(_focused)) _focused = null;
    _disposeLater(gone);
    _write();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(gone.length == 1 ? 'Deleted 1 checked item' : 'Deleted ${gone.length} checked items'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// A row was dragged from [from] to [to] in [rows] (null is the header of
  /// the checked items). Its sub-items go along, and it takes the level of
  /// the row it lands before. Items stay among the open or the checked ones.
  void _reorder(List<_Line?> rows, int from, int to, Set<_Line> done) {
    final moving = rows[from];
    if (moving == null) return;
    if (to > from) to--;
    final rest = List.of(rows)..removeAt(from);
    final movingDone = done.contains(moving);
    bool sameSide(_Line? l) => l != null && done.contains(l) == movingDone;
    final before = to > 0 ? rest[to - 1] : null;
    final after = to < rest.length ? rest[to] : null;
    // The checked ones start right after their header.
    final fits = movingDone ? (before == null && to > 0) || sameSide(before) : to == 0 || sameSide(before);
    if (!fits) {
      setState(() {});
      return;
    }
    final i = _lines.indexOf(moving);
    final block = _lines.sublist(i, _blockEnd(i));
    if (after != null && block.contains(after)) return;
    setState(() {
      _lines.removeRange(i, i + block.length);
      int at;
      int level;
      if (sameSide(after)) {
        at = _lines.indexOf(after!);
        level = after.isItem ? after.level : 0;
      } else {
        final side = rest.where(sameSide).whereType<_Line>().where((l) => !block.contains(l)).toList();
        at = side.isEmpty ? (movingDone ? _lines.length : 0) : _lines.indexOf(side.last) + 1;
        level = 0;
      }
      final by = level - moving.level;
      for (final l in block) {
        if (l.isItem) l.level = (l.level + by).clamp(0, 99);
      }
      _lines.insertAll(at, block);
    });
    _write();
  }

  /// Lines leave the tree with the next frame; their controllers go after.
  void _disposeLater(List<_Line> lines) {
    if (lines.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final l in lines) {
        l.dispose();
      }
    });
  }

  /// Tab and shift-tab indent, backspace in an empty item removes it.
  KeyEventResult _key(FocusNode node, KeyEvent e) {
    final line = _focused;
    if (line == null || !line.focus.hasFocus || e is KeyUpEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.tab) {
      _shift(line, HardwareKeyboard.instance.isShiftPressed ? -1 : 1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.backspace && e is KeyDownEvent && line.text.text.isEmpty && line.isItem) {
      if (line.level > 0) {
        _shift(line, -1);
      } else {
        _remove(line);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = _lines.where((l) => l.checked == true).length;
    final total = _lines.where((l) => l.isItem).length;
    final split = _split();
    final doneSet = split.done.toSet();
    final rows = <_Line?>[...split.open, if (split.done.isNotEmpty) null, if (_showChecked) ...split.done];
    final focused = _lines.contains(_focused) ? _focused : null;
    return Column(
      children: [
        if (total > 0)
          LinearProgressIndicator(
            value: done / total,
            minHeight: 3,
            backgroundColor: theme.colorScheme.surfaceContainer,
          ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _key,
                  child: ReorderableListView.builder(
                    scrollController: widget.scrollController,
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.only(bottom: 88),
                    header: widget.header,
                    itemCount: rows.length,
                    onReorder: (from, to) => _reorder(rows, from, to, doneSet),
                    itemBuilder: (context, i) => rows[i] == null
                        ? _checkedHeader(split.done.where((l) => l.isItem).length, key: const ValueKey('checked'))
                        : _row(context, rows[i]!, i),
                    footer: split.done.isNotEmpty
                        ? null
                        : ListTile(leading: const Icon(Icons.add), title: const Text('Add item'), onTap: _appendItem),
                  ),
                ),
              ),
              ?widget.floating,
            ],
          ),
        ),
        TextFieldTapRegion(child: _bar(theme, focused, total, done)),
      ],
    );
  }

  /// "Add item" above the checked ones, then their count, to fold them.
  Widget _checkedHeader(int count, {required Key key}) {
    final theme = Theme.of(context);
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(leading: const Icon(Icons.add), title: const Text('Add item'), onTap: _appendItem),
        const Divider(height: 1, indent: 16, endIndent: 16),
        ListTile(
          leading: Icon(_showChecked ? Icons.expand_less : Icons.expand_more),
          title: Text(
            count == 1 ? '1 checked item' : '$count checked items',
            style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          onTap: () => setState(() => _showChecked = !_showChecked),
        ),
      ],
    );
  }

  Widget _bar(ThemeData theme, _Line? focused, int total, int done) {
    Widget button(IconData icon, String tip, VoidCallback? onPressed) =>
        IconButton(icon: Icon(icon), tooltip: tip, onPressed: onPressed, visualDensity: VisualDensity.compact);
    final state = AppScope.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              button(
                Icons.format_indent_increase,
                'Indent (Tab)',
                _canIndent(focused) ? () => _shift(focused!, 1) : null,
              ),
              button(
                Icons.format_indent_decrease,
                'Outdent (Shift+Tab)',
                _canOutdent(focused) ? () => _shift(focused!, -1) : null,
              ),
              button(Icons.remove_done, 'Uncheck all', done > 0 ? _uncheckAll : null),
              button(Icons.delete_sweep_outlined, 'Delete checked items', done > 0 ? _deleteChecked : null),
              IconButton(
                icon: const Icon(Icons.vertical_align_bottom),
                tooltip: state.checkedToBottom ? 'Checked items stay in place' : 'Checked items to the bottom',
                isSelected: state.checkedToBottom,
                visualDensity: VisualDensity.compact,
                onPressed: total > 0 ? () => state.setCheckedToBottom(!state.checkedToBottom) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, _Line line, int index) {
    final theme = Theme.of(context);
    if (!line.isItem) {
      final heading = line.text.text.startsWith('#');
      return Padding(
        key: line.key,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: line.text,
          focusNode: line.focus,
          style: heading
              ? theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)
              : theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          decoration: const InputDecoration(border: InputBorder.none, isDense: true),
          onChanged: (_) => _write(),
        ),
      );
    }
    return Row(
      key: line.key,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4 + 28.0 * line.level.clamp(0, 6)),
          child: Checkbox(value: line.checked, onChanged: (v) => _toggle(line, v ?? false)),
        ),
        Expanded(
          child: TextField(
            controller: line.text,
            focusNode: line.focus,
            textInputAction: TextInputAction.next,
            style: theme.textTheme.bodyLarge?.copyWith(
              decoration: line.checked! ? TextDecoration.lineThrough : null,
              color: line.checked! ? theme.colorScheme.onSurfaceVariant : null,
            ),
            decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Item'),
            onChanged: (_) => _write(),
            onSubmitted: (_) => _enter(line),
          ),
        ),
        IconButton(tooltip: 'Remove', icon: const Icon(Icons.close, size: 18), onPressed: () => _remove(line)),
        ReorderableDragStartListener(
          index: index,
          child: const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.drag_handle, size: 20)),
        ),
      ],
    );
  }
}
