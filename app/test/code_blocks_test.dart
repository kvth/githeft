import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/markdown/code_highlight.dart';
import 'package:githeft/widgets/markdown_controller.dart';
import 'package:githeft/widgets/wide_tables.dart';

void main() {
  test('code fences name their language in all the usual ways', () {
    expect(MarkdownController.fenceLanguage('```python'), 'python');
    expect(MarkdownController.fenceLanguage('  ~~~ js title="x.js"'), 'js');
    expect(MarkdownController.fenceLanguage('````{.rust .numberLines}'), 'rust');
    expect(MarkdownController.fenceLanguage('```'), '');
    expect(MarkdownController.fenceLanguage('text'), '');
  });

  test('common names find their languages, with the added ones', () {
    for (final (name, id) in [
      ('py', 'python'),
      ('sh', 'bash'),
      ('zsh', 'bash'),
      ('ts', 'typescript'),
      ('tsx', 'typescript'),
      ('yml', 'yaml'),
      ('jsonc', 'json'),
      ('html', 'xml'),
      ('vue', 'xml'),
      ('toml', 'ini'),
      ('terraform', 'hcl'),
      ('tf', 'hcl'),
      ('C++', 'cpp'),
    ]) {
      expect(languageId(name), id, reason: name);
    }
    expect(languageId('nonsense'), isNull);
    expect(languageName('cpp'), 'C++');
    expect(codeLanguages.map((l) => l.id), containsAll(['python', 'hcl', 'yaml']));
  });

  test('highlighted lines keep the text of every line', () {
    const code = 'resource "aws_s3_bucket" "b" {\n  bucket = "x-\${var.env}" # name\n\n  count = 2\n}';
    for (final language in ['hcl', 'python', 'yaml']) {
      final lines = highlightedLines(code, language, const TextStyle(), Brightness.light)!;
      expect([for (final l in lines) l.map((s) => s.text).join()], code.split('\n'), reason: language);
    }
    final hcl = highlightedLines(code, 'hcl', const TextStyle(), Brightness.light)!;
    expect(hcl.first.firstWhere((s) => s.text == 'resource').style?.color, isNotNull);
    expect(highlightedLines(code, 'nonsense', const TextStyle(), Brightness.light), isNull);
  });

  test('code blocks end at a fence like the one that opened them', () {
    // A longer fence closes a shorter one; ``` does not close ~~~, nor a
    // fence with text after it; the last block goes on to the end.
    final lines = '```md\n````\n```\nx\n``` no\n```\n~~~\n```\n~~~\n```'.split('\n');
    expect(MarkdownController.codeBlocks(lines), [
      (open: 0, close: 1, language: 'md'),
      (open: 2, close: 5, language: ''),
      (open: 6, close: 8, language: ''),
      (open: 9, close: null, language: ''),
    ]);
    // A longer fence holds shorter ones; ~~~ holds ```.
    expect(MarkdownController.codeBlocks('````\n```\n````\n~~~\n```\n~~~'.split('\n')), [
      (open: 0, close: 2, language: ''),
      (open: 3, close: 5, language: ''),
    ]);
  });

  test('the code block button starts blocks in a language and changes the one at the cursor', () {
    final c = MarkdownController(text: 'intro');
    c.selection = const TextSelection.collapsed(offset: 5);
    c.codeBlock('python');
    expect(c.text, 'intro\n\n```python\n\n```\n');
    expect(c.selection.baseOffset, 'intro\n\n```python\n'.length);
    expect(c.codeBlockAt(c.selection.baseOffset)?.language, 'python');

    c.text = 'a\n\n```py title="x"\nprint(1)\n```\nb';
    c.selection = TextSelection.collapsed(offset: c.text.indexOf('print') + 2);
    expect(c.setCodeBlockLanguage('rust'), isTrue);
    expect(c.text, 'a\n\n```rust title="x"\nprint(1)\n```\nb');
    expect(c.text.substring(c.selection.baseOffset), startsWith('int(1)'));
    c.setCodeBlockLanguage('');
    expect(c.text, 'a\n\n``` title="x"\nprint(1)\n```\nb');

    c.text = '```{.python .numberLines}\nx\n```';
    c.selection = const TextSelection.collapsed(offset: 27);
    c.setCodeBlockLanguage('go');
    expect(c.text, '```{.go .numberLines}\nx\n```');

    // In a code block, a new one goes after it.
    c.text = '```sh\nls\n```\nafter';
    c.selection = const TextSelection.collapsed(offset: 7);
    c.codeBlock('go');
    expect(c.text, '```sh\nls\n```\n\n```go\n\n```\n\nafter');

    c.text = 'no code';
    c.selection = const TextSelection.collapsed(offset: 2);
    expect(c.setCodeBlockLanguage('go'), isFalse);
    expect(c.codeBlockAt(2), isNull);
  });

  testWidgets('code and the front matter are coloured, and wide code scrolls instead of wrapping', (tester) async {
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
    const longLine = 'x = "a long line of code that does not fit into the width of the text at all"';
    final note =
        '---\ntitle: Note\ntags: [a, b]\n---\n\n# Heading\n\n```python\ndef f():\n    $longLine\n```\n\n| not | a table |';
    final c = MarkdownController(text: note);
    List<TextSpan> spans() => c
        .buildTextSpan(context: context, style: const TextStyle(fontSize: 16), withComposing: false)
        .children!
        .cast<TextSpan>();
    TextStyle? styleOf(String text) => spans().firstWhere((s) => s.text!.startsWith(text)).style;

    c.wrapWidth = 2000;
    // The text stays as it is.
    expect(spans().map((s) => s.text).join(), note);
    final colors = Theme.of(context).colorScheme;
    // YAML keys and Python keywords get colours of their own.
    expect(styleOf('title')?.color, isNot(colors.onSurfaceVariant));
    expect(styleOf('def')?.color, isNot(anyOf(isNull, colors.onSurface)));
    expect(styleOf('def')?.fontFamily, monoFont);
    expect(c.wideTables, isEmpty);

    c.wrapWidth = 200;
    spans();
    final wide = c.wideTables.single;
    expect(note.substring(wide.start, wide.end), 'def f():\n    $longLine');
    expect(wide.lines, hasLength(2));
    expect(wide.lines!.first.map((s) => s.text).join(), 'def f():');
    // Laid out small and invisible below the strip.
    expect(styleOf('def f():')?.color, const Color(0x00000000));
    expect(spans().map((s) => s.text).join(), note);

    // Folded, the block shows no strip.
    c.fold(c.foldRegions.firstWhere((r) => r.header == note.split('\n').indexOf('```python')));
    spans();
    expect(c.wideTables, isEmpty);
  });

  // The editor's: each line as high as its text.
  const noStrut = _NoStrut();
  const longLine = 'x = "a long line of code that does not fit into the width of the text at all"';
  for (final (lines, code) in [
    ('two lines', 'def f():\n    $longLine'),
    ('one line', longLine),
    ('an empty first line', '\n$longLine'),
  ]) {
    testWidgets('a wide code block of $lines leaves its fences in sight', (tester) async {
      final note = 'Before\n\n```python\n$code\n```\nAfter';
      final c = MarkdownController(text: note);
      final focus = FocusNode();
      final scroll = ScrollController();
      addTearDown(focus.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TextField(
                    controller: c..wrapWidth = 260,
                    focusNode: focus,
                    scrollController: scroll,
                    expands: true,
                    maxLines: null,
                    style: const TextStyle(fontSize: 16),
                    strutStyle: noStrut,
                    selectionHeightStyle: BoxHeightStyle.max,
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                  WideTables(controller: c, focus: focus, scroll: scroll, background: Colors.white),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(c.wideTables, hasLength(1));
      // Where the lines are, laid out as in the text field.
      final field = tester.element(find.byType(EditableText));
      final editable = tester.state<EditableTextState>(find.byType(EditableText)).renderEditable;
      final painter = TextPainter(
        text: c.buildTextSpan(
          context: field,
          style: DefaultTextStyle.of(
            field,
          ).style.merge(Theme.of(field).textTheme.bodyLarge).merge(const TextStyle(fontSize: 16)),
          withComposing: false,
        ),
        textDirection: TextDirection.ltr,
        strutStyle: noStrut,
      )..layout(maxWidth: editable.size.width);
      final lines = painter.computeLineMetrics();
      addTearDown(painter.dispose);
      double top(int i) => editable.localToGlobal(Offset(0, lines[i].baseline - lines[i].ascent)).dy;
      final rows = note.split('\n');
      expect(lines, hasLength(rows.length));
      final strip = tester.getRect(find.byType(CustomPaint).last);
      // Between the fences, not over them.
      expect(strip.top, closeTo(top(rows.indexOf('```python') + 1), 0.5));
      expect(strip.bottom, closeTo(top(rows.lastIndexOf('```')), 0.5));
    });
  }
}

class _NoStrut extends StrutStyle {
  const _NoStrut() : super(height: 1, leading: 0);

  @override
  double? get fontSize => 0;

  @override
  StrutStyle inheritFromTextStyle(TextStyle? other) => this;

  @override
  StrutStyle merge(StrutStyle? other) => this;
}
