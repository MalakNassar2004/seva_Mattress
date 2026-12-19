import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../driver_mock.dart';
import '../widgets/driver_widgets.dart';

/// D5_Report_Submitted. Route: /driver/report/submitted
class D5SubmittedView extends StatelessWidget {
  const D5SubmittedView({super.key});

  void onBackToTodayPressed() => Get.offAllNamed(DriverRoutes.today);

  @override
  Widget build(BuildContext context) {
    return DriverDoneScreen(
      title: 'Dispatch has been notified',
      message: 'They will contact the customer and plan the next step.',
      stop: driverStopOf(context),
      status: DriverStatus.failed,
      buttonLabel: 'Back to today',
      onPressed: onBackToTodayPressed,
    );
  }
}
