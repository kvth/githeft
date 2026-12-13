import 'package:flutter/services.dart' show TextEditingValue, TextSelection;

/// Editing Markdown tables in the text: finding the table around the
/// cursor, moving between its cells, adding and removing rows and columns,
/// and lining up its pipes.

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
}

/// A new table to insert, with [columns] columns and [rows] empty rows.
String newTable({int columns = 3, int rows = 2}) {
  final header = '| ${[for (var c = 1; c <= columns; c++) 'Column $c'].join(' | ')} |';
  final delimiter = '| ${List.filled(columns, '--------').join(' | ')} |';
  final row = '| ${List.filled(columns, '        ').join(' | ')} |';
  return [header, delimiter, for (var r = 0; r < rows; r++) row].join('\n');
}
