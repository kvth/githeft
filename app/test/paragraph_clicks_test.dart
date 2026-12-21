import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/widgets/paragraph_clicks.dart';

void main() {
  const long = 'A first line long enough to wrap onto several lines in a narrow field';
  const text = '$long\nsecond\n';

  /// What a triple click on the second line on screen of the first line
  /// of text selects, with or without ParagraphClicks.
  Future<String> tripleClick(WidgetTester tester, {required bool fixed}) async {
    final controller = TextEditingController(text: text);
    Widget field = TextField(controller: controller, maxLines: null, style: const TextStyle(fontSize: 20));
    if (fixed) field = ParagraphClicks(controller: controller, child: field);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 200, child: field),
          ),
        ),
      ),
    );
    final box = tester.getTopLeft(find.byType(TextField));
    // The middle of the second line on screen.
    final at = box + const Offset(60, 40);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 3; i++) {
      await mouse.down(at);
      await mouse.up();
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 500));
    return controller.selection.textInside(controller.text);
  }

  testWidgets('a triple click on Linux selects the whole line of text', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      final plain = await tripleClick(tester, fixed: false);
      expect(plain.length, lessThan(long.length), reason: 'Flutter selects one line on screen: "$plain"');
      expect(await tripleClick(tester, fixed: true), '$long\n');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
