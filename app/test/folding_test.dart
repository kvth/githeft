import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/markdown/folding.dart';
import 'package:githeft/markdown/word_count.dart';
import 'package:githeft/widgets/link_completion.dart';
import 'package:githeft/widgets/markdown_controller.dart';

const note = '''# Title
intro

## Part one
text
- item
  - sub item
  - another

```dart
code
more code
```

### Deeper
deep text

## Part two
> quote
> more quote

::: warning
careful
:::
''';

void main() {
  test('fold regions nest as the headings do', () {
    final regions = findFoldRegions(note.split('\n'));
    String describe(FoldRegion r) => '${r.kind.name} ${r.header}:${r.first}-${r.last}';
    expect(regions.map(describe), [
      'heading 0:1-23', // to the end, without the blank line there
      'heading 3:4-15', // down to "## Part two", subheadings included
      'list 5:6-7',
      'code 9:10-12',
      'heading 14:15-15',
      'heading 17:18-23',
      'quote 18:19-19',
      'div 21:22-23',
    ]);
  });

  test('folded lines hide, and stay folded through edits around them', () {
    final c = MarkdownController(text: note);
    final part = c.foldRegions.firstWhere((r) => r.header == 3);
    c.fold(part);
    final hidden = c.hiddenLines()!;
    expect([
      for (var i = 0; i < hidden.length; i++)
        if (hidden[i]) i,
    ], List.generate(12, (i) => i + 4));

    // Typing before it moves it along.
    c.value = TextEditingValue(text: 'New line\n${c.text}', selection: const TextSelection.collapsed(offset: 8));
    expect(c.foldedLines, [4]);
    // Typing in its first line keeps it.
    final starts = c.lineStarts;
    final headerEnd = starts[5] - 1;
    c.value = TextEditingValue(
      text: c.text.replaceRange(headerEnd, headerEnd, '!'),
      selection: TextSelection.collapsed(offset: headerEnd + 1),
    );
    expect(c.foldedLines, [4]);
    expect(c.text.split('\n')[4], '## Part one!');
    // Typing after it keeps it.
    c.value = TextEditingValue(
      text: '${c.text}end\n',
      selection: TextSelection.collapsed(offset: c.text.length + 4),
    );
    expect(c.foldedLines, [4]);
    // Text typed right after it, where the heading's region would take
    // it in, stays out of the folded lines.
    final after = c.lineStarts[17];
    expect(c.text.split('\n')[17], '');
    c.value = TextEditingValue(
      text: c.text.replaceRange(after, after, 'typed'),
      selection: TextSelection.collapsed(offset: after + 5),
    );
    expect(c.foldedLines, [4]);
    expect(c.hiddenLines()![17], isFalse);
    expect(c.hiddenLines()![16], isTrue);
    // Changing what it hides unfolds it.
    final inside = c.lineStarts[6];
    c.value = TextEditingValue(
      text: c.text.replaceRange(inside, inside, 'x'),
      selection: TextSelection.collapsed(offset: inside + 1),
    );
    expect(c.foldedLines, isEmpty);
  });

  test('the cursor steps over folded lines, and a jump into them unfolds', () {
    final c = MarkdownController(text: note);
    final part = c.foldRegions.firstWhere((r) => r.header == 3);
    final starts = c.lineStarts;
    c.selection = TextSelection.collapsed(offset: starts[3] + 2);
    c.fold(part);
    // Down from the folded line: past the hidden ones.
    c.selection = TextSelection.collapsed(offset: starts[4] + 1);
    expect(c.selection.baseOffset, starts[16]);
    // Up into them: to the end of the folded line.
    c.selection = TextSelection.collapsed(offset: starts[15]);
    expect(c.selection.baseOffset, starts[4] - 1);
    // From far away, like a search: unfolded.
    c.selection = const TextSelection.collapsed(offset: 0);
    c.selection = TextSelection.collapsed(offset: starts[10]);
    expect(c.anyFolded, isFalse);
    expect(c.selection.baseOffset, starts[10]);

    // Folding with the cursor inside moves it out.
    c.selection = TextSelection.collapsed(offset: starts[10]);
    c.fold(part, recursive: true);
    expect(c.selection.baseOffset, starts[4] - 1);
    expect(c.foldedLines, [3, 5, 9, 14]);
    c.unfold(part);
    expect(c.foldedLines, [5, 9, 14]);
  });

  test('folding sections leaves every heading in sight', () {
    final c = MarkdownController(text: note)..foldSections();
    expect(c.foldedLines, [14, 17]);
    final hidden = c.hiddenLines()!;
    for (final line in [0, 3, 14, 17]) {
      expect(hidden[line], isFalse);
    }
  });

  test('marks of misspelled words move with the text and go when it changes', () {
    final c = MarkdownController(text: 'The teh and wrod.');
    c.setMisspellings(const [TextRange(start: 4, end: 7), TextRange(start: 12, end: 16)]);
    expect(c.misspellingAt(const TextSelection.collapsed(offset: 5)), const TextRange(start: 4, end: 7));
    expect(c.misspellingAt(const TextSelection(baseOffset: 12, extentOffset: 16)), const TextRange(start: 12, end: 16));
    expect(c.misspellingAt(const TextSelection.collapsed(offset: 9)), isNull);
    c.value = const TextEditingValue(text: 'So The teh and wrod.');
    expect(c.misspellings, const [TextRange(start: 7, end: 10), TextRange(start: 15, end: 19)]);
    c.value = const TextEditingValue(text: 'So The the and wrod.');
    expect(c.misspellings, const [TextRange(start: 15, end: 19)]);
  });

  test('counts words and characters', () {
    final count = TextCount.of(
      '---\ntags: [a]\n---\nHello, world! It\'s a well-known 日本語 text.\n\nSecond paragraph.\n',
    );
    expect(count.words, 6 + 3 + 2);
    expect(count.paragraphs, 2);
    expect(count.lines, 3);
    expect(TextCount.of('').words, 0);
    expect(TextCount.of('a b').characters, 3);
    expect(TextCount.of('a b').charactersNoSpaces, 2);
  });

  test('finds the link destination being typed', () {
    expect(linkSpotAt('see [x](notes/a', 15), (start: 8, typed: 'notes/a', image: false));
    expect(linkSpotAt('![pic](im', 9), (start: 7, typed: 'im', image: true));
    expect(linkSpotAt('[x](https://exa', 15), isNull);
    expect(linkSpotAt('[x](a b', 7), isNull);
    expect(linkSpotAt('[x](done) more', 14), isNull);
    expect(linkSpotAt('[x](a.md#par', 12), (start: 4, typed: 'a.md#par', image: false));
  });
}
