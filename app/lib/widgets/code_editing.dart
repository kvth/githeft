import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../gen/githeft/v1/githeft.pb.dart' show EditorSettings;
import '../markdown/code_highlight.dart';

/// Editing text files that are no notes: code and data coloured in their
/// language, indentation kept and changed, tidied as .editorconfig says.

/// Holds the text of a code editor and colours it in [language]; marks
/// ranges like the matches of a search, and keeps the underline of a word
/// being composed on Android's keyboards without losing the colours.
class CodeEditingController extends TextEditingController {
  CodeEditingController({super.text, this.language});

  /// The highlight.js language, or null for plain text.
  final String? language;

  /// Colouring the whole text on every key gets slow above this.
  static const maxHighlighted = 100000;

  List<TextRange> _marks = const [];
  int _current = -1;

  /// Marks [ranges] (sorted); the one at [current] stands out.
  void mark(List<TextRange> ranges, int current) {
    _marks = ranges;
    _current = current;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final base = style ?? const TextStyle();
    final coloured = language != null && text.length <= maxHighlighted;
    final composing = withComposing && value.isComposingRangeValid ? value.composing : null;
    if (!coloured && _marks.isEmpty) {
      return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    }
    final root = coloured
        ? highlightedCode(text, language, base, Theme.of(context).brightness)
        : TextSpan(text: text, style: base);
    return decorateSpan(root, base, [
      for (var i = 0; i < _marks.length; i++)
        (
          _marks[i],
          TextStyle(
            backgroundColor: i == _current
                ? Colors.orange.withValues(alpha: 0.8)
                : Colors.amber.withValues(alpha: 0.35),
          ),
        ),
      if (composing != null) (composing, const TextStyle(decoration: TextDecoration.underline)),
    ]);
  }
}

/// [root] as one flat list of styled runs, with the styles of [overlays]
/// added to the text in their ranges.
TextSpan decorateSpan(TextSpan root, TextStyle base, List<(TextRange, TextStyle)> overlays) {
  final runs = <(String, TextStyle)>[];
  void flatten(InlineSpan span, TextStyle style) {
    if (span is! TextSpan) return;
    final s = span.style == null ? style : style.merge(span.style);
    if (span.text case final t? when t.isNotEmpty) runs.add((t, s));
    for (final c in span.children ?? const <InlineSpan>[]) {
      flatten(c, s);
    }
  }

  flatten(root, base);
  // Where any overlay starts or ends, the runs are cut.
  final cuts = <int>{
    for (final (r, _) in overlays) ...[r.start, r.end],
  }.toList()..sort();
  final out = <InlineSpan>[];
  var pos = 0;
  for (final (text, style) in runs) {
    final start = pos, end = pos + text.length;
    var from = start;
    for (final cut in [...cuts.where((c) => c > start && c < end), end]) {
      var s = style;
      for (final (r, o) in overlays) {
        if (r.start <= from && r.end >= cut && r.end > r.start) s = s.merge(o);
      }
      out.add(TextSpan(text: text.substring(from - start, cut - start), style: s));
      from = cut;
    }
    pos = end;
  }
  return TextSpan(style: base, children: out);
}

/// Starts a new line with the indentation of the one before it, however
/// the line break was typed.
class AutoIndentFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final at = newValue.selection.baseOffset;
    final typedNewline =
        newValue.text.length == oldValue.text.length + 1 &&
        newValue.selection.isCollapsed &&
        oldValue.selection.isCollapsed &&
        oldValue.selection.baseOffset == at - 1 &&
        at > 0 &&
        newValue.text[at - 1] == '\n';
    if (!typedNewline) return newValue;
    final text = newValue.text;
    final lineStart = at >= 2 ? text.lastIndexOf('\n', at - 2) + 1 : 0;
    final indent = RegExp(r'^[ \t]*').stringMatch(text.substring(lineStart, at - 1))!;
    if (indent.isEmpty) return newValue;
    return TextEditingValue(
      text: text.replaceRange(at, at, indent),
      selection: TextSelection.collapsed(offset: at + indent.length),
    );
  }
}

/// What Tab inserts in [text]: what .editorconfig says, else what the file
/// does (tabs, or its smallest indent in spaces), else four spaces, two in
/// YAML.
String indentUnit(String text, EditorSettings? settings, {String? language}) {
  final size = settings?.hasIndentSize() == true && settings!.indentSize > 0 ? settings.indentSize : null;
  if (settings?.hasIndentWithTabs() == true) return settings!.indentWithTabs ? '\t' : ' ' * (size ?? 4);
  var tabs = 0, spaced = 0, smallest = 99;
  for (final line in text.split('\n').take(1000)) {
    if (line.startsWith('\t')) {
      tabs++;
    } else if (line.startsWith(' ') && line.trim().isNotEmpty) {
      final n = line.length - line.trimLeft().length;
      // A single space is mostly alignment, like in block comments.
      if (n >= 2) {
        spaced++;
        smallest = min(smallest, n);
      }
    }
  }
  if (tabs > spaced) return '\t';
  if (size != null) return ' ' * size;
  if (spaced > 0 && smallest <= 8) return ' ' * smallest;
  return ' ' * (language == 'yaml' ? 2 : 4);
}

/// Indents the lines of the selection by [unit], or with [out] takes one
/// level away. A cursor without a selection gets [unit] inserted where it
/// is when indenting.
TextEditingValue indentLines(TextEditingValue value, String unit, {bool out = false}) {
  final sel = value.selection;
  if (!sel.isValid) return value;
  final text = value.text;
  if (sel.isCollapsed && !out) {
    return TextEditingValue(
      text: text.replaceRange(sel.start, sel.end, unit),
      selection: TextSelection.collapsed(offset: sel.start + unit.length),
    );
  }
  int lineStart(int pos) => pos == 0 ? 0 : text.lastIndexOf('\n', pos - 1) + 1;
  final first = lineStart(sel.start);
  // A selection that ends at the start of a line leaves that line alone.
  var lastEnd = sel.end > sel.start && lineStart(sel.end) == sel.end ? sel.end - 1 : sel.end;
  final nl = text.indexOf('\n', lastEnd);
  lastEnd = nl < 0 ? text.length : nl;
  final lines = text.substring(first, lastEnd).split('\n');
  final width = unit == '\t' ? 4 : unit.length;
  var firstDelta = 0, total = 0;
  final changed = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    String next;
    if (out) {
      final m = RegExp('^(\\t| {1,$width})').stringMatch(line) ?? '';
      next = line.substring(m.length);
    } else {
      next = line.isEmpty && lines.length > 1 ? line : unit + line;
    }
    if (i == 0) firstDelta = next.length - line.length;
    total += next.length - line.length;
    changed.add(next);
  }
  final newText = text.replaceRange(first, lastEnd, changed.join('\n'));
  int moved(int pos, int delta) => max(first, pos + delta);
  return TextEditingValue(
    text: newText,
    selection: sel.isCollapsed
        ? TextSelection.collapsed(offset: moved(sel.start, firstDelta))
        : TextSelection(
            baseOffset: sel.baseOffset <= sel.extentOffset ? moved(sel.start, firstDelta) : sel.end + total,
            extentOffset: sel.baseOffset <= sel.extentOffset ? sel.end + total : moved(sel.start, firstDelta),
          ),
  );
}

/// [text] as .editorconfig wants it saved: spaces at line ends removed and
/// the final line break added or removed, only where it says so.
String tidyText(String text, EditorSettings? settings) {
  if (settings == null) return text;
  var out = text;
  if (settings.hasTrimTrailingWhitespace() && settings.trimTrailingWhitespace) {
    out = out.replaceAll(RegExp(r'[ \t]+$', multiLine: true), '');
  }
  if (settings.hasFinalNewline() && out.isNotEmpty) {
    if (!settings.finalNewline) {
      out = out.replaceFirst(RegExp(r'\n+$'), '');
    } else if (!out.endsWith('\n')) {
      out = '$out\n';
    }
  }
  return out;
}
