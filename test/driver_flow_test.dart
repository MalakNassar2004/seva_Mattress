import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seva_mattress/app/routes/driver_routes.dart';
import 'package:seva_mattress/modules/driver/d1_today/d1_today_view.dart';
import 'package:seva_mattress/modules/driver/widgets/driver_widgets.dart';
import 'support/driver_harness.dart';

void main() {
  testWidgets('today to delivered, then next stop and last stop', (
    tester,
  ) async {
    await open(tester, DriverRoutes.today);
    expect(find.byType(D1TodayView), findsOneWidget);
    await tapText(tester, 'View details');
    expect(find.text('#ORD-10892'), findsOneWidget);

    await tapText(tester, 'Start delivery');
    expect(find.text('I have arrived'), findsOneWidget);
    await tapText(tester, 'I have arrived');
    await tapText(tester, 'Complete delivery');
    await clearToast(tester);
    expect(find.text('4 checks and a signature left'), findsOneWidget);

    // Disabled until the checklist and the signature are done.
    await tapText(tester, 'Confirm delivery');
    expect(find.text('Confirm this delivery?'), findsNothing);
    for (final check in [
      'Items inspected with customer',
      'Set up in the room',
      'Old mattress removed',
      'Packaging removed',
    ]) {
      await tapText(tester, check);
    }
    await sign(tester);
    expect(find.textContaining('left'), findsNothing);

    // The name is validated inline.
    await tapText(tester, 'Confirm delivery');
    expect(find.text('Confirm this delivery?'), findsNothing);
    expect(
      find.text('Enter the name of the person who signed'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, 'David T');
    await tester.pumpAndSettle();
    await tapText(tester, 'Confirm delivery');
    expect(find.text('Confirm this delivery?'), findsOneWidget);
    await tapText(tester, 'Yes, confirm delivery');
    expect(find.textContaining('Customer notified.'), findsOneWidget);

    await tapText(tester, 'Next stop');
    expect(find.text('#ORD-10895'), findsOneWidget);
    expect(find.text('Start delivery'), findsOneWidget);

    // Back from the next stop returns to Today, not to the success screen.
    await tapText(tester, 'Back');
    expect(find.byType(D1TodayView), findsOneWidget);
  });

  testWidgets('checklist hides old mattress when it was not requested', (
    tester,
  ) async {
    await open(tester, DriverRoutes.route);
    await tapText(tester, 'Elena Rostova');
    await tapText(tester, 'Start delivery');
    // Right after a status change, while the toast is still showing.
    await tapText(tester, 'I have arrived');
    await tapText(tester, 'Complete delivery');
    await clearToast(tester);
    expect(find.text('Old mattress removed'), findsNothing);
    expect(find.text('3 checks and a signature left'), findsOneWidget);
  });

  testWidgets('signing does not scroll the page, Clear empties the pad', (
    tester,
  ) async {
    await open(tester, DriverRoutes.complete);
    await tester.ensureVisible(find.byType(SignaturePad));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.byType(SignaturePad));
    await sign(tester);
    expect(tester.getTopLeft(find.byType(SignaturePad)), before);
    expect(find.text('Customer signs here'), findsNothing);
    await tapText(tester, 'Clear');
    expect(find.text('Customer signs here'), findsOneWidget);
  });

  testWidgets('report a problem: reason, note rule, date, submit', (
    tester,
  ) async {
    await open(tester, DriverRoutes.delivery);
    await tapText(tester, 'Report a problem');
    await tapText(tester, 'Submit report');
    expect(find.text('Dispatch has been notified'), findsNothing);

    await tapText(tester, 'Other');
    await tapText(tester, 'Submit report');
    expect(
      find.text('Describe the problem so dispatch can help'),
      findsOneWidget,
    );

    await tapText(tester, 'Gate locked');
    await tapText(tester, 'Choose a date');
    await tapText(tester, '15');
    await tapText(tester, 'Set date');
    expect(find.text('Tue, Dec 15'), findsOneWidget);

    await tapText(tester, 'Submit report');
    expect(find.text('Dispatch has been notified'), findsOneWidget);
    await tapText(tester, 'Back to today');
    expect(find.byType(D1TodayView), findsOneWidget);
  });

  testWidgets('back works while a toast is showing', (tester) async {
    await open(tester, DriverRoutes.today);
    await tapText(tester, 'View details');
    await tapText(tester, 'Call');
    expect(find.text('Calling David Thompson…'), findsOneWidget);
    await tapText(tester, 'Back');
    expect(find.byType(D1TodayView), findsOneWidget);
    await clearToast(tester);
  });

  testWidgets('navigate sheet, history filter and read-only detail', (
    tester,
  ) async {
    await open(tester, DriverRoutes.route);
    await tapText(tester, 'Navigate');
    expect(find.text('Copy address'), findsOneWidget);
    await tapText(tester, 'Open in Maps');
    expect(find.text('Copy address'), findsNothing);
    await clearToast(tester);

    await tapText(tester, 'History');
    await tapText(tester, 'Failed');
    expect(find.text('Priya Sandhu'), findsNothing);
    await tapText(tester, 'Tom Bradley');
    expect(find.text('Problem report'), findsOneWidget);
    expect(find.text('Report a problem'), findsNothing);
    expect(find.text('Call'), findsNothing);
  });

  testWidgets('sign out asks first', (tester) async {
    await open(tester, DriverRoutes.profile);
    await tapText(tester, 'Sign out');
    expect(find.text('Sign out?'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(find.text('Sign out?'), findsNothing);
    expect(find.text('Mike Reynolds'), findsOneWidget);
  });
}
