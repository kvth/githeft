import 'package:flutter/services.dart' show TextEditingValue, TextRange, TextSelection;

/// Editing Markdown tables in the text: finding the table around the
/// cursor, moving between its cells, adding, removing, moving and sorting
/// rows and columns, and lining up its pipes.

/// Column alignment, as the delimiter row writes it: ---, :--, :-: or --:.
enum ColumnAlign { none, left, center, right }

final _delimiterCell = RegExp(r'^:?-+:?$');

/// The cells of a table row, split at the pipes that are not escaped.
List<String> _cells(String line) {
  var s = line.trim();
  if (s.startsWith('|')) s = s.substring(1);
  if (s.endsWith('|') && !s.endsWith(r'\|')) s = s.substring(0, s.length - 1);
  final cells = <String>[];
  var cell = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (s[i] == '\\' && i + 1 < s.length) {
      cell.write(s.substring(i, i + 2));
      i++;
    } else if (s[i] == '|') {
      cells.add(cell.toString().trim());
      cell = StringBuffer();
    } else {
      cell.write(s[i]);
    }
  }
  cells.add(cell.toString().trim());
  return cells;
}

bool _hasPipe(String line) => RegExp(r'(^|[^\\])\|').hasMatch(line);

bool _isDelimiter(String line) {
  if (!_hasPipe(line) && !line.contains('-')) return false;
  final cells = _cells(line);
  return cells.isNotEmpty && cells.every((c) => _delimiterCell.hasMatch(c));
}

/// A table in a text, with the cell the cursor is in.
class MarkdownTable {
  MarkdownTable._(this.start, this.end, this.rows, this.aligns, this.row, this.column);

  /// Where the table is in the text: from the start of its first line to
  /// the end of its last one (without the line break).
  final int start, end;

  /// The cells, the header row first; the delimiter row is in [aligns].
  final List<List<String>> rows;
  final List<ColumnAlign> aligns;

  /// The cell of the cursor; the delimiter row counts as the header.
  int row, column;

  int get columns => aligns.length;

  /// The table around [offset] in [text], or null when it is in none.
  static MarkdownTable? at(String text, int offset) {
    // Most lines are no table rows: find out without splitting the text.
    final lineStart = offset <= 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
    final lineEnd = text.indexOf('\n', offset.clamp(0, text.length));
    final current = text.substring(lineStart, lineEnd < 0 ? text.length : lineEnd);
    if (!_hasPipe(current) && !_isDelimiter(current)) return null;
    final lines = text.split('\n');
    final starts = <int>[];
    var pos = 0;
    for (final l in lines) {
      starts.add(pos);
      pos += l.length + 1;
    }
    var line = starts.lastIndexWhere((s) => s <= offset);
    if (line < 0 || !_hasPipe(lines[line]) && !_isDelimiter(lines[line])) return null;
    var first = line, last = line;
    while (first > 0 && lines[first - 1].trim().isNotEmpty && _hasPipe(lines[first - 1])) {
      first--;
    }
    while (last + 1 < lines.length && lines[last + 1].trim().isNotEmpty && _hasPipe(lines[last + 1])) {
      last++;
    }
    // The header is the line above the delimiter row; lines above it are
    // not part of the table.
    var delimiter = -1;
    for (var i = first + 1; i <= last; i++) {
      if (_isDelimiter(lines[i])) {
        delimiter = i;
        break;
      }
    }
    if (delimiter < 0 || line < delimiter - 1) return null;
    first = delimiter - 1;
    final aligns = [
      for (final c in _cells(lines[delimiter]))
        c.startsWith(':') && c.endsWith(':')
            ? ColumnAlign.center
            : c.endsWith(':')
            ? ColumnAlign.right
            : c.startsWith(':')
            ? ColumnAlign.left
            : ColumnAlign.none,
    ];
    final rows = [
      for (var i = first; i <= last; i++)
        if (i != delimiter) _cells(lines[i]),
    ];
    final columns = [aligns.length, ...rows.map((r) => r.length)].reduce((a, b) => a > b ? a : b);
    while (aligns.length < columns) {
      aligns.add(ColumnAlign.none);
    }
    for (final r in rows) {
      while (r.length < columns) {
        r.add('');
      }
    }
    final row = line <= delimiter ? 0 : line - first - 1;
    // The column: the pipes before the cursor, the leading one not counted.
    final before = lines[line].substring(0, (offset - starts[line]).clamp(0, lines[line].length));
    var pipes = RegExp(r'(^|[^\\])\|').allMatches(before).length;
    if (lines[line].trimLeft().startsWith('|')) pipes--;
    final column = pipes.clamp(0, columns - 1);
    return MarkdownTable._(starts[first], starts[last] + lines[last].length, rows, aligns, row, column);
  }

  /// The table written out with its columns lined up, and where each
  /// cell's text starts in it.
  (String, List<List<int>>) _format() {
    final widths = List.filled(columns, 3);
    for (final r in rows) {
      for (var c = 0; c < columns; c++) {
        if (r[c].length > widths[c]) widths[c] = r[c].length;
      }
    }
    final out = StringBuffer();
    final cellStarts = <List<int>>[];

    /// The spaces before a cell's text.
    int lead(String s, int width, ColumnAlign align) => switch (align) {
      ColumnAlign.right => width - s.length,
      ColumnAlign.center => (width - s.length) ~/ 2,
      _ => 0,
    };

    void writeRow(List<String> cells, {bool delimiter = false}) {
      final starts = <int>[];
      out.write('|');
      for (var c = 0; c < columns; c++) {
        out.write(' ');
        if (delimiter) {
          final w = widths[c];
          out.write(switch (aligns[c]) {
            ColumnAlign.none => '-' * w,
            ColumnAlign.left => ':${'-' * (w - 1)}',
            ColumnAlign.center => ':${'-' * (w - 2)}:',
            ColumnAlign.right => '${'-' * (w - 1)}:',
          });
        } else {
          final before = lead(cells[c], widths[c], aligns[c]);
          starts.add(out.length + before);
          out.write('${' ' * before}${cells[c]}${' ' * (widths[c] - cells[c].length - before)}');
        }
        out.write(' |');
      }
      if (!delimiter) cellStarts.add(starts);
    }

    for (var r = 0; r < rows.length; r++) {
      if (r > 0) out.write('\n');
      writeRow(rows[r]);
      if (r == 0) {
        out.write('\n');
        writeRow(const [], delimiter: true);
      }
    }
    return (out.toString(), cellStarts);
  }

  /// [text] with this table put in its place, lined up, and the cell at
  /// [row] and [column] selected (or the cursor at its start when empty).
  TextEditingValue applyTo(String text) {
    final (table, starts) = _format();
    final r = row.clamp(0, rows.length - 1), c = column.clamp(0, columns - 1);
    final at = start + starts[r][c];
    final length = rows[r][c].length;
    return TextEditingValue(
      text: text.replaceRange(start, end, table),
      selection: TextSelection(baseOffset: at, extentOffset: at + length),
    );
  }

  /// The next cell, or the previous one with [back]; after the last cell
  /// comes a new row.
  void step({bool back = false}) {
    if (back) {
      if (column > 0) {
        column--;
      } else if (row > 0) {
        row--;
        column = columns - 1;
      }
      return;
    }
    if (column < columns - 1) {
      column++;
      return;
    }
    if (row == rows.length - 1) rows.add(List.filled(columns, ''));
    row++;
    column = 0;
  }

  /// Adds an empty row below the cursor's, or above it; never above the
  /// header.
  void insertRow({bool above = false}) {
    final at = above && row > 0 ? row : row + 1;
    rows.insert(at, List.filled(columns, ''));
    row = at;
  }

  /// Removes the cursor's row; the header row stays.
  void deleteRow() {
    if (row == 0) return;
    rows.removeAt(row);
    if (row >= rows.length) row = rows.length - 1;
  }

  /// Adds an empty column right of the cursor's, or left of it.
  void insertColumn({bool left = false}) {
    final at = left ? column : column + 1;
    for (final r in rows) {
      r.insert(at, '');
    }
    aligns.insert(at, ColumnAlign.none);
    column = at;
  }

  /// Removes the cursor's column; the last one stays.
  void deleteColumn() {
    if (columns == 1) return;
    for (final r in rows) {
      r.removeAt(column);
    }
    aligns.removeAt(column);
    if (column >= columns) column = columns - 1;
  }

  /// Aligns the cursor's column the next way: left, centred, right, none.
  void cycleAlign() {
    aligns[column] = ColumnAlign.values[(aligns[column].index + 1) % ColumnAlign.values.length];
  }

  /// Moves the cursor's row one up, or down; the header row stays first.
  void moveRow({bool up = false}) {
    final to = up ? row - 1 : row + 1;
    if (row == 0 || to < 1 || to >= rows.length) return;
    rows.insert(to, rows.removeAt(row));
    row = to;
  }

  /// Moves the cursor's column one to the left, or to the right.
  void moveColumn({bool left = false}) {
    final to = left ? column - 1 : column + 1;
    if (to < 0 || to >= columns) return;
    for (final r in rows) {
      r.insert(to, r.removeAt(column));
    }
    aligns.insert(to, aligns.removeAt(column));
    column = to;
  }

  /// Sorts the rows below the header by the cursor's column, as
  /// [sortByCell] does; the cursor stays in its row.
  void sort({bool descending = false}) {
    final current = rows[row];
    final c = column;
    rows.replaceRange(1, rows.length, sortByCell(rows.sublist(1), (r) => plainCell(r[c]), descending: descending));
    row = rows.indexOf(current);
  }
}

/// [items] sorted by the text of a cell of each, as [compareCells] compares
/// them, the other way round with [descending]. Empty cells come last
/// either way, and items with equal cells keep their order, so sorting by
/// one column and then another sorts by both.
List<T> sortByCell<T>(List<T> items, String Function(T item) cell, {bool descending = false}) {
  final keyed = [for (var i = 0; i < items.length; i++) (i, items[i], cell(items[i]).trim())];
  keyed.sort((a, b) {
    if (a.$3.isEmpty != b.$3.isEmpty) return a.$3.isEmpty ? 1 : -1;
    final c = compareCells(a.$3, b.$3);
    return c != 0 ? (descending ? -c : c) : a.$1 - b.$1;
  });
  return [for (final k in keyed) k.$2];
}

/// The text of a cell as it reads: links as their text, without emphasis,
/// code marks and escapes.
String plainCell(String cell) => cell
    .replaceAllMapped(RegExp(r'!?\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!)
    .replaceAll(RegExp(r'\*|~~|==|`|^_+|_+$'), '')
    .replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!)
    .trim();

/// A number with its sign, currency or unit: -5, €1,200.50, 3,5 kg, 12 %.
final _number = RegExp(
  r'^([+-]?)\s*\p{Sc}?\s*([+-]?)(\d{1,3}(?:[,\u2019\u00a0 ]\d{3})+|\d+)(?:[.,](\d+))?\s*(?:%|\p{Sc}|\p{L}{1,4}\.?)?$',
  unicode: true,
);

double? _numberValue(String s) {
  final m = _number.firstMatch(s);
  if (m == null) return null;
  final whole = m[3]!.replaceAll(RegExp(r'\D'), '');
  final value = double.parse('$whole.${m[4] ?? '0'}');
  return m[1] == '-' || m[2] == '-' ? -value : value;
}

/// Compares two cells the way they read: numbers by their value (with a
/// sign, decimals, thousands separators, a currency or a unit), before
/// text; text with the numbers in it by their value too, so that item 9
/// comes before item 10 and dates and versions sort right, and letters
/// regardless of their case.
int compareCells(String a, String b) {
  final x = _numberValue(a), y = _numberValue(b);
  if (x != null && y != null) {
    final c = x.compareTo(y);
    if (c != 0) return c;
  } else if (x != null || y != null) {
    return x != null ? -1 : 1;
  }
  return _compareNatural(a.toLowerCase(), b.toLowerCase());
}

final _chunk = RegExp(r'\d+|\D+');

/// Compares text piece by piece, the runs of digits by their value.
int _compareNatural(String a, String b) {
  final x = [for (final m in _chunk.allMatches(a)) m[0]!];
  final y = [for (final m in _chunk.allMatches(b)) m[0]!];
  for (var i = 0; i < x.length && i < y.length; i++) {
    final p = x[i], q = y[i];
    int c;
    if (_isDigit(p) && _isDigit(q)) {
      final u = p.replaceFirst(RegExp(r'^0+(?=\d)'), ''), v = q.replaceFirst(RegExp(r'^0+(?=\d)'), '');
      c = u.length != v.length ? u.length - v.length : u.compareTo(v);
    } else {
      c = p.compareTo(q);
    }
    if (c != 0) return c;
  }
  return x.length - y.length;
}

bool _isDigit(String s) => s.codeUnitAt(0) >= 0x30 && s.codeUnitAt(0) <= 0x39;

/// [value], after the user changed [old] into it, with the cursor's table
/// kept lined up: what is typed into a cell takes the place of the spaces
/// that pad it, and what is deleted leaves spaces behind, so that the pipes
/// stay where they are. When a cell outgrows its column, the table is lined
/// up anew. Edits of pipes and line breaks, of the delimiter row and of
/// cells that no pipe closes yet are left as they are.
TextEditingValue keepTableAligned(TextEditingValue old, TextEditingValue value) {
  final a = old.text, b = value.text;
  if (a == b) return value;
  // What changed, ending at the cursor: typing a space next to others
  // then counts as typed where the cursor is.
  final cursor = value.selection.baseOffset;
  if (cursor < 0) return value;
  var p = 0;
  while (p < a.length && p < cursor && a.codeUnitAt(p) == b.codeUnitAt(p)) {
    p++;
  }
  var s = 0;
  while (s < a.length - p &&
      s < b.length - cursor &&
      a.codeUnitAt(a.length - 1 - s) == b.codeUnitAt(b.length - 1 - s)) {
    s++;
  }
  final removed = a.substring(p, a.length - s), inserted = b.substring(p, b.length - s);
  if (RegExp(r'[\n|\\]').hasMatch(removed + inserted)) return value;
  final delta = inserted.length - removed.length;
  if (delta == 0) return value;
  final editEnd = p + inserted.length;
  final lineStart = p == 0 ? 0 : b.lastIndexOf('\n', p - 1) + 1;
  var lineEnd = b.indexOf('\n', p);
  if (lineEnd < 0) lineEnd = b.length;
  final line = b.substring(lineStart, lineEnd);
  if (_isDelimiter(line)) return value;
  // The pipes around the edited cell.
  final pipes = [for (final m in RegExp(r'(?<!\\)\|').allMatches(line)) lineStart + m.start];
  final close = pipes.where((i) => i >= editEnd).firstOrNull;
  if (close == null) return value;
  final open = pipes.lastWhere((i) => i < p, orElse: () => lineStart - 1);
  if (cursor <= open || cursor > close) return value;
  final table = MarkdownTable.at(b, editEnd);
  if (table == null) return value;
  final right = table.aligns[table.column] == ColumnAlign.right;

  /// [value] with [count] spaces put in at [at], or taken out there when
  /// negative, and the selection moved along.
  TextEditingValue pad(int at, int count) {
    int move(int i) => i < at ? i : i + count;
    final sel = value.selection, comp = value.composing;
    return TextEditingValue(
      text: count > 0 ? b.replaceRange(at, at, ' ' * count) : b.replaceRange(at, at - count, ''),
      selection: sel.copyWith(baseOffset: move(sel.baseOffset), extentOffset: move(sel.extentOffset)),
      composing: comp.isValid ? TextRange(start: move(comp.start), end: move(comp.end)) : comp,
    );
  }

  // Right aligned cells are padded before their text, the others after it.
  if (delta < 0) return pad(right ? open + 1 : close, -delta);
  var spaces = 0;
  if (right) {
    while (open + 1 + spaces < p && b[open + 1 + spaces] == ' ') {
      spaces++;
    }
  } else {
    while (close - 1 - spaces >= editEnd && b[close - 1 - spaces] == ' ') {
      spaces++;
    }
  }
  // One space stays between the text and the pipe.
  if (spaces > delta) return pad(right ? open + 1 : close - delta, -delta);
  // Lining up would drop spaces typed at the end of the text.
  if (inserted.trim().isEmpty) return value;
  final cell = b.substring(open + 1, close);
  final inText = (cursor - (open + 1) - (cell.length - cell.trimLeft().length)).clamp(0, cell.trim().length);
  final (text, starts) = table._format();
  final at = table.start + starts[table.row][table.column] + inText;
  final comp = value.composing;
  return TextEditingValue(
    text: b.replaceRange(table.start, table.end, text),
    selection: TextSelection.collapsed(offset: at),
    composing: comp.isValid && comp.end <= cursor && comp.start > open
        ? TextRange(start: at - (cursor - comp.start), end: at - (cursor - comp.end))
        : TextRange.empty,
  );
}

/// [value] with the table around [offset] lined up, or null when there is
/// no table there or it is lined up already. A cursor in the table stays
/// at its place in its cell's text, at the start or end of its row, one
/// after the table moves along.
TextEditingValue? lineUpTableAt(TextEditingValue value, int offset) {
  final text = value.text;
  final t = MarkdownTable.at(text, offset);
  if (t == null) return null;
  final (table, starts) = t._format();
  if (text.substring(t.start, t.end) == table) return null;
  final newLines = table.split('\n');

  int move(int i) {
    if (i <= t.start) return i;
    if (i > t.end) return i + table.length - (t.end - t.start);
    final lineStart = text.lastIndexOf('\n', i - 1) + 1;
    final lineEnd = text.indexOf('\n', lineStart);
    final line = text.substring(lineStart, lineEnd < 0 || lineEnd > t.end ? t.end : lineEnd);
    final index = '\n'.allMatches(text.substring(t.start, lineStart)).length;
    var newStart = t.start;
    for (var l = 0; l < index; l++) {
      newStart += newLines[l].length + 1;
    }
    final at = i - lineStart;
    final trimmed = line.trimRight();
    if (index == 1) return newStart + at.clamp(0, newLines[1].length);
    if (at == 0) return newStart;
    if (at >= trimmed.length && trimmed.endsWith('|') && !trimmed.endsWith(r'\|')) {
      return newStart + newLines[index].length;
    }
    final pipes = [for (final m in RegExp(r'(?<!\\)\|').allMatches(line)) m.start];
    final open = pipes.lastWhere((p) => p < at, orElse: () => -1);
    final close = pipes.where((p) => p >= at).firstOrNull ?? line.length;
    final cell = line.substring(open + 1, close);
    final inText = (at - (open + 1) - (cell.length - cell.trimLeft().length)).clamp(0, cell.trim().length);
    final column = MarkdownTable.at(text, i)!.column;
    return t.start + starts[index == 0 ? 0 : index - 1][column] + inText;
  }

  final sel = value.selection;
  return TextEditingValue(
    text: text.replaceRange(t.start, t.end, table),
    selection: sel.isValid ? sel.copyWith(baseOffset: move(sel.baseOffset), extentOffset: move(sel.extentOffset)) : sel,
  );
}

/// A new table to insert, with [columns] columns and [rows] empty rows.
String newTable({int columns = 3, int rows = 2}) {
  final header = '| ${[for (var c = 1; c <= columns; c++) 'Column $c'].join(' | ')} |';
  final delimiter = '| ${List.filled(columns, '--------').join(' | ')} |';
  final row = '| ${List.filled(columns, '        ').join(' | ')} |';
  return [header, delimiter, for (var r = 0; r < rows; r++) row].join('\n');
}

/// [text] with every table lined up, but those starting on a line that
/// [keep] says to leave as it is.
String lineUpTables(String text, {bool Function(int line)? keep}) {
  var lines = text.split('\n');
  var start = 0;
  for (var i = 0; i + 1 < lines.length; i++) {
    final line = lines[i];
    if ((keep?.call(i) ?? false) || !_hasPipe(line) || !_isDelimiter(lines[i + 1])) {
      start += line.length + 1;
      continue;
    }
    final t = MarkdownTable.at(text, start);
    if (t == null || t.start != start) {
      start += line.length + 1;
      continue;
    }
    final (table, _) = t._format();
    text = text.replaceRange(t.start, t.end, table);
    lines = text.split('\n');
    // On after the table, whose lines stay as many.
    final rows = '\n'.allMatches(table).length;
    for (var j = i; j <= i + rows; j++) {
      start += lines[j].length + 1;
    }
    i += rows;
  }
  return text;
}
