import 'dart:collection';
import 'dart:convert' show HtmlEscape, HtmlEscapeMode;

import 'package:flutter/material.dart';
import 'package:highlighting/highlighting.dart' as hl;
import 'package:highlighting/languages/all.dart';
// ignore: implementation_imports
import 'package:highlighting/src/language.dart' show Language;

import 'hcl_language.dart';

/// Syntax highlighting of code blocks with the languages of highlight.js,
/// in GitHub's colours.

/// highlight.js's languages and the ones added here.
final Map<String, Language> _languages = () {
  hl.highlight.registerLanguage(hcl);
  return {...builtinLanguages, hcl.id: hcl};
}();

/// Names code fences use that highlight.js knows by others, or that are
/// near enough to one it has.
const _moreAliases = {
  'zsh': 'bash',
  'fish': 'bash',
  'jsonc': 'json',
  'json5': 'json',
  'vue': 'xml',
  'svelte': 'xml',
  'mjs': 'javascript',
  'cjs': 'javascript',
  'mts': 'typescript',
  'cts': 'typescript',
};

/// Language ids by their ids and aliases, in lower case.
final Map<String, String> _ids = () {
  final ids = <String, String>{};
  for (final MapEntry(:key, :value) in _languages.entries) {
    ids[key.toLowerCase()] = key;
    for (final a in value.aliases) {
      ids.putIfAbsent(a.toLowerCase(), () => key);
    }
  }
  for (final MapEntry(:key, :value) in _moreAliases.entries) {
    ids.putIfAbsent(key, () => value);
  }
  return ids;
}();

/// The id of a language named in a code fence (```js), or null when there
/// is none of that name.
String? languageId(String? name) => name == null || name.isEmpty ? null : _ids[name.toLowerCase()];

/// The name a language is known by, like "C++" for cpp, or null for a
/// name no language has.
String? languageName(String fenceName) {
  final id = languageId(fenceName);
  return id == null ? null : _languages[id]?.name ?? id;
}

/// Every language to choose from for a code block: its id (what goes
/// after the fence), its name and the other names it goes by, by name.
List<({String id, String name, List<String> aliases})> get codeLanguages {
  final out = [
    for (final MapEntry(:key, :value) in _languages.entries)
      (
        id: key,
        name: value.name ?? key,
        aliases: [
          ...value.aliases,
          for (final MapEntry(key: alias, value: of) in _moreAliases.entries)
            if (of == key) alias,
        ],
      ),
  ];
  out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return out;
}

/// Highlighting a long block on every rebuild would lag; recent ones are
/// kept.
final _cache = LinkedHashMap<(String, String), hl.Node?>();

/// The highlighted code as a tree of nodes with highlight.js classes, or
/// null for an unknown language.
hl.Node? _highlight(String code, String? language) {
  final id = languageId(language);
  if (id == null) return null;
  final key = (id, code);
  if (_cache.containsKey(key)) {
    final node = _cache.remove(key);
    return _cache[key] = node;
  }
  hl.Node? node;
  try {
    node = hl.highlight.parse(code, languageId: id).rootNode;
  } catch (_) {
    node = null;
  }
  _cache[key] = node;
  if (_cache.length > 128) _cache.remove(_cache.keys.first);
  return node;
}

/// The code with its parts coloured; plain in [base] for an unknown
/// language.
TextSpan highlightedCode(String code, String? language, TextStyle base, Brightness brightness) {
  final root = _highlight(code, language);
  if (root == null) return TextSpan(text: code, style: base);
  final theme = brightness == Brightness.dark ? _dark : _light;
  InlineSpan span(hl.Node node) {
    if (node.value != null) return TextSpan(text: node.value);
    return TextSpan(
      style: node.className == null ? null : _style(theme, node.className!),
      children: [for (final c in node.children) span(c)],
    );
  }

  return TextSpan(style: base, children: [span(root)]);
}

/// The code's lines, each as flat runs of text with their colours over
/// [base], or null for an unknown language: for the editor, which colours
/// a code block line by line but has to highlight it whole, as strings and
/// comments go on over lines.
List<List<TextSpan>>? highlightedLines(String code, String? language, TextStyle base, Brightness brightness) {
  final root = _highlight(code, language);
  if (root == null) return null;
  final theme = brightness == Brightness.dark ? _dark : _light;
  final lines = <List<TextSpan>>[[]];
  void walk(hl.Node node, TextStyle style) {
    if (node.value case final value?) {
      final parts = value.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) lines.add([]);
        if (parts[i].isNotEmpty) lines.last.add(TextSpan(text: parts[i], style: style));
      }
      return;
    }
    final own = node.className == null ? null : _style(theme, node.className!);
    final s = own == null ? style : style.merge(own);
    for (final c in node.children) {
      walk(c, s);
    }
  }

  walk(root, base);
  return lines;
}

/// The code as HTML with hljs-… classes for [highlightCss], or escaped
/// plain text for an unknown language.
String highlightedHtml(String code, String? language) {
  const escape = HtmlEscape(HtmlEscapeMode.element);
  final root = _highlight(code, language);
  if (root == null) return escape.convert(code);
  final out = StringBuffer();
  void walk(hl.Node node) {
    if (node.value != null) {
      out.write(escape.convert(node.value!));
      return;
    }
    final cls = node.className?.split('.').first.replaceAll(RegExp(r'_+$'), '');
    if (cls != null) out.write('<span class="hljs-$cls">');
    node.children.forEach(walk);
    if (cls != null) out.write('</span>');
  }

  walk(root);
  return out.toString();
}

/// The colours for [highlightedHtml], light.
String get highlightCss => [
  for (final MapEntry(:key, :value) in _light.entries)
    if (!key.contains('.'))
      '.hljs-$key{${[if (value.color case final c?) 'color:${_hex(c)}', if (value.backgroundColor case final c?) 'background:${_hex(c)}', if (value.fontWeight == FontWeight.bold) 'font-weight:bold', if (value.fontStyle == FontStyle.italic) 'font-style:italic'].join(';')}}',
].join('\n');

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// The style of a highlight.js class like "title.function_": its own, or
/// that of the class it is a kind of.
TextStyle? _style(Map<String, TextStyle> theme, String className) {
  var name = className;
  while (true) {
    final s = theme[name] ?? theme[name.replaceAll(RegExp(r'_+$'), '')];
    if (s != null) return s;
    final dot = name.lastIndexOf('.');
    if (dot < 0) return theme[name.split(' ').first];
    name = name.substring(0, dot);
  }
}

Map<String, TextStyle> _theme({
  required Color keyword,
  required Color title,
  required Color constant,
  required Color string,
  required Color builtIn,
  required Color comment,
  required Color tag,
  required Color section,
  required Color bullet,
  required (Color, Color) addition,
  required (Color, Color) deletion,
}) {
  TextStyle c(Color color) => TextStyle(color: color);
  return {
    for (final k in ['keyword', 'doctag', 'template-tag', 'template-variable', 'type', 'variable.language'])
      k: c(keyword),
    for (final k in ['title', 'title.class_', 'title.function_']) k: c(title),
    for (final k in [
      'attr',
      'attribute',
      'literal',
      'meta',
      'number',
      'operator',
      'variable',
      'selector-attr',
      'selector-class',
      'selector-id',
      'property',
    ])
      k: c(constant),
    for (final k in ['regexp', 'string', 'meta.string', 'char']) k: c(string),
    for (final k in ['built_in', 'symbol']) k: c(builtIn),
    for (final k in ['comment', 'code', 'formula']) k: c(comment),
    for (final k in ['name', 'quote', 'selector-tag', 'selector-pseudo', 'tag']) k: c(tag),
    'section': TextStyle(color: section, fontWeight: FontWeight.bold),
    'bullet': c(bullet),
    'emphasis': const TextStyle(fontStyle: FontStyle.italic),
    'strong': const TextStyle(fontWeight: FontWeight.bold),
    'addition': TextStyle(color: addition.$1, backgroundColor: addition.$2),
    'deletion': TextStyle(color: deletion.$1, backgroundColor: deletion.$2),
  };
}

/// highlight.js's github.css.
final _light = _theme(
  keyword: const Color(0xFFD73A49),
  title: const Color(0xFF6F42C1),
  constant: const Color(0xFF005CC5),
  string: const Color(0xFF032F62),
  builtIn: const Color(0xFFE36209),
  comment: const Color(0xFF6A737D),
  tag: const Color(0xFF22863A),
  section: const Color(0xFF005CC5),
  bullet: const Color(0xFF735C0F),
  addition: (const Color(0xFF22863A), const Color(0xFFF0FFF4)),
  deletion: (const Color(0xFFB31D28), const Color(0xFFFFEEF0)),
);

/// highlight.js's github-dark.css.
final _dark = _theme(
  keyword: const Color(0xFFFF7B72),
  title: const Color(0xFFD2A8FF),
  constant: const Color(0xFF79C0FF),
  string: const Color(0xFFA5D6FF),
  builtIn: const Color(0xFFFFA657),
  comment: const Color(0xFF8B949E),
  tag: const Color(0xFF7EE787),
  section: const Color(0xFF1F6FEB),
  bullet: const Color(0xFFF2CC60),
  addition: (const Color(0xFFAFF5B4), const Color(0xFF033A16)),
  deletion: (const Color(0xFFFFDCD7), const Color(0xFF67060C)),
);

/// The font of code and tables: bundled, since the web has no system
/// fonts, with the system's monospace font for what it lacks.
const monoFont = 'NotoSansMono';
const monoFallback = ['monospace', 'Courier'];
