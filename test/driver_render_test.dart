import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seva_mattress/app/routes/driver_pages.dart';
import 'support/driver_harness.dart';

void main() {
  // Layout overflow throws, so rendering and scrolling each frame checks it.
  for (final size in const [Size(393, 852), Size(360, 640)]) {
    for (final page in DriverPages.pages) {
      testWidgets('${page.name} renders at ${size.width.toInt()} px without '
          'any amount', (tester) async {
        await open(tester, page.name, size: size);
        for (var i = 0; i < 6; i++) {
          final texts = tester
              .widgetList<RichText>(find.byType(RichText))
              .map((t) => t.text.toPlainText());
          expect(texts.where((t) => t.contains(r'$')), isEmpty);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -400),
            warnIfMissed: false,
          );
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
