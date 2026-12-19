import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../driver_mock.dart';
import '../widgets/driver_widgets.dart';

/// D4_Complete_Success — delivery saved. Route: /driver/complete/success
class D4SuccessView extends StatelessWidget {
  const D4SuccessView({super.key});

  void onNextStopPressed(MockStop next) {
    // Keeps the tab the driver came from under the next delivery.
    Get.offNamedUntil(
      DriverRoutes.delivery,
      (route) => route.isFirst,
      arguments: next,
    );
  }

  void onBackToTodayPressed() => Get.offAllNamed(DriverRoutes.today);

  @override
  Widget build(BuildContext context) {
    final stop = driverStopOf(context);
    final next = MockStops.after(stop);
    return DriverDoneScreen(
      title: 'Delivery completed.\nCustomer notified.',
      message: next == null
          ? 'That was your last stop today.'
          : 'Next: ${next.customer}, ${next.window}',
      stop: stop,
      status: DriverStatus.delivered,
      buttonLabel: next == null ? 'Back to today' : 'Next stop',
      onPressed: next == null
          ? onBackToTodayPressed
          : () => onNextStopPressed(next),
    );
  }
}
