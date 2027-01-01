import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/gen/githeft/v1/githeft.pb.dart' show EditorSettings;
import 'package:githeft/markdown/formatting.dart';
import 'package:githeft/markdown/html_export.dart';
import 'package:githeft/markdown/note_markdown.dart';
import 'package:githeft/markdown/syntax.dart';
import 'package:githeft/markdown/table_editing.dart';
import 'package:githeft/widgets/markdown_controller.dart';
import 'package:markdown/markdown.dart' as md;

String html(String text) => md.renderToHtml(parseMarkdown(text, encodeHtml: true).nodes);

/// The controller with the cursor at the | in [text], which is removed.
MarkdownController at(String text) {
  final i = text.indexOf('|');
  return MarkdownController()
    ..value = TextEditingValue(
      text: text.replaceFirst('|', ''),
      selection: TextSelection.collapsed(offset: i),
    );
}

/// The controller's text with | at the cursor.
String shown(MarkdownController c) =>
    c.text.replaceRange(c.selection.baseOffset, c.selection.baseOffset, c.selection.isCollapsed ? '|' : '|');

/// Types [s] one character at a time with auto-pairing, as the editor does.
void type(MarkdownController c, String s) {
  for (final ch in s.split('')) {
    final old = c.value;
    final sel = old.selection;
    c.value = TextEditingValue(
      text: old.text.replaceRange(sel.start, sel.end, ch),
      selection: TextSelection.collapsed(offset: sel.start + 1),
    );
    c.autoPair(old);
  }
}

void main() {
  group('parsing', () {
    test('headings get ids and anchors', () {
      final note = parseMarkdown('# Hello World\n\ntext\n\n## Hello World\n\n### Ünïcode & stuff!');
      expect(note.headings.map((h) => h.id), ['hello-world', 'hello-world-1', 'ünïcode--stuff']);
      expect(note.headings.map((h) => h.level), [1, 2, 3]);
      final anchors = note.nodes.whereType<md.Element>().where((e) => customKind(e) == 'anchor');
      expect(anchors.map((e) => e.attributes['id']), ['hello-world', 'hello-world-1', 'ünïcode--stuff']);
      expect(note.resolve('Hello%20World'), 'hello-world');
      expect(note.resolve('hello-world-1'), 'hello-world-1');
      expect(note.resolve('nothing'), isNull);
    });

    test('blank lines beyond the first are kept for the preview', () {
      String shape(String text) => parseMarkdown(text, blankLines: true).nodes
          .whereType<md.Element>()
          .map((e) => customKind(e) == 'blank' ? 'blank${e.attributes['lines']}' : e.tag)
          .join(' ');
      expect(shape('a\n\nb'), 'p p');
      expect(shape('a\n\n\nb'), 'p blank1 p');
      expect(shape('a\n\n\n\n \nb'), 'p blank3 p');
      expect(shape('\n\n\na\n\n\n\n'), 'p');
      expect(shape('> a\n\n\nb'), 'blockquote blank1 p');
      expect(shape('```\na\n\n\nb\n```'), 'pre');
      expect(shape('- a\n\n\n- b'), 'ul');
      expect(shape('- a\n\n\nb'), 'ul blank1 p');
      expect(shape('1. a\n- b\n\n\n\nc'), 'ol ul blank2 p');
      expect(shape('- a\n\n\n'), 'ul');
      expect(html('a\n\n\nb'), '<p>a</p>\n<p>b</p>');
    });

    test('math', () {
      expect(html(r'Euler: $e^{i\pi} + 1 = 0$ costs $5 and $10'), contains('<math tex="e^{i\\pi} + 1 = 0"'));
      expect(html(r'costs $5 and $10'), isNot(contains('<math')));
      expect(html(r'$ not math $'), isNot(contains('<math')));
      final block = parseMarkdown('text\n\$\$\na^2 + b^2\n= c^2\n\$\$\nafter').nodes;
      final math = block.whereType<md.Element>().firstWhere((e) => customKind(e) == 'math');
      expect(math.attributes['tex'], 'a^2 + b^2\n= c^2');
      final one = parseMarkdown(r'$$x^2$$').nodes.single as md.Element;
      expect(one.attributes['tex'], 'x^2');
    });

    test('highlight, sub, sup, strike, emoji', () {
      expect(html('==marked== and a == b'), '<p><mark>marked</mark> and a == b</p>');
      expect(html('H~2~O and ~~gone~~ and x^2^'), '<p>H<sub>2</sub>O and <del>gone</del> and x<sup>2</sup></p>');
      expect(html('about ~5 to ~10 min'), '<p>about ~5 to ~10 min</p>');
      expect(html(':smile: at 10:30:45'), contains('😄 at 10:30:45'));
    });

    test('footnotes link both ways', () {
      final note = parseMarkdown('Text[^1] more.\n\n[^1]: The note.');
      final out = md.renderToHtml(note.nodes);
      expect(out, contains('href="#fn-1"'));
      expect(out, contains('id="fnref-1"'));
      expect(out, contains('href="#fnref-1"'));
      final kinds = [
        for (final e in note.nodes.whereType<md.Element>())
          if (customKind(e) == 'anchor') e.attributes['id'],
      ];
      expect(kinds, ['fnref-1']);
      expect(out, contains('x-kind="anchor" id="fn-1"'));
    });

    test('toc, details and html', () {
      final note = parseMarkdown(
        '[TOC]\n\n# A\n\n<details open>\n<summary>More <b>info</b></summary>\n\n  - [ ] inside\n  **bold**\n</details>\n\n'
        'Press <kbd>Ctrl</kbd>+<kbd>S</kbd>, <u>under</u><br>next <span class="x">kept</span><!-- gone -->',
      );
      final blocks = note.nodes.whereType<md.Element>().toList();
      expect(customKind(blocks.first), 'toc');
      final details = blocks.firstWhere((e) => customKind(e) == 'details');
      expect(details.attributes['summary'], 'More info');
      expect(details.attributes['open'], 'open');
      expect(details.attributes['body'], '- [ ] inside\n**bold**');
      final out = md.renderToHtml(note.nodes);
      expect(out, contains('<kbd>Ctrl</kbd>+<kbd>S</kbd>, <u>under</u><br />\nnext kept</p>'));
    });

    test('the text of HTML blocks stays in the preview', () {
      String preview(String text) => md.renderToHtml(parseMarkdown(text).nodes);
      expect(preview('<p align="center">mid <b>bold</b></p>\n\nend'), '<p>mid <strong>bold</strong></p>\n<p>end</p>');
      expect(preview('<img src="a.png" alt="A" width="50">'), '<p><img src="a.png" alt="A" /></p>');
      expect(
        preview('<p>\n  <a href="https://x.org">\n    <img src="a.png">\n  </a>\n</p>'),
        allOf(contains('<a href="https://x.org">'), contains('<img src="a.png"')),
      );
      expect(preview('<ul>\n  <li>one</li>\n  <li>two</li>\n</ul>'), '<p>• one<br />\n• two</p>');
      expect(preview('<table>\n<tr><td>A</td><td>B</td></tr>\n<tr><td>C</td></tr>\n</table>'), '<p>A B<br />\nC</p>');
      expect(preview('<h2>Head</h2>\n<hr>\ntext'), '<p>Head<br />\ntext</p>');
      expect(preview('<hr>'), '<hr />');
      expect(preview('<pre>\na  &lt;b&gt;\n c\n</pre>'), '<pre><code>a  <b>\n c\n</code></pre>');
      expect(preview('<div>\n\n**in**\n\n</div>'), '<p><strong>in</strong></p>');
      // What is not for reading stays out.
      expect(preview('<!-- a\n\n# b <p>c</p>\n-->\nafter'), '<p>after</p>');
      expect(preview('<script>\nalert(1)\n\n</script>\n\n<style>p {}</style>'), '');
      // In lists and quotes too; HTML output has it as it is.
      expect(preview('> <p>q</p>'), contains('<p>q</p>'));
      expect(html('<p align="center">mid</p>'), '<p align="center">mid</p>');
    });

    test('task items skip code blocks', () {
      const text = '- [ ] one\n```\n- [ ] code\n```\n1. [x] two\n> - [ ] quoted';
      final items = taskItems(text);
      expect(items.length, 3);
      expect(items.map((i) => text[i]), [' ', 'x', ' ']);
    });

    test('front matter', () {
      final (front, body) = splitFrontMatter('---\ntitle: "A: b"\ntags: [x, y]\nlist:\n  - one\n  - two\n---\n# Body');
      expect(body, '# Body');
      final entries = parseFrontMatter(front!);
      expect(entries.map((e) => e.key), ['title', 'tags', 'list']);
      expect(entries[0].value, 'A: b');
      expect(entries[1].items, ['x', 'y']);
      expect(entries[2].items, ['one', 'two']);
      expect(splitFrontMatter('# no front').$1, isNull);
    });
  });

  group('pandoc', () {
    /// The HTML without the line breaks between tags and the anchors.
    String flat(String text) =>
        html(text).replaceAll(RegExp(r'<hr x-kind="anchor"[^>]*/>'), '').replaceAll(RegExp(r'>\n+<'), '><').trim();

    test('definition lists', () {
      expect(
        flat('Term\n:   Definition\n\nOther *term*\n~ One\n~ Two'),
        '<dl><dt>Term</dt><dd>Definition</dd><dt>Other <em>term</em></dt><dd>One</dd><dd>Two</dd></dl>',
      );
      expect(
        flat('Term\n\n:   First paragraph\n    goes on.\n\n    Second one.\n\nAfter'),
        '<dl><dt>Term</dt><dd><p>First paragraph\ngoes on.</p><p>Second one.</p></dd></dl><p>After</p>',
      );
      expect(flat('A\n: one\nB\n: two'), '<dl><dt>A</dt><dd>one</dd><dt>B</dt><dd>two</dd></dl>');
      // A term is one line; after a paragraph's it goes on.
      expect(flat('one\ntwo\n: not a definition'), '<p>one\ntwo\n: not a definition</p>');
      expect(flat('# Heading\n: no term'), '<h1 id="heading">Heading</h1><p>: no term</p>');
    });

    test('fenced divs', () {
      expect(flat('::: warning\nCareful *now*.\n:::'), '<div class="warning"><p>Careful <em>now</em>.</p></div>');
      expect(
        flat('::: {#x .a .b title="T"}\n::: inner\nhi\n:::\n:::'),
        '<div id="x" class="a b" title="T"><div class="inner"><p>hi</p></div></div>',
      );
      expect(flat('::: note\n```\n:::\n```\n:::'), '<div class="note"><pre><code>:::\n</code></pre></div>');
      expect(flat('::: note\nnever closed'), '<p>::: note\nnever closed</p>');
    });

    test('line blocks', () {
      expect(
        flat('| The limerick\n|    indented\n| goes on\n  and on'),
        '<p class="line-block">The limerick<br /><span>\u00a0\u00a0\u00a0</span>indented<br />\ngoes on and on</p>',
      );
    });

    test('simple tables', () {
      final t = flat(
        '  Right     Left     Center     Default\n-------     ------ ----------   -------\n     12     12        12            12\n    123     123       123          123\n\nTable: Numbers.',
      );
      expect(
        t,
        startsWith(
          '<table><caption>Numbers.</caption><thead><tr><th align="right">Right</th><th align="left">Left</th><th align="center">Center</th><th>Default</th></tr></thead>',
        ),
      );
      expect(
        t,
        contains('<tr><td align="right">123</td><td align="left">123</td><td align="center">123</td><td>123</td></tr>'),
      );
      // One column under a heading is a heading.
      expect(flat('Title\n-----\ntext'), '<h2 id="title">Title</h2><p>text</p>');
    });

    test('multiline tables', () {
      final t = flat('''
----------------------------------------------
 Centered             Right Left
  Header            Aligned Aligned
----------- --------------- ------------------
   First               12.0 Example of a
                            row on lines.

  Second                5.0 Another.
----------------------------------------------
''');
      expect(
        t,
        contains(
          '<th align="center">Centered\nHeader</th><th align="right">Right\nAligned</th><th align="left">Left\nAligned</th>',
        ),
      );
      expect(t, contains('<td align="left">Example of a\nrow on lines.</td>'));
      expect(t, contains('<td align="center">Second</td>'));
    });

    test('grid tables', () {
      final t = flat('''
+---------+--------+-------------------+
| Fruit   | Price  | Advantages        |
+=========+=======:+===================+
| Bananas | 1.34   | - wrapped         |
|         |        | - bright          |
+---------+--------+-------------------+
| Oranges | 2.10   | sweet             |
+---------+--------+-------------------+
''');
      expect(t, contains('<thead><tr><th>Fruit</th><th align="right">Price</th><th>Advantages</th></tr></thead>'));
      expect(t, contains('<td>- wrapped<br />\n- bright</td>'));
      expect(t, contains('<td>Oranges</td>'));
    });

    test('attributes', () {
      final note = parseMarkdown('# Intro {#start .big}\n\n[Go](#start)');
      expect(note.headings.single.id, 'start');
      expect(note.headings.single.text, 'Intro');
      expect(flat('## Plain {-}'), '<h2 class="unnumbered" id="plain">Plain</h2>');
      expect(flat('```{.python .numberLines}\nx\n```'), contains('<code class="language-python">'));
      expect(
        flat('`x = 1`{.python} and ![a](i.png){width=50%}'),
        '<p><code class="python">x = 1</code> and <img src="i.png" alt="a" width="50%" style="width: 50%" /></p>',
      );
      expect(flat('[small]{.smallcaps} [plain]{}'), '<p><span class="smallcaps">small</span> <span>plain</span></p>');
      expect(flat('A set {a, b}'), '<p>A set {a, b}</p>');
    });

    test('citations', () {
      expect(
        flat('As [see @doe99, p. 33; @smith04] shows.'),
        '<p>As <span class="citation" data-cites="doe99 smith04">[see @doe99, p. 33; @smith04]</span> shows.</p>',
      );
      expect(flat('[mail me@example.com]'), isNot(contains('citation')));
      expect(flat('[@doe](https://x.org)'), '<p><a href="https://x.org">@doe</a></p>');
    });

    test('inline footnotes', () {
      final out = flat('Text.^[A note with *emphasis*\nover lines.] More^[Two].\n\n`^[code]`');
      expect(out, contains('<a href="#fn-inline-note-1" id="fnref-inline-note-1">1</a>'));
      expect(out, contains('A note with <em>emphasis</em> over lines.'));
      expect(out, contains('<code>^[code]</code>'));
      expect(out, contains('id="fn-inline-note-2"'));
    });

    test('example lists', () {
      final out = flat('(@) First.\n(@good) Second.\n\nText\n\n(@) Third, after (@good).');
      expect(out, '<ol><li>First.</li><li>Second.</li></ol><p>Text</p><ol start="3"><li>Third, after (2).</li></ol>');
      expect(taskItems('(@) [ ] task\n: - [x] defined'), [5, 18]);
    });
  });

  group('tables', () {
    const table = '| a | b |\n|---|:-:|\n| 1 | 2 |';

    test('finds the cell and lines up', () {
      final t = MarkdownTable.at('before\n\n$table\n\nafter', 'before\n\n| a | b |\n|---|:-:|\n| 1 | 2'.length)!;
      expect(t.row, 1);
      expect(t.column, 1);
      expect(t.aligns, [ColumnAlign.none, ColumnAlign.center]);
      final v = t.applyTo('before\n\n$table\n\nafter');
      expect(v.text, 'before\n\n| a   |  b  |\n| --- | :-: |\n| 1   |  2  |\n\nafter');
      expect(v.text.substring(v.selection.start, v.selection.end), '2');
      expect(MarkdownTable.at('no | table here', 3), isNull);
      expect(MarkdownTable.at('plain text', 3), isNull);
    });

    test('tab moves on and adds a row at the end', () {
      final c = MarkdownController()
        ..value = TextEditingValue(
          text: table,
          selection: TextSelection.collapsed(offset: table.length),
        );
      c.editTable((t) => t.step());
      expect(c.text, '| a   |  b  |\n| --- | :-: |\n| 1   |  2  |\n|     |     |');
      expect(c.selection.baseOffset, c.text.lastIndexOf('\n') + 3);
      c.editTable((t) => t.step(back: true));
      expect(c.text.substring(c.selection.start, c.selection.end), '2');
    });

    test('rows and columns', () {
      final t = MarkdownTable.at(table, 2)!..insertColumn();
      expect(t.applyTo(table).text, '| a   |     |  b  |\n| --- | --- | :-: |\n| 1   |     |  2  |');
      t
        ..deleteColumn()
        ..row = 1
        ..insertRow(above: true)
        ..cycleAlign();
      expect(t.applyTo(table).text, '| a   |   b |\n| --- | --: |\n|     |     |\n| 1   |   2 |');
      t.deleteRow();
      expect(t.rows.length, 2);
      t
        ..row = 0
        ..deleteRow();
      expect(t.rows.length, 2);
    });

    test('moving rows and columns', () {
      const t3 = '| a | b |\n|:--|---|\n| 1 | 2 |\n| 3 | 4 |';
      final t = MarkdownTable.at(t3, t3.indexOf('3'))!..moveRow(up: true);
      expect(t.row, 1);
      expect(t.rows.map((r) => r[0]), ['a', '3', '1']);
      // The header stays first, and the last row last.
      t.moveRow(up: true);
      expect(t.rows.map((r) => r[0]), ['a', '3', '1']);
      t
        ..row = 2
        ..moveRow();
      expect(t.rows.map((r) => r[0]), ['a', '3', '1']);
      t
        ..row = 0
        ..moveRow();
      expect(t.rows.map((r) => r[0]), ['a', '3', '1']);
      t.moveColumn();
      expect(t.column, 1);
      expect(t.applyTo(t3).text, '| b   | a   |\n| --- | :-- |\n| 4   | 3   |\n| 2   | 1   |');
      t.moveColumn();
      expect(t.column, 1);
      t.moveColumn(left: true);
      expect(t.rows.first, ['a', 'b']);
    });

    test('sorting', () {
      List<String> sorted(List<String> cells, {bool descending = false}) =>
          sortByCell(cells, (c) => c, descending: descending);
      expect(sorted(['10', '9', '-2', '1.5', '1.25']), ['-2', '1.25', '1.5', '9', '10']);
      expect(sorted(['€1,200', '€900.50', '15 %', '3,5 kg']), ['3,5 kg', '15 %', '€900.50', '€1,200']);
      expect(sorted(['item 10', 'Item 9', 'item 1']), ['item 1', 'Item 9', 'item 10']);
      expect(sorted(['2026-12-01', '2026-02-10', '2025-12-31']), ['2025-12-31', '2026-02-10', '2026-12-01']);
      expect(sorted(['v1.10', 'v1.9', 'v1.10.1']), ['v1.9', 'v1.10', 'v1.10.1']);
      expect(sorted(['banana', 'Apple', 'cherry', '3']), ['3', 'Apple', 'banana', 'cherry']);
      // Empty cells last, either way; equal ones keep their order.
      expect(sorted(['b', '', 'a', 'B']), ['a', 'b', 'B', '']);
      expect(sorted(['b', '', 'a', 'B'], descending: true), ['b', 'B', 'a', '']);
      expect(plainCell(r'**bold** [link](x.md) `code` a\|b'), 'bold link code a|b');

      const t = '| Name | Qty |\n|---|--:|\n| pears | 10 |\n| **apples** | 9 |\n| figs |  |';
      final c = MarkdownController()
        ..value = TextEditingValue(
          text: t,
          selection: TextSelection.collapsed(offset: t.indexOf('10')),
        );
      c.editTable((t) => t.sort());
      expect(
        c.text,
        '| Name       | Qty |\n| ---------- | --: |\n| **apples** |   9 |\n| pears      |  10 |\n| figs       |     |',
      );
      // The cursor stays in its row.
      expect(c.text.substring(c.selection.start, c.selection.end), '10');
      c.editTable((t) => t.sort(descending: true));
      expect(c.text.split('\n').skip(2).map((l) => l.split('|')[1].trim()), ['pears', '**apples**', 'figs']);
      c.editTable(
        (t) => t
          ..column = 0
          ..sort(),
      );
      expect(c.text.split('\n').skip(2).map((l) => l.split('|')[1].trim()), ['**apples**', 'figs', 'pears']);
    });

    test('stays lined up while typing', () {
      // [before] with [typed] typed at the ^, after deleting [delete]
      // characters before it.
      String type(String before, String typed, {int delete = 0}) {
        final at = before.indexOf('^');
        final text = before.replaceFirst('^', '');
        final after = text.replaceRange(at - delete, at, typed);
        final v = keepTableAligned(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: at),
          ),
          TextEditingValue(
            text: after,
            selection: TextSelection.collapsed(offset: at - delete + typed.length),
          ),
        );
        return v.text.replaceRange(v.selection.baseOffset, v.selection.baseOffset, '^');
      }

      const delimiter = '\n| ----- | --: |\n';
      // Typing takes the padding's place; deleting leaves padding behind.
      expect(type('| ab^    | c   |$delimiter', 'Z'), '| abZ^   | c   |$delimiter');
      expect(type('| ab^    | c   |$delimiter', ' '), '| ab ^   | c   |$delimiter');
      expect(type('| ab^    | c   |$delimiter', '', delete: 1), '| a^     | c   |$delimiter');
      // Right aligned cells are padded before their text.
      expect(type('| ab    |   y^ |$delimiter', 'z'), '| ab    |  yz^ |$delimiter');
      expect(type('| ab    |   y^ |$delimiter', '', delete: 1), '| ab    |    ^ |$delimiter');
      // Outgrowing the column lines the table up.
      expect(
        type('| ab^    | c   |$delimiter| x     |   y |', 'cdefg'),
        '| abcdefg^ |   c |\n| ------- | --: |\n| x       |   y |',
      );
      // A space at the end of a cell's text stays when there is no room.
      expect(type('| abcde^ |\n| --- |', ' '), '| abcde ^ |\n| --- |');
      // Left alone: pipes, line breaks, the delimiter row, cells no pipe
      // closes yet and text outside tables.
      expect(type('| a^ | b |\n|---|---|', '|'), '| a|^ | b |\n|---|---|');
      expect(type('| a^ | b |\n|---|---|', '\n'), '| a\n^ | b |\n|---|---|');
      expect(type('| a | b |\n|--^-|---|', '-'), '| a | b |\n|---^-|---|');
      expect(type('| a | b |\n|---|---|\n| x^', 'y'), '| a | b |\n|---|---|\n| xy^');
      expect(type('no | ta^ble |', 'x'), 'no | tax^ble |');
    });

    test('lined up when the cursor leaves a row', () {
      // [text] lined up around the first ^, with the cursor at the second
      // one (or the first).
      String? lineUp(String text) {
        final at = text.indexOf('^');
        text = text.replaceFirst('^', '');
        final cursor = text.contains('^') ? text.indexOf('^') : at;
        text = text.replaceFirst('^', '');
        final v = lineUpTableAt(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor),
          ),
          at,
        );
        return v?.text.replaceRange(v.selection.baseOffset, v.selection.baseOffset, '^');
      }

      // A row written anew, left by a line break: the cursor moves along
      // after the table.
      expect(
        lineUp('| a   | b   |\n| --- | --- |\n|^ long | x |\n^\nafter'),
        '| a    | b   |\n| ---- | --- |\n| long | x   |\n^\nafter',
      );
      // A delimiter row typed by hand, the cursor gone to the next row.
      expect(lineUp('| x | y |\n|-^|-:|\n| 1 ^| 22 |'), '| x   |   y |\n| --- | --: |\n| 1^   |  22 |');
      // At the start and the end of a row the cursor stays there.
      expect(lineUp('|a|b|\n|-|-|\n^|c|d|^'), '| a   | b   |\n| --- | --- |\n| c   | d   |^');
      expect(lineUp('|a|b|\n|-|-|\n^|c|d|\n^x'), '| a   | b   |\n| --- | --- |\n| c   | d   |\n^x');
      expect(lineUp('|a|b|\n^|-|-|\n|c|d|'), '| a   | b   |\n^| --- | --- |\n| c   | d   |');
      // Rows with fewer cells get the missing ones.
      expect(lineUp('| a | b |\n|---|---|\n| c^'), '| a   | b   |\n| --- | --- |\n| c^   |     |');
      // Nothing to do: lined up already, or no table.
      expect(lineUp('| a   |\n| --- |\n| b^   |'), isNull);
      expect(lineUp('no | ta^ble |'), isNull);
    });

    test('new table', () {
      final c = at('text|');
      c.insertTable();
      expect(c.text, 'text\n\n${newTable()}\n');
      expect(c.text.substring(c.selection.start, c.selection.end), 'Column 1');
      expect(MarkdownTable.at(c.text, c.selection.start)!.columns, 3);
    });
  });

  group('tidying on saving', () {
    EditorSettings settings({bool format = true, String? marker, bool trim = false, bool? newline}) => EditorSettings(
      alignTables: true,
      formatOnSave: format,
      listMarker: marker,
      trimTrailingWhitespace: trim,
      finalNewline: newline,
    );

    test('lines up every table, but not in code', () {
      const text = 'a\n\n|x|y|\n|-|-:|\n|1|22|\n\ntext\n\n```\n|x|y|\n|-|-|\n```\n\n| p |\n|:-:|\n|longer|\n';
      expect(
        tidyNote(text, settings()),
        'a\n\n| x   |   y |\n| --- | --: |\n| 1   |  22 |\n\ntext\n\n```\n|x|y|\n|-|-|\n```\n\n'
        '|   p    |\n| :----: |\n| longer |\n',
      );
      expect(tidyNote(text, settings(format: false)), text);
    });

    test('writes bullets alike', () {
      const text = '* one\n  + two\n    - [ ] three\n\n* * *\n*not a bullet*\nHeading\n-\n\n~~~\n* code\n~~~\n';
      expect(
        tidyNote(text, settings(marker: '-')),
        '- one\n  - two\n    - [ ] three\n\n* * *\n*not a bullet*\nHeading\n-\n\n~~~\n* code\n~~~\n',
      );
      expect(tidyNote(text, settings()), text);
      const raw = '---\ntags:\n  - a\n---\n* b\n';
      expect(tidyNote(raw, settings(marker: '+'), raw: true), '---\ntags:\n  - a\n---\n+ b\n');
    });

    test('trims line ends but keeps line breaks', () {
      const text = 'line  \nnext \t\nlast  \n\n- item   \n';
      expect(tidyNote(text, settings(format: false, trim: true)), 'line  \nnext\nlast\n\n- item\n');
    });

    test('ends with a line break or not', () {
      expect(tidyNote('a\n\n\n', settings(format: false, newline: true)), 'a\n');
      expect(tidyNote('a', settings(format: false, newline: true)), 'a\n');
      expect(tidyNote('a\n\n', settings(format: false, newline: false)), 'a');
      expect(tidyNote('a\n\n', settings(format: false)), 'a\n\n');
      expect(tidyNote('', settings(format: false, newline: true)), '');
    });

    test('the cursor keeps its line', () {
      const old = '|a|b|\n|-|-|\n|1|2|\nend';
      final tidied = tidyNote(old, settings());
      expect(keepLine(old, tidied, old.indexOf('end') + 2), tidied.indexOf('end') + 2);
      expect(keepLine(old, tidied, old.indexOf('|1') + 3), tidied.indexOf('| 1') + 3);
    });
  });

  group('editing', () {
    test('heading cycles', () {
      final c = at('Ti|tle');
      c.cycleHeading();
      expect(shown(c), '# Ti|tle');
      c.cycleHeading();
      expect(shown(c), '## Ti|tle');
      c
        ..cycleHeading()
        ..cycleHeading();
      expect(shown(c), 'Ti|tle');
    });

    test('blocks go on lines of their own', () {
      final c = at('one|\ntwo');
      c.insertBlock('---');
      expect(shown(c), 'one\n\n---\n|\ntwo');
      final d = at('a\n\n|\n\nb');
      d.insertBlock('[TOC]');
      expect(d.text, 'a\n\n[TOC]\n\nb');
      final e = at('x = 1|');
      e.codeBlock();
      expect(shown(e), 'x = 1\n\n```\n|\n```\n');
      final f = MarkdownController()
        ..value = const TextEditingValue(text: 'a\nb', selection: TextSelection(baseOffset: 0, extentOffset: 3));
      f.codeBlock();
      expect(f.text, '```\na\nb\n```');
    });

    test('list items indent under the one above and back', () {
      final c = at('- one\n- tw|o\n  - sub\n- three');
      expect(c.indentList(), isTrue);
      expect(shown(c), '- one\n  - tw|o\n    - sub\n- three');
      expect(c.indentList(out: true), isTrue);
      expect(shown(c), '- one\n- tw|o\n  - sub\n- three');
      final n = at('1. one\n2. tw|o\n3. three');
      n.indentList();
      expect(shown(n), '1. one\n   1. tw|o\n2. three');
      n.indentList(out: true);
      expect(shown(n), '1. one\n2. tw|o\n3. three');
      // Into the list of the item above.
      final into = at('1. one\n   1. a\n2. tw|o');
      into.indentList();
      expect(into.text, '1. one\n   1. a\n   2. two');
      // Numbered otherwise on purpose: left as it is.
      final own = at('2019. one\n2024. tw|o\n2025. three');
      own.indentList();
      expect(own.text, '2019. one\n      2024. two\n2025. three');
      expect(at('plain| text').indentList(), isFalse);
      final first = at('- fir|st');
      expect(first.indentList(), isTrue);
      expect(first.text, '- first');
    });

    test('list items are found outside front matter and code', () {
      expect(at('- tw|o').inList, isTrue);
      expect(at('plain| text').inList, isFalse);
      expect(at('---\ntags:\n  - a|\n---\n- b').inList, isFalse);
      expect(at('```\n- a|\n```').inList, isFalse);
      expect(at('```\n- a\n```\n- b|').inList, isTrue);
      // Tab in front matter indents as code does, not as a list.
      expect(at('---\ntags:\n  - a\n  - b|\n---').indentList(), isFalse);
      expect(at('- fir|st\n- second').listItem, (
        kind: ListKind.bullet,
        checked: false,
        canIndent: false,
        canOutdent: false,
      ));
      expect(at('- one\n  - tw|o').listItem?.canOutdent, isTrue);
      expect(at('- one\n- tw|o').listItem?.canIndent, isTrue);
      expect(at('1. [x] d|one').listItem?.kind, ListKind.checkbox);
      expect(at('1. [x] d|one').listItem?.checked, isTrue);
      expect(at('3) th|ree').listItem?.kind, ListKind.numbered);
    });

    test('lists switch between bullets, numbers and checkboxes', () {
      // The cursor's list at its level; sub-items move along to stay
      // under their item's text.
      final c = at('- one\n  - sub\n\n  more\n- tw|o\n\ntext\n- other');
      c.setListKind(ListKind.numbered);
      expect(shown(c), '1. one\n   - sub\n\n   more\n2. tw|o\n\ntext\n- other');
      c.setListKind(ListKind.checkbox);
      expect(shown(c), '- [ ] one\n  - sub\n\n  more\n- [ ] tw|o\n\ntext\n- other');
      c.setListKind(ListKind.bullet, bullet: '*');
      expect(shown(c), '- one\n  - sub\n\n  more\n- tw|o\n\ntext\n- other');
      // Numbered ones become [bullet]s; ten and more need wider indents.
      final n = at(
        '${[for (var i = 1; i <= 10; i++) '$i. item$i'].join('\n').replaceFirst('item1', 'it|em1')}\n    sub',
      );
      n.setListKind(ListKind.bullet, bullet: '*');
      expect(n.text, '${[for (var i = 1; i <= 10; i++) '* item$i'].join('\n')}\n  sub');
      n.setListKind(ListKind.numbered);
      expect(n.text, '${[for (var i = 1; i <= 10; i++) '$i. item$i'].join('\n')}\n    sub');
      // A selection: its items at every level.
      final s = MarkdownController()
        ..value = const TextEditingValue(
          text: '- a\n  - b\n- c\n- d',
          selection: TextSelection(baseOffset: 0, extentOffset: 13),
        );
      s.setListKind(ListKind.numbered);
      expect(s.text, '1. a\n   1. b\n2. c\n- d');
      // Out of a numbered list: the rest is numbered again.
      final m = at('1. a\n2. |b\n3. c');
      m.value = m.value.copyWith(selection: const TextSelection(baseOffset: 5, extentOffset: 9));
      m.setListKind(ListKind.bullet);
      expect(m.text, '1. a\n- b\n1. c');
    });

    test('the toolbar list buttons start, switch and end lists', () {
      final c = at('ap|ples\n- pears');
      c.toggleList(ListKind.bullet, bullet: '*');
      expect(shown(c), '* ap|ples\n- pears');
      // On a list item of another kind: the list switches.
      final l = at('- ap|ples\n  - green\n- pears');
      l.toggleList(ListKind.numbered);
      expect(shown(l), '1. ap|ples\n   - green\n2. pears');
      // Of this kind: plain text again, the rest numbered again.
      l.toggleList(ListKind.numbered);
      expect(shown(l), 'ap|ples\n   - green\n1. pears');
      final b = at('  - [x] do|ne');
      b.toggleList(ListKind.checkbox);
      expect(shown(b), '  do|ne');
      final p = at('plain|');
      p.toggleList(ListKind.checkbox);
      expect(p.text, '- [ ] plain');
    });

    test('list checkboxes tick and untick', () {
      final c = at('- [ ] o|ne\n- [x] two');
      expect(c.listItem?.checked, isFalse);
      c.toggleListCheck();
      expect(shown(c), '- [x] o|ne\n- [x] two');
      expect(c.listItem?.checked, isTrue);
      c.toggleListCheck();
      expect(c.text, '- [ ] one\n- [x] two');
      // All of a selection, ticked unless all are.
      c.value = c.value.copyWith(selection: TextSelection(baseOffset: 0, extentOffset: c.text.length));
      expect(c.listItem?.checked, isFalse);
      c.toggleListCheck();
      expect(c.text, '- [x] one\n- [x] two');
      c.toggleListCheck();
      expect(c.text, '- [ ] one\n- [ ] two');
      final plain = at('- pl|ain');
      plain.toggleListCheck();
      expect(plain.text, '- plain');
    });

    test('lines move up and down', () {
      final c = at('one\ntw|o\nthree');
      c.moveLines(up: true);
      expect(shown(c), 'tw|o\none\nthree');
      c.moveLines(up: true);
      expect(shown(c), 'tw|o\none\nthree');
      c
        ..moveLines()
        ..moveLines();
      expect(shown(c), 'one\nthree\ntw|o');
      c.moveLines();
      expect(shown(c), 'one\nthree\ntw|o');
      // The selected lines, without the one the selection ends at the
      // start of.
      final s = MarkdownController()
        ..value = const TextEditingValue(text: 'a\nb\nc\nd', selection: TextSelection(baseOffset: 2, extentOffset: 6));
      s.moveLines();
      expect(s.text, 'a\nd\nb\nc');
      expect(s.selection, const TextSelection(baseOffset: 4, extentOffset: 7));
      s.moveLines(up: true);
      expect(s.text, 'a\nb\nc\nd');
      expect(s.selection, const TextSelection(baseOffset: 2, extentOffset: 5));
    });

    test('lines copy up and down', () {
      final c = at('one\ntw|o');
      c.moveLines(copy: true);
      expect(shown(c), 'one\ntwo\ntw|o');
      final u = at('one|\ntwo');
      u.moveLines(up: true, copy: true);
      expect(shown(u), 'one|\none\ntwo');
    });

    test('list items move with their sub-items past whole items', () {
      final c = at('- a\n  - a1\n- b|\n  - b1\n- c');
      c.moveLines(up: true);
      expect(shown(c), '- b|\n  - b1\n- a\n  - a1\n- c');
      c
        ..moveLines()
        ..moveLines();
      expect(shown(c), '- a\n  - a1\n- c\n- b|\n  - b1');
      // A sub-item moves out of its item into the next one.
      final s = at('- a\n  - a|1\n- b\n  - b1');
      s.moveLines();
      expect(shown(s), '- a\n- b\n  - a|1\n  - b1');
    });

    test('numbered lists are numbered again', () {
      final c = at('1. one\n2. two\n3. thr|ee');
      c.moveLines(up: true);
      expect(shown(c), '1. one\n2. thr|ee\n3. two');
      final from = at('5. a|\n6. b');
      from.moveLines();
      expect(from.text, '5. b\n6. a');
      final copy = at('1. a|\n2. b');
      copy.moveLines(copy: true);
      expect(copy.text, '1. a\n2. a\n3. b');
      final single = at('- x\n  3. a|');
      single.moveLines(copy: true);
      expect(single.text, '- x\n  3. a\n  4. a');
      final own = at('1. a\n3. b|\n10. c');
      own.moveLines(up: true);
      expect(own.text, '3. b\n1. a\n10. c');
      final alike = at('1. a|\n1. b');
      alike.moveLines();
      expect(alike.text, '1. b\n1. a');
      final wider = at('1. a\n2. b\n3. c\n4. d\n5. e\n6. f\n7. g\n8. h\n9. i\n10. j|');
      wider.moveLines(up: true);
      expect(shown(wider), '1. a\n2. b\n3. c\n4. d\n5. e\n6. f\n7. g\n8. h\n9. j|\n10. i');
      final nested = at('1. a\n   1. x\n   2. y|\n2. b\n   1. b1');
      nested.moveLines();
      expect(nested.text, '1. a\n   1. x\n2. b\n   1. y\n   2. b1');
    });

    test('the front matter keeps its place', () {
      final c = at('---\ntitle: x|\n---\ntext');
      c.moveLines();
      expect(c.text, '---\ntitle: x\n---\ntext');
      c.moveLines(up: true);
      expect(c.text, '---\ntitle: x\n---\ntext');
      final body = at('---\na: 1\n---\nte|xt');
      body.moveLines(up: true);
      expect(body.text, '---\na: 1\n---\ntext');
      final inside = at('---\na: 1\nb: |2\n---');
      inside.moveLines(up: true);
      expect(inside.text, '---\nb: 2\na: 1\n---');
      final dashes = at('---|\na: 1\n---');
      dashes.moveLines(copy: true);
      expect(dashes.text, '---\na: 1\n---');
    });

    test('in a table the row moves', () {
      MarkdownController cursor(String text, int offset) => MarkdownController()
        ..value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: offset),
        );
      const table = '| a   |\n| --- |\n| 1   |\n| 2   |';
      final c = cursor(table, table.length - 2);
      c.moveLines(up: true);
      expect(c.text, '| a   |\n| --- |\n| 2   |\n| 1   |');
      final head = cursor(table, 2);
      head.moveLines(copy: true);
      expect(head.text, table);
    });

    test('brackets close and step over', () {
      final c = at('|');
      type(c, 'see (x) and [y]');
      expect(shown(c), 'see (x) and [y]|');
      final f = at('|');
      type(f, '```');
      expect(shown(f), '```|');
      final code = at('|');
      type(code, '`a`');
      expect(shown(code), '`a`|');
      final task = at('|');
      type(task, '- [ ] ');
      expect(shown(task), '- [ ] |');
      final word = at('f|');
      type(word, '(');
      expect(shown(word), 'f(|');
    });

    test('backspace takes the closing bracket along', () {
      final c = at('a(|)');
      final old = c.value;
      c.value = const TextEditingValue(text: 'a)', selection: TextSelection.collapsed(offset: 1));
      expect(c.autoPair(old), isTrue);
      expect(shown(c), 'a|');
    });

    test('typing over a selection wraps it', () {
      final c = MarkdownController()
        ..value = const TextEditingValue(text: 'a word', selection: TextSelection(baseOffset: 2, extentOffset: 6));
      final old = c.value;
      c.value = const TextEditingValue(text: 'a *', selection: TextSelection.collapsed(offset: 3));
      expect(c.autoPair(old), isTrue);
      expect(c.text, 'a *word*');
      expect(c.text.substring(c.selection.start, c.selection.end), 'word');
    });

    test('a pasted address links the selection', () {
      final c = MarkdownController()
        ..value = const TextEditingValue(
          text: 'see docs here',
          selection: TextSelection(baseOffset: 4, extentOffset: 8),
        );
      final old = c.value;
      c.value = const TextEditingValue(
        text: 'see https://x.org/a here',
        selection: TextSelection.collapsed(offset: 19),
      );
      expect(c.linkPastedUrl(old), isTrue);
      expect(shown(c), 'see [docs](https://x.org/a)| here');
    });

    test('list items pasted on an empty item take its place', () {
      MarkdownController paste(String text, String pasted) {
        final c = MarkdownController()
          ..value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
        final old = c.value;
        c.value = TextEditingValue(
          text: text + pasted,
          selection: TextSelection.collapsed(offset: text.length + pasted.length),
        );
        c.pasteListItems(old);
        return c;
      }

      expect(shown(paste('- [ ] a\n- [ ] ', '- [ ] b\n- [x] c')), '- [ ] a\n- [ ] b\n- [x] c|');
      expect(shown(paste('- [ ] a\n- [ ] ', '  - [ ] b')), '- [ ] a\n- [ ] b|');
      expect(shown(paste('  - a\n  - ', '- [ ] b')), '  - a\n  - [ ] b|');
      expect(shown(paste('1. a\n2. ', '* b')), '1. a\n* b|');
      // Anything else is pasted as it is.
      expect(shown(paste('- [ ] a\n- [ ] ', 'b')), '- [ ] a\n- [ ] b|');
      expect(shown(paste('- [ ] a\n- [ ] x ', '- [ ] b')), '- [ ] a\n- [ ] x - [ ] b|');
      expect(shown(paste('text ', '- [ ] b')), 'text - [ ] b|');
    });

    test('links at the cursor', () {
      final c = MarkdownController(
        text: 'a [[Other note|label]] b [t](sub/n.md "T") c https://x.org/p. ![i](i.png) [[#Top]]',
      );
      expect(c.linkAt(5), 'wiki:Other%20note');
      expect(c.linkAt(27), 'sub/n.md');
      expect(c.linkAt(48), 'https://x.org/p');
      expect(c.linkAt(66), isNull);
      expect(c.linkAt(c.text.length - 3), '#Top');
      expect(c.linkAt(1), isNull);
    });

    test('outline and headings', () {
      final c = MarkdownController(text: '# One\n```\n# not\n```\n## Two **bold**\n# One');
      expect(c.outline().map((h) => h.id), ['one', 'two-bold', 'one-1']);
      expect(c.headingOffset('two-bold'), c.text.indexOf('## Two'));
      expect(c.headingOffset('Two bold'), c.text.indexOf('## Two'));
      expect(c.headingOffset('one-1'), c.text.lastIndexOf('# One'));
    });

    test('checkboxes count as the preview does', () {
      final c = MarkdownController(text: '```\n- [ ] code\n```\n- [ ] a\n- [x] b');
      c.toggleCheckbox(1);
      expect(c.text, '```\n- [ ] code\n```\n- [ ] a\n- [ ] b');
      c.toggleCheckbox(0);
      expect(c.text, '```\n- [ ] code\n```\n- [x] a\n- [ ] b');
    });
  });

  test('html export', () async {
    final page = await noteHtml(
      title: 'My <note>',
      body:
          '[TOC]\n\n# Top\n\n```dart\nvoid main() => print("<hi>");\n```\n\n![pic](pic.png)\n\n\$x^2\$ [[Other]] [[#Top|Top link]]\n\n'
          '<details><summary>S</summary>\n\nhidden\n</details>',
      frontMatter: 'tags: [a, b]',
      loadImage: (src) async => src == 'pic.png' ? ([1, 2, 3], 'image/png') : null,
    );
    expect(page, contains('<title>My &lt;note&gt;</title>'));
    expect(page, contains('<nav class="toc">'));
    expect(page, contains('<a href="#top">Top</a>'));
    expect(page, contains('<h1 id="top">Top</h1>'));
    expect(page, contains('<span class="hljs-keyword">void</span>'));
    expect(page, contains('"&lt;hi&gt;"'));
    expect(page, contains('src="data:image/png;base64,AQID"'));
    expect(page, contains('<span class="math">x^2</span>'));
    expect(page, contains('katex.min.js'));
    expect(page, contains('<span class="wikilink">Other</span>'));
    expect(page, contains('<a href="#top">Top link</a>'));
    expect(page, contains('<details><summary>S</summary>\n<p>hidden</p>\n</details>'));
    expect(page, contains('<tr><th>tags</th><td>a, b</td></tr>'));
    expect(page, isNot(contains('x-kind')));
    expect(page, isNot(contains('window.print')));
  });

  testWidgets('tables wider than the text are laid out small and invisible', (tester) async {
    const table = '| a | b |\n|---|---|\n| 1 | 2 |';
    final c = MarkdownController(text: 'text\n\n$table\n\nmore');
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) {
            context = ctx;
            return const SizedBox();
          },
        ),
      ),
    );
    List<TextStyle?> rowStyles() {
      final spans = c.buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false);
      return [
        for (final s in spans.children!.cast<TextSpan>())
          if (s.text!.startsWith('|')) s.style,
      ];
    }

    c.wrapWidth = 1000;
    expect(rowStyles().every((s) => s!.color != const Color(0x00000000)), isTrue);
    expect(c.wideTables, isEmpty);
    c.wrapWidth = 40;
    final styles = rowStyles();
    expect(styles, hasLength(3));
    expect(styles.every((s) => s!.color == const Color(0x00000000) && s.fontSize! < 16), isTrue);
    expect(c.wideTables.single.start, 'text\n\n'.length);
    expect(c.wideTables.single.end, 'text\n\n$table'.length);
    // Each row as high as in the strip, and room for the scrollbar.
    final row = c.wideTables.single.rowHeight;
    expect(styles.first!.fontSize! * styles.first!.height!, moreOrLessEquals(row));
    expect(styles.last!.fontSize! * styles.last!.height!, moreOrLessEquals(row + MarkdownController.tableBarSpace));
  });

  testWidgets('images get room below their links, and fold one by one', (tester) async {
    const text = 'Intro\n\n![A](a.png) and ![B](b.png)\n`![code](c.png)`\n![song](s.mp3)\nend';
    final c = MarkdownController(text: text)..images = true;
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) {
            context = ctx;
            return const SizedBox();
          },
        ),
      ),
    );
    TextSpan spans() => c.buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false);
    int rooms(TextSpan span) => span.children!.whereType<WidgetSpan>().length;

    // The "[" of each image link stands in for itself: the text keeps its
    // offsets. Not in code, not for audio.
    var span = spans();
    expect(rooms(span), 2);
    expect(span.toPlainText(includePlaceholders: false).length, text.length - 2);
    expect(span.toPlainText(includePlaceholders: true).length, text.length);
    final a = text.indexOf('![A]'), b = text.indexOf('![B]');
    expect([for (final i in c.inlineImages) (i.start, i.target, i.shown)], [(a, 'a.png', true), (b, 'b.png', true)]);
    expect(c.inlineImages.first.end, a + '![A](a.png)'.length);

    c.showImages([a], false);
    span = spans();
    expect(rooms(span), 1);
    expect(c.inlineImages.map((i) => i.shown), [false, true]);

    // Typing before it moves the folded one along; folded by default, the
    // one shown by hand shows.
    c.value = TextEditingValue(text: 'More. $text');
    spans();
    expect(c.inlineImages.map((i) => i.shown), [false, true]);
    c.imagesFolded = true;
    c.showImages([c.inlineImages.last.start], true);
    spans();
    expect(c.inlineImages.map((i) => i.shown), [false, true]);
    c.images = false;
    expect(rooms(spans()), 0);
    expect(c.inlineImages, isEmpty);
  });

  testWidgets('HTML tags and comments are muted in the editor', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) {
            context = ctx;
            return const SizedBox();
          },
        ),
      ),
    );
    final colors = Theme.of(context).colorScheme;
    List<TextSpan> spans(String text) {
      final c = MarkdownController(text: text);
      final out = c
          .buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false)
          .children!
          .cast<TextSpan>();
      expect(out.map((s) => s.text).join(), text); // the text stays as it is
      return out;
    }

    // The muted parts, those next to each other or over lines as one.
    List<String> muted(String text) {
      final out = <String>[];
      var was = false;
      for (final s in spans(text)) {
        final now = s.style?.color == colors.onSurfaceVariant || (was && s.text == '\n');
        if (now) was ? out.last += s.text! : out.add(s.text!);
        was = now;
      }
      return out;
    }

    expect(muted('Press <kbd class="a > b">Ctrl</kbd><br/> now <!-- or **later** --> ok'), [
      '<kbd class="a > b">',
      '</kbd><br/>',
      '<!-- or **later** -->',
    ]);
    expect(muted('- <u>a</u>'), ['<u>', '</u>']);
    expect(muted(r'a < b, <3, a<-b, \<div> and `<div>`, <https://x.org> <me@x.org>'), isEmpty);

    // Markdown between tags and around them keeps its looks.
    final bold = spans('<u>**in**</u> **<u>out</u>**');
    expect(bold.firstWhere((s) => s.text == '**in**').style!.fontWeight, FontWeight.bold);
    expect(bold.firstWhere((s) => s.text == 'out').style!.fontWeight, FontWeight.bold);
    expect(muted('<u>**in**</u> **<u>out</u>**'), ['<u>', '</u>', '<u>', '</u>']);
    // Links end at tags, and are none in them.
    final link = spans('<a href="https://x.org">text</a> <b>https://y.org</b>');
    expect(
      [
        for (final s in link)
          if (s.style?.color == colors.primary) s.text,
      ],
      ['https://y.org'],
    );

    // Comments over several lines: whatever is in them, up to their end.
    const long = '<!-- one\n\n# two\n- three\n\n| a | b |\n| - | - |\nend -->';
    expect(muted('$long after'), [long]);
    expect(muted('- a <!-- b\n  c --> d <!-- e\nf --> g'), ['<!-- b\n  c -->', '<!-- e\nf -->']);
    // Not without an end, past a paragraph, or from or to code.
    expect(muted('<!-- one\ntwo'), isEmpty);
    expect(muted('a <!-- one\n\ntwo -->'), isEmpty);
    expect(muted('`<!--` one\ntwo -->'), isEmpty);
    expect(muted('<!-- one\n\n```\n-->\n```'), ['```\n', '```']);
  });

  testWidgets('the preview renders everything and follows heading links', (tester) async {
    final key = GlobalKey<NoteMarkdownState>();
    final tapped = <String>[];
    final toggled = <int>[];
    final text = [
      '[TOC]',
      '# Start',
      'Go to [the end](#the-end), see[^n] and \$a^2\$ with ==mark==, H~2~O, <kbd>K</kbd>.',
      '- [ ] first',
      '<details><summary>More</summary>\n\n- [ ] hidden\n</details>',
      '- [ ] last',
      '| a | b |\n|---|--:|\n| 1 | 2 |',
      '```python\nprint(1)\n```',
      '\$\$\n\\frac{1}{2}\n\$\$',
      for (var i = 0; i < 40; i++) 'Filler paragraph $i.',
      '## The end',
      '[^n]: A footnote. [web](https://example.org)',
    ].join('\n\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [NoteMarkdown(key: key, data: text, onTapLink: tapped.add, onToggleCheckbox: toggled.add)],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(key.currentState!.headings.map((h) => h.id), ['start', 'the-end']);
    expect(find.text('Contents'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
    expect(find.text('print(1)', findRichText: true), findsOneWidget);
    expect(find.byIcon(Icons.copy), findsOneWidget);

    // Checkboxes count those in the folded section.
    final boxes = find.byType(Checkbox);
    expect(boxes, findsNWidgets(2));
    await tester.tap(boxes.last);
    expect(toggled, [2]);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(3));
    await tester.tap(find.byType(Checkbox).at(1));
    expect(toggled, [2, 1]);

    // Headings can be scrolled to, by the table of contents too.
    final heading = find.text('The end').last;
    expect(tester.getTopLeft(heading).dy, greaterThan(600));
    expect(key.currentState!.scrollTo('the-end'), isTrue);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(heading).dy, lessThan(600));
    expect(key.currentState!.scrollTo('Start'), isTrue);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Contents'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(heading).dy, greaterThan(600));
    await tester.tap(find.text('The end').first);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(heading).dy, lessThan(600));
    expect(tapped, isEmpty);
  });

  test('the preview scrolls along with the text between their headings', () {
    const text = (headings: {'a': 100.0, 'b': 300.0, 'gone': 350.0}, end: 1000.0);
    const preview = (headings: {'a': 400.0, 'b': 500.0, 'late': 600.0}, end: 2000.0);
    expect(scrollAlong(text, preview, 0, 2100), 0);
    expect(scrollAlong(text, preview, 50, 2100), 200);
    expect(scrollAlong(text, preview, 100, 2100), 400);
    expect(scrollAlong(text, preview, 200, 2100), 450);
    expect(scrollAlong(text, preview, 650, 2100), 1250);
    expect(scrollAlong(text, preview, 1000, 2100), 2000);
    // And back; past the note's end, as far as the text goes.
    expect(scrollAlong(preview, text, 450, 1000), 200);
    expect(scrollAlong(preview, text, 2050, 1000), 1000);
    // Headings in another order in the other are left out.
    const swapped = (headings: {'a': 500.0, 'b': 400.0}, end: 2000.0);
    expect(scrollAlong(text, swapped, 300, 2100), closeTo(500 + 1500 * 200 / 900, 1e-9));
    // Short enough not to scroll.
    expect(scrollAlong((headings: const <String, double>{}, end: 0.0), preview, 0, 2100), 0);
  });
}
