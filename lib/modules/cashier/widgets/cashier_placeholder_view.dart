import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/app_widgets.dart';

/// Temporary target for routes whose screen is not built yet, so the
/// navigation flow never hits an unknown route. Removed once every cashier
/// screen exists.
class CashierPlaceholderView extends StatelessWidget {
  const CashierPlaceholderView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: Center(
          child: Text(
            '$title\n(coming next)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
