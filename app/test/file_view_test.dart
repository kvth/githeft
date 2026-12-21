import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/gen/githeft/v1/githeft.pb.dart' show EditorSettings;
import 'package:githeft/widgets/code_editing.dart';
import 'package:githeft/widgets/file_view.dart';
import 'package:githeft/widgets/svg_image.dart';

/// A value with the selection between [ and ] in [text], or the cursor at |.
TextEditingValue sel(String text) {
  final bar = text.indexOf('|');
  if (bar >= 0) {
    return TextEditingValue(
      text: text.replaceFirst('|', ''),
      selection: TextSelection.collapsed(offset: bar),
    );
  }
  final a = text.indexOf('['), b = text.indexOf(']') - 1;
  return TextEditingValue(
    text: text.replaceFirst('[', '').replaceFirst(']', ''),
    selection: TextSelection(baseOffset: a, extentOffset: b),
  );
}

/// The value with its selection written back as [ ] or |.
String show(TextEditingValue v) {
  final s = v.selection;
  if (s.isCollapsed) return v.text.replaceRange(s.start, s.start, '|');
  return v.text.replaceRange(s.end, s.end, ']').replaceRange(s.start, s.start, '[');
}

void main() {
  group('file kinds', () {
    test('by name', () {
      expect(fileKindOf('a/photo.JPG'), FileKind.image);
      expect(fileKindOf('drawing.svg'), FileKind.image);
      expect(fileKindOf('scan.heic'), FileKind.image);
      expect(fileKindOf('paper.pdf'), FileKind.pdf);
      expect(fileKindOf('data.csv'), FileKind.table);
      expect(fileKindOf('data.tsv'), FileKind.table);
      expect(fileKindOf('main.py'), FileKind.text);
      expect(fileKindOf('config.yml'), FileKind.text);
      expect(fileKindOf('Makefile'), FileKind.text);
      expect(fileKindOf('server.log'), FileKind.text);
      expect(fileKindOf('archive.zip'), FileKind.other);
      expect(fileKindOf('report.docx'), FileKind.other);
    });

    test('by content', () {
      expect(fileKindOfData('notes', utf8.encode('just text\n'), ''), FileKind.text);
      expect(fileKindOfData('blob', [0x50, 0x4B, 0x03, 0x04, 0, 0, 1], ''), FileKind.other);
      expect(fileKindOfData('download', utf8.encode('%PDF-1.7\n...'), ''), FileKind.pdf);
      expect(fileKindOfData('x.bin', utf8.encode('%PDF-1.4'), 'application/pdf'), FileKind.pdf);
    });

    test('languages', () {
      expect(languageOf('main.py'), 'python');
      expect(languageOf('a/b/config.yml'), 'yaml');
      expect(languageOf('Dockerfile'), 'dockerfile');
      expect(languageOf('notes.txt'), isNull);
      expect(languageOf('README'), isNull);
      expect(isCodeName('main.dart'), isTrue);
      expect(isCodeName('server.log'), isFalse);
    });

    test('svg', () {
      expect(isSvg(utf8.encode('<?xml version="1.0"?>\n<svg xmlns="http://www.w3.org/2000/svg"/>'), ''), isTrue);
      expect(isSvg(utf8.encode('<svg/>'), 'image/svg+xml'), isTrue);
      expect(isSvg(utf8.encode('<svg/>'), 'image/png'), isFalse);
      expect(isSvg(utf8.encode('<html><body>'), 'text/html'), isFalse);
    });
  });

  group('text content', () {
    test('keeps line ends and the byte order mark', () {
      final c = TextContent.decode([0xEF, 0xBB, 0xBF, ...utf8.encode('a\r\nb\r\n')])!;
      expect(c.text, 'a\nb\n');
      expect(c.crlf, isTrue);
      expect(c.bom, isTrue);
      expect(c.encode('a\nc\n'), '\uFEFFa\r\nc\r\n');
      expect(c.decodeText('\uFEFFa\r\nc\r\n'), 'a\nc\n');
    });

    test('mixed line ends stay as they are', () {
      final c = TextContent.decode(utf8.encode('a\r\nb\nc'))!;
      expect(c.crlf, isFalse);
      expect(c.text, 'a\r\nb\nc');
      expect(c.encode(c.text), 'a\r\nb\nc');
    });

    test('other encodings are not taken', () {
      expect(TextContent.decode(latin1.encode('Grüße')), isNull);
    });
  });

  group('csv', () {
    test('quotes, separators in cells and line breaks', () {
      expect(parseCsv('name,note\n"Smith, J","said ""hi""\nthen left"\nx,y\n'), [
        ['name', 'note'],
        ['Smith, J', 'said "hi"\nthen left'],
        ['x', 'y'],
      ]);
    });

    test('semicolons and tabs', () {
      expect(parseCsv('a;b;c\r\n1,5;2;3'), [
        ['a', 'b', 'c'],
        ['1,5', '2', '3'],
      ]);
      expect(parseCsv('a\tb\n1\t2', tabs: true), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });
  });

  group('indenting', () {
    test('Tab at the cursor inserts the unit', () {
      expect(show(indentLines(sel('if x:\n|pass'), '    ')), 'if x:\n    |pass');
    });

    test('a selection indents and outdents its lines', () {
      expect(show(indentLines(sel('a\n[b\nc]\nd'), '  ')), 'a\n  [b\n  c]\nd');
      expect(show(indentLines(sel('a\n  [b\n  c]\nd'), '  ', out: true)), 'a\n[b\nc]\nd');
      expect(show(indentLines(sel('\t[x\n    y]'), '\t', out: true)), '[x\ny]');
    });

    test('a selection ending at a line start leaves that line', () {
      expect(show(indentLines(sel('[a\n]b'), '\t')), '\t[a\n]b');
    });

    test('outdenting at the cursor', () {
      expect(show(indentLines(sel('    ret|urn'), '    ', out: true)), 'ret|urn');
    });

    test('the unit from .editorconfig, else from the file', () {
      expect(indentUnit('a\n', EditorSettings(indentWithTabs: true)), '\t');
      expect(indentUnit('a\n', EditorSettings(indentWithTabs: false, indentSize: 2)), '  ');
      expect(indentUnit('a:\n\tb\n\tc\n', null), '\t');
      expect(indentUnit('a:\n  b:\n    c\n', null), '  ');
      expect(indentUnit('/*\n * x\n */\n', null), '    ');
      expect(indentUnit('a: 1\n', null, language: 'yaml'), '  ');
    });

    test('new lines keep the indentation', () {
      final f = AutoIndentFormatter();
      final old = sel('def f():\n    x = 1|');
      final typed = TextEditingValue(
        text: '${old.text}\n',
        selection: TextSelection.collapsed(offset: old.text.length + 1),
      );
      expect(show(f.formatEditUpdate(old, typed)), 'def f():\n    x = 1\n    |');
      // Pasting text with a line break is left alone.
      final pasted = TextEditingValue(
        text: '${old.text}\nab',
        selection: TextSelection.collapsed(offset: old.text.length + 3),
      );
      expect(f.formatEditUpdate(old, pasted), pasted);
    });
  });

  test('tidying as .editorconfig says', () {
    expect(tidyText('a  \nb\t\n', EditorSettings(trimTrailingWhitespace: true)), 'a\nb\n');
    expect(tidyText('a', EditorSettings(finalNewline: true)), 'a\n');
    expect(tidyText('a\n\n', EditorSettings(finalNewline: true)), 'a\n\n');
    expect(tidyText('a\n\n', EditorSettings(finalNewline: false)), 'a');
    expect(tidyText('a  \n', EditorSettings()), 'a  \n');
    expect(tidyText('a  \n', null), 'a  \n');
  });

  test('decorated spans keep the colours and add marks', () {
    const base = TextStyle(fontSize: 10);
    const red = TextStyle(color: Color(0xFFFF0000));
    final root = const TextSpan(
      style: base,
      children: [
        TextSpan(text: 'ab'),
        TextSpan(style: red, text: 'cd'),
      ],
    );
    final out = decorateSpan(root, base, [
      (const TextRange(start: 1, end: 3), const TextStyle(backgroundColor: Color(0xFF00FF00))),
    ]);
    final parts = [for (final c in out.children!.cast<TextSpan>()) (c.text, c.style?.color, c.style?.backgroundColor)];
    expect(parts, [
      ('a', null, null),
      ('b', null, const Color(0xFF00FF00)),
      ('c', const Color(0xFFFF0000), const Color(0xFF00FF00)),
      ('d', const Color(0xFFFF0000), null),
    ]);
    expect(out.toPlainText(), 'abcd');
  });
}
