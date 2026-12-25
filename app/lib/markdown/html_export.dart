import 'dart:convert';

import 'package:markdown/markdown.dart' as md;

import '../platform/audio_files.dart';
import 'code_highlight.dart';
import 'syntax.dart';

/// A note as a web page of its own, to save or print: the rendered text
/// with its images inside, highlighted code, the table of contents, folded
/// sections and the front matter as a table. Math is set by KaTeX, which
/// the page loads from a CDN.

/// Loads an image the note links to by a relative path; returns its bytes
/// and MIME type, or null to leave the link as it is.
typedef ImageLoader = Future<(List<int>, String)?> Function(String src);

const _escape = HtmlEscape(HtmlEscapeMode.element);
const _escapeAttr = HtmlEscape(HtmlEscapeMode.attribute);

/// The page for the note [title] with [body] (Markdown without front
/// matter) and its [frontMatter]. With [print], the page opens the print
/// dialog once it has loaded.
Future<String> noteHtml({
  required String title,
  required String body,
  String? frontMatter,
  required ImageLoader loadImage,
  bool print = false,
}) async {
  final parsed = parseMarkdown(body, encodeHtml: true);
  var math = false;
  final images = <md.Element>[];

  List<md.Node> convert(List<md.Node> nodes, List<Heading> headings) {
    final out = <md.Node>[];
    for (final node in nodes) {
      if (node is! md.Element) {
        out.add(node);
        continue;
      }
      switch (customKind(node)) {
        case 'anchor':
          continue;
        case 'math':
          math = true;
          out.add(_raw('div', _escape.convert(node.attributes['tex']!), cls: 'math display'));
          continue;
        case 'toc':
          out.add(_toc(headings));
          continue;
        case 'details':
          final inner = parseMarkdown(node.attributes['body'] ?? '', encodeHtml: true);
          out.add(
            md.Element('details', [
              md.Element('summary', [md.Text(_escape.convert(node.attributes['summary'] ?? 'Details'))]),
              ...convert(inner.nodes, inner.headings),
            ])..attributes.addAll({if (node.attributes['open'] == 'open') 'open': ''}),
          );
          continue;
      }
      switch (node.tag) {
        case 'math':
          math = true;
          out.add(_raw('span', _escape.convert(node.attributes['tex']!), cls: 'math'));
          continue;
        case 'pre':
          final code = node.children?.firstOrNull;
          final cls = code is md.Element ? code.attributes['class'] ?? '' : '';
          final language = cls.startsWith('language-') ? cls.substring(9) : null;
          final text = _unescape(node.textContent).replaceFirst(RegExp(r'\n$'), '');
          if (language == 'math') {
            math = true;
            out.add(_raw('div', _escape.convert(text), cls: 'math display'));
          } else {
            out.add(
              md.Element('pre', [
                _raw('code', highlightedHtml(text, language), cls: language == null ? null : 'language-$language'),
              ]),
            );
          }
          continue;
        case 'a':
          final href = node.attributes['href'] ?? '';
          if (href.startsWith('wiki:')) {
            out.add(md.Element('span', convert(node.children ?? [], headings))..attributes['class'] = 'wikilink');
            continue;
          }
          // Links to headings by their text: [[#My heading]], [x](#My heading).
          if (href.startsWith('#')) {
            if (parsed.resolve(href.substring(1)) case final id?) node.attributes['href'] = '#$id';
          }
        case 'img':
          final src = node.attributes['src'] ?? '';
          if (isAudioName(Uri.tryParse(src)?.path ?? src)) {
            // A voice note plays in the page.
            final alt = node.attributes['alt'] ?? '';
            final audio = md.Element('audio', [md.Text(_escape.convert(alt))])
              ..attributes.addAll({'controls': '', 'src': src, 'title': alt});
            images.add(audio);
            out.add(audio);
            continue;
          }
          images.add(node);
      }
      final children = node.children;
      out.add(
        children == null
            ? node
            : (md.Element(node.tag, convert(children, headings))
                ..attributes.addAll(node.attributes)
                ..generatedId = node.generatedId),
      );
    }
    return out;
  }

  final nodes = convert(parsed.nodes, parsed.headings);
  for (final img in images) {
    final src = img.attributes['src'] ?? '';
    final uri = Uri.tryParse(src);
    if (uri == null || uri.hasScheme) continue;
    try {
      final path = Uri.decodeComponent(uri.path);
      final loaded = await loadImage(path);
      final type = img.tag == 'audio' ? audioMimeType(path) : loaded?.$2;
      if (loaded != null) img.attributes['src'] = 'data:$type;base64,${base64Encode(loaded.$1)}';
    } catch (_) {
      // The link stays as it is.
    }
  }

  final page = StringBuffer()
    ..writeln('<!DOCTYPE html>')
    ..writeln('<html><head><meta charset="utf-8">')
    ..writeln('<meta name="viewport" content="width=device-width, initial-scale=1">')
    ..writeln('<title>${_escape.convert(title)}</title>')
    ..writeln('<style>$_css\n$highlightCss</style>');
  if (math) {
    page
      ..writeln('<link rel="stylesheet" href="$_katex/katex.min.css">')
      ..writeln('<script src="$_katex/katex.min.js"></script>');
  }
  page.writeln('</head><body><main>');
  if (frontMatter != null) {
    final entries = parseFrontMatter(frontMatter);
    if (entries.isNotEmpty) {
      page.writeln('<table class="properties">');
      for (final e in entries) {
        final value = e.items.isNotEmpty ? e.items.join(', ') : e.value;
        page.writeln('<tr><th>${_escape.convert(e.key)}</th><td>${_escape.convert(value)}</td></tr>');
      }
      page.writeln('</table>');
    }
  }
  page
    ..writeln(md.renderToHtml(nodes))
    ..writeln('</main>');
  final scripts = [
    if (math)
      "document.querySelectorAll('.math').forEach(function (e) { try { katex.render(e.textContent, e, "
          "{displayMode: e.classList.contains('display'), throwOnError: false}); } catch (x) {} });",
    if (print) "window.addEventListener('load', function () { setTimeout(function () { window.print(); }, 300); });",
  ];
  if (scripts.isNotEmpty) page.writeln('<script>${scripts.join('\n')}</script>');
  page.writeln('</body></html>');
  return page.toString();
}

const _katex = 'https://cdn.jsdelivr.net/npm/katex@0.16.11/dist';

/// An element with HTML inside as it is.
md.Element _raw(String tag, String html, {String? cls}) {
  final e = md.Element(tag, [md.Text(html)]);
  if (cls != null) e.attributes['class'] = cls;
  return e;
}

md.Element _toc(List<Heading> headings) {
  if (headings.isEmpty) return md.Element.empty('span');
  final top = headings.map((h) => h.level).reduce((a, b) => a < b ? a : b);
  return md.Element('nav', [
    md.Element('ul', [
      for (final h in headings)
        md.Element('li', [
          md.Element('a', [md.Text(_escape.convert(h.text))])..attributes['href'] = '#${_escapeAttr.convert(h.id)}',
        ])..attributes['style'] = 'margin-left: ${(h.level - top) * 1.2}em',
    ]),
  ])..attributes['class'] = 'toc';
}

String _unescape(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// The fenced divs shown as callouts, as in the preview: their classes and
/// colour.
const _callouts = {
  'note': '#0969da',
  'info': '#0969da',
  'tip': '#1a7f37',
  'hint': '#1a7f37',
  'important': '#8250df',
  'warning': '#9a6700',
  'attention': '#9a6700',
  'caution': '#cf222e',
  'danger': '#cf222e',
  'error': '#cf222e',
};

final _calloutCss = [
  for (final MapEntry(key: kind, value: color) in _callouts.entries) ...[
    'div.$kind, div.callout-$kind { border-left: .25em solid $color; background: ${color}14; padding: .4em 1em; margin: 1em 0; }',
    'div.$kind::before, div.callout-$kind::before { content: "${kind[0].toUpperCase()}${kind.substring(1)}"; display: block; font-weight: 600; color: $color; }',
    'div.$kind[title]::before, div.callout-$kind[title]::before { content: attr(title); }',
  ],
].join('\n');

final _css =
    '''
body { margin: 0; background: #fff; color: #1f2328; font: 16px/1.6 -apple-system, "Segoe UI", Roboto, "Noto Sans", Helvetica, Arial, sans-serif; }
main { max-width: 820px; margin: 0 auto; padding: 32px 24px; }
h1, h2 { border-bottom: 1px solid #d1d9e0; padding-bottom: .3em; }
h1, h2, h3, h4, h5, h6 { margin: 1.4em 0 .6em; line-height: 1.25; }
a { color: #0969da; }
img { max-width: 100%; }
code, pre, kbd { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 85%; }
:not(pre) > code { background: #eff1f3; padding: .15em .35em; border-radius: 6px; }
pre { background: #f6f8fa; padding: 14px 16px; border-radius: 8px; overflow-x: auto; line-height: 1.45; }
pre code { font-size: 100%; }
kbd { border: 1px solid #d1d9e0; border-bottom-width: 2px; border-radius: 4px; padding: 0 .35em; background: #f6f8fa; }
mark { background: #fff176; }
blockquote { margin: 0; padding: 0 1em; color: #59636e; border-left: .25em solid #d1d9e0; }
table { border-collapse: collapse; margin: 1em 0; display: block; overflow-x: auto; }
th, td { border: 1px solid #d1d9e0; padding: 6px 13px; }
tr:nth-child(2n) td { background: #f6f8fa; }
th { background: #eff1f3; }
table.properties { font-size: 90%; color: #59636e; }
table.properties th { text-align: left; font-weight: 600; }
details { border: 1px solid #d1d9e0; border-radius: 8px; padding: .4em .8em; margin: .8em 0; }
summary { cursor: pointer; font-weight: 600; }
nav.toc { border: 1px solid #d1d9e0; border-radius: 8px; padding: .4em 1em; margin: 1em 0; }
nav.toc ul { list-style: none; padding: 0; margin: 0; }
.math.display { display: block; text-align: center; overflow-x: auto; margin: 1em 0; }
.wikilink { color: #0969da; }
li:has(> input[type=checkbox]) { list-style: none; margin-left: -1.4em; }
li > input[type=checkbox] { margin-right: .4em; }
hr { border: 0; border-top: 1px solid #d1d9e0; margin: 1.5em 0; }
section.footnotes { font-size: 90%; color: #59636e; border-top: 1px solid #d1d9e0; margin-top: 2em; }
dt { font-weight: 600; margin-top: .6em; }
dd { margin: .2em 0 .6em 1.5em; }
caption { font-style: italic; color: #59636e; text-align: left; padding-bottom: .4em; }
.citation { color: #59636e; }
.smallcaps { font-variant: small-caps; }
.underline { text-decoration: underline; }
span.mark, span.highlight { background: #fff176; }
.columns { display: flex; gap: 1.5em; }
.columns > .column { flex: 1; }
$_calloutCss
@media print { main { max-width: none; padding: 0; } pre { white-space: pre-wrap; } a { color: inherit; } }
''';
