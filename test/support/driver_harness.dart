import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:seva_mattress/app/routes/app_pages.dart';
import 'package:seva_mattress/modules/driver/widgets/driver_widgets.dart';

/// Pumps the app on a driver route (no google_fonts: tests have no network).
Future<void> open(
  WidgetTester tester,
  String route, {
  Size size = const Size(393, 852),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(Get.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      builder: (_, _) =>
          GetMaterialApp(initialRoute: route, getPages: AppPages.pages),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the current screen until [text] is built (lists are lazy), then
/// taps it. A tap that something else swallows fails the test.
Future<void> tapText(WidgetTester tester, String text) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  if (find.text(text).evaluate().isEmpty) {
    final list = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(DriverScreen).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    list.position.jumpTo(0);
    await tester.pumpAndSettle();
    while (find.text(text).evaluate().isEmpty &&
        list.position.pixels < list.position.maxScrollExtent) {
      list.position.jumpTo(
        (list.position.pixels + 200).clamp(0, list.position.maxScrollExtent),
      );
      await tester.pumpAndSettle();
    }
  }
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Lets a toast finish (3 s) so it leaves no timer behind.
Future<void> clearToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> sign(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(SignaturePad));
  await tester.pumpAndSettle();
  final start = tester.getTopLeft(find.byType(SignaturePad));
  final pen = await tester.startGesture(start + const Offset(60, 40));
  for (var i = 0; i < 5; i++) {
    await pen.moveBy(const Offset(8, 14));
  }
  await pen.up();
  await tester.pumpAndSettle();
}
