import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/widgets/document_map.dart';
import 'package:githeft/widgets/markdown_controller.dart';

/// Short lines, headings and paragraphs that wrap over many rows, so the
/// map's rows are not in step with the text's height.
String note(int sections) => [
  for (var i = 0; i < sections; i++) ...[
    '# Heading $i',
    'a short line',
    List.filled(12 + i % 7 * 9, 'word').join(' '),
    '',
    '- item',
    '- item',
  ],
].join('\n');

void main() {
  for (final (name, sections) in [('fits', 8), ('is taller than its room', 60)]) {
    testWidgets('the slider stays under the finger when the map $name', (tester) async {
      final controller = MarkdownController(text: note(sections));
      final focus = FocusNode();
      final scroll = ScrollController();
      addTearDown(() {
        controller.dispose();
        focus.dispose();
        scroll.dispose();
      });
      await tester.binding.setSurfaceSize(const Size(600, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focus,
                    scrollController: scroll,
                    maxLines: null,
                    expands: true,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: DocumentMap(controller: controller, focus: focus, scroll: scroll),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final map = find.byType(DocumentMap);
      final origin = tester.getTopLeft(map);
      (double, double) slider() {
        final paint = tester.widget<CustomPaint>(find.descendant(of: map, matching: find.byType(CustomPaint)));
        return (paint.painter as dynamic).slider as (double, double);
      }

      bool atEnd() =>
          scroll.offset <= scroll.position.minScrollExtent || scroll.offset >= scroll.position.maxScrollExtent;

      // A tap puts the slider's middle under the finger.
      await tester.tapAt(origin + const Offset(20, 150));
      await tester.pump();
      var (top, bottom) = slider();
      if (!atEnd()) expect((top + bottom) / 2, moreOrLessEquals(150, epsilon: 1.5));

      // Pressing elsewhere and dragging, once past the touch slop, holds it
      // there, down and back up.
      final gesture = await tester.startGesture(origin + const Offset(20, 60));
      await tester.pump();
      double? grab;
      for (final y in [for (var y = 90.0; y <= 340; y += 7) y, for (var y = 340.0; y >= 20; y -= 11) y]) {
        await gesture.moveTo(origin + Offset(20, y));
        await tester.pump();
        (top, bottom) = slider();
        if (atEnd()) continue;
        expect(y, inInclusiveRange(top - 1, bottom + 1), reason: 'finger at $y, slider $top–$bottom');
        grab ??= y - top;
        expect(y - top, moreOrLessEquals(grab, epsilon: 1.5), reason: 'finger at $y, slider $top–$bottom');
      }
      await gesture.up();
      expect(grab, isNotNull);
    });
  }
}
