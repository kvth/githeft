import 'package:flutter/widgets.dart' show StringCharacters;

/// How long a text is, as word processors count: words (a run of
/// letters and digits, with ' and - inside; each Chinese or Japanese
/// character on its own), characters with and without spaces, lines and
/// paragraphs. A front matter at the start does not count.
class TextCount {
  const TextCount({
    required this.words,
    required this.characters,
    required this.charactersNoSpaces,
    required this.lines,
    required this.paragraphs,
  });

  factory TextCount.of(String text) {
    final body = _withoutFrontMatter(text);
    var words = 0;
    for (final m in _word.allMatches(body)) {
      final w = m.group(0)!;
      final cjk = _cjk.allMatches(w).length;
      // A run of CJK characters is as many words; the rest of it one.
      words += cjk + (w.replaceAll(_cjk, '').isEmpty ? 0 : 1);
    }
    final chars = body.characters;
    var spaces = 0;
    for (final c in chars) {
      if (c.trim().isEmpty) spaces++;
    }
    final trimmed = body.trimRight();
    return TextCount(
      words: words,
      characters: chars.length,
      charactersNoSpaces: chars.length - spaces,
      lines: trimmed.isEmpty ? 0 : '\n'.allMatches(trimmed).length + 1,
      paragraphs: trimmed.isEmpty ? 0 : trimmed.split(RegExp(r'\n[ \t]*\n')).where((p) => p.trim().isNotEmpty).length,
    );
  }

  final int words, characters, charactersNoSpaces, lines, paragraphs;

  /// Minutes to read it, at 200 words a minute; at least one with words.
  int get readingMinutes => words == 0 ? 0 : (words / 200).ceil();

  static final _word = RegExp(r"[\p{L}\p{N}\p{M}_]+(?:['’\-.][\p{L}\p{N}\p{M}_]+)*", unicode: true);
  static final _cjk = RegExp(r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]', unicode: true);

  static String _withoutFrontMatter(String text) {
    if (!text.startsWith('---')) return text;
    final m = RegExp(r'^---[ \t]*\r?\n[\s\S]*?\r?\n(?:---|\.\.\.)[ \t]*(?:\r?\n|$)').firstMatch(text);
    return m == null ? text : text.substring(m.end);
  }
}

/// "1 word", "2 words".
String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : many ?? '${one}s'}';
