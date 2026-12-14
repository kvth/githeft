/// Editing a .githeft.yaml as text: finding the setting on a line (also a
/// commented-out one, as the templates have them), setting its value, and
/// adding settings in their sections.
library;

final _keyLine = RegExp(r'^(\s*)([A-Za-z][\w]*)\s*:(.*)$');

/// A setting on a line of the text.
class SettingLine {
  SettingLine(this.key, this.start, this.end, this.commented, this.value);

  /// Like "editor.listMarker", with the sections it is in.
  final String key;

  /// The line in the text, without its line break.
  final int start, end;

  /// Behind a # (a recommendation of the template).
  final bool commented;

  /// The value as written, comments included.
  final String value;
}

/// The line's text without a leading "# ", and whether it had one.
(String, bool) _uncommented(String line) {
  final t = line.trimLeft();
  if (!t.startsWith('#')) return (line, false);
  final rest = t.substring(1);
  return (rest.startsWith(' ') ? rest.substring(1) : rest, true);
}

/// The setting on the line of [offset] in [text], or null.
SettingLine? settingAt(String text, int offset) {
  offset = offset.clamp(0, text.length);
  final start = offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  var end = text.indexOf('\n', offset);
  if (end < 0) end = text.length;
  final (line, commented) = _uncommented(text.substring(start, end));
  final m = _keyLine.firstMatch(line);
  if (m == null) return null;
  final keys = [m[2]!];
  var indent = m[1]!.length;
  // The sections above it: lines less indented, commented alike.
  var at = start;
  while (indent > 0 && at > 0) {
    final lineEnd = at - 1;
    at = text.lastIndexOf('\n', lineEnd - 1) + 1;
    final (above, aboveCommented) = _uncommented(text.substring(at, lineEnd));
    if (above.trim().isEmpty || aboveCommented != commented) continue;
    final a = _keyLine.firstMatch(above);
    if (a == null) continue;
    if (a[1]!.length < indent) {
      keys.insert(0, a[2]!);
      indent = a[1]!.length;
    }
  }
  return SettingLine(keys.join('.'), start, end, commented, m[3]!.trim());
}

/// [text] with [line] set to [value] (YAML) and no longer commented out,
/// and where its value ends.
(String, int) setSetting(String text, SettingLine line, String value) {
  final (raw, _) = _uncommented(text.substring(line.start, line.end));
  final m = _keyLine.firstMatch(raw)!;
  final replaced = '${m[1]}${m[2]}: $value';
  return (text.replaceRange(line.start, line.end, replaced), line.start + replaced.length);
}

/// [text] with [line] no longer commented out, nor the sections it is in.
String uncommentSetting(String text, SettingLine line) {
  if (!line.commented) return text;
  final lines = text.split('\n');
  var index = '\n'.allMatches(text.substring(0, line.start)).length;
  var indent = _keyLine.firstMatch(_uncommented(lines[index]).$1)![1]!.length;
  lines[index] = _uncommented(lines[index]).$1;
  for (var i = index - 1; i >= 0 && indent > 0; i--) {
    final (above, commented) = _uncommented(lines[i]);
    final a = _keyLine.firstMatch(above);
    if (!commented || a == null || a[1]!.length >= indent) continue;
    lines[i] = above;
    indent = a[1]!.length;
  }
  return lines.join('\n');
}

/// [text] with the setting [key] (like "editor.formatOnSave") added as
/// `key: value`: below the line of its section if there is one (not
/// commented out), else at the end with its sections. Returns the text and
/// where the value ends, or the end of the existing setting's line when it
/// is there already.
(String, int) addSetting(String text, String key, String value) {
  final parts = key.split('.');
  // Where each existing, uncommented section and setting is.
  final lines = text.split('\n');
  var offset = 0;
  final found = <String, ({int line, int indent})>{};
  final stack = <(String, int)>[];
  for (var i = 0; i < lines.length; i++) {
    final m = _keyLine.firstMatch(lines[i]);
    if (m != null && !lines[i].trimLeft().startsWith('#')) {
      final indent = m[1]!.length;
      stack.removeWhere((e) => e.$2 >= indent);
      stack.add((m[2]!, indent));
      found[stack.map((e) => e.$1).join('.')] = (line: i, indent: indent);
    }
  }
  if (found[key] case final f?) {
    for (var i = 0; i <= f.line; i++) {
      offset += lines[i].length + 1;
    }
    return (text, offset - 1);
  }
  // The deepest section that is there.
  var depth = parts.length - 1;
  while (depth > 0 && found[parts.take(depth).join('.')] == null) {
    depth--;
  }
  if (depth == 0) {
    final body = StringBuffer();
    for (var d = 0; d < parts.length; d++) {
      body.write('${'  ' * d}${parts[d]}:');
      if (d < parts.length - 1) body.write('\n');
    }
    final insert = '$body $value';
    // At the end, after a blank line when the text does not end in one.
    final trimmed = text.replaceFirst(RegExp(r'\n*$'), '');
    final lead = trimmed.isEmpty ? '' : '$trimmed\n';
    text = '$lead$insert\n';
    return (text, lead.length + insert.length);
  }
  final section = found[parts.take(depth).join('.')]!;
  // After the section's last line (a line indented no more than the section
  // ends it), indented as its first setting is.
  var last = section.line;
  int? childIndent;
  for (var i = section.line + 1; i < lines.length; i++) {
    final l = lines[i];
    if (l.trim().isEmpty) continue;
    final indent = l.length - l.trimLeft().length;
    if (indent <= section.indent) break;
    if (!l.trimLeft().startsWith('#')) childIndent ??= indent;
    last = i;
  }
  final step = (childIndent ?? section.indent + 2) - section.indent;
  final buf = StringBuffer();
  for (var d = depth; d < parts.length; d++) {
    buf.write('${' ' * (section.indent + step * (d - depth + 1))}${parts[d]}:');
    if (d < parts.length - 1) buf.write('\n');
  }
  final insert = '$buf $value';
  lines.insert(last + 1, insert);
  var at = 0;
  for (var i = 0; i <= last + 1; i++) {
    at += lines[i].length + 1;
  }
  return (lines.join('\n'), at - 1);
}
