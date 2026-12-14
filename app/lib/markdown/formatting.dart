import '../gen/githeft/v1/githeft.pb.dart' show EditorSettings;
import 'table_editing.dart';

/// What saving does to a note's [text] as its editor [settings] say: tables
/// lined up and bullets written alike (format on save), spaces at line ends
/// removed and the final line break added or removed. The line count stays
/// the same but for the final line break, so the cursor can keep its line.
/// The front matter (with [raw], the whole file) and fenced code keep their
/// tables and bullets.
String tidyNote(String text, EditorSettings settings, {bool raw = false}) {
  var lines = text.split('\n');
  final kept = _keptLines(lines, raw: raw);
  if (settings.formatOnSave) {
    final marker = settings.listMarker;
    if (marker == '-' || marker == '*' || marker == '+') {
      for (var i = 0; i < lines.length; i++) {
        if (kept[i] || _thematicBreak.hasMatch(lines[i])) continue;
        lines[i] = lines[i].replaceFirstMapped(_bullet, (m) => '${m[1]}$marker');
      }
    }
    if (settings.alignTables) {
      lines = lineUpTables(lines.join('\n'), keep: (i) => kept[i]).split('\n');
    }
  }
  if (settings.trimTrailingWhitespace) {
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i], trimmed = line.trimRight();
      if (trimmed.length == line.length) continue;
      // Two spaces before a line break in a paragraph are a line break.
      final hardBreak =
          !kept[i] &&
          line.endsWith('  ') &&
          trimmed.isNotEmpty &&
          i + 1 < lines.length &&
          lines[i + 1].trim().isNotEmpty;
      lines[i] = hardBreak ? '$trimmed  ' : trimmed;
    }
  }
  text = lines.join('\n');
  if (settings.hasFinalNewline() && text.trim().isNotEmpty) {
    text = text.replaceFirst(RegExp(r'\n+$'), '');
    if (settings.finalNewline) text += '\n';
  }
  return text;
}

final _bullet = RegExp(r'^(\s*)[-*+](?=[ \t])');
final _thematicBreak = RegExp(r'^ {0,3}([-*_])([ \t]*\1){2,}[ \t]*$');
final _fence = RegExp(r'^ {0,3}(`{3,}|~{3,})');

/// Which of [lines] are front matter or fenced code.
List<bool> _keptLines(List<String> lines, {required bool raw}) {
  final kept = List.filled(lines.length, false);
  var i = 0;
  if (raw && lines.isNotEmpty && lines.first.trimRight() == '---') {
    final end = lines.indexWhere((l) => l.trimRight() == '---' || l.trimRight() == '...', 1);
    if (end > 0) {
      for (; i <= end; i++) {
        kept[i] = true;
      }
    }
  }
  String? fence;
  for (; i < lines.length; i++) {
    final m = _fence.firstMatch(lines[i]);
    if (fence == null) {
      if (m != null) {
        fence = m[1]!;
        kept[i] = true;
      }
    } else {
      kept[i] = true;
      if (m != null && m[1]![0] == fence[0] && m[1]!.length >= fence.length && lines[i].trim() == m[1]) fence = null;
    }
  }
  return kept;
}

/// Where [offset] in [old] is in [tidied]: on the same line, at the same
/// column or the line's end.
int keepLine(String old, String tidied, int offset) {
  final before = old.substring(0, offset.clamp(0, old.length));
  final line = '\n'.allMatches(before).length;
  final column = before.length - (before.lastIndexOf('\n') + 1);
  var start = 0;
  for (var l = 0; l < line; l++) {
    final next = tidied.indexOf('\n', start);
    if (next < 0) return tidied.length;
    start = next + 1;
  }
  final end = tidied.indexOf('\n', start);
  return start + column.clamp(0, (end < 0 ? tidied.length : end) - start);
}
