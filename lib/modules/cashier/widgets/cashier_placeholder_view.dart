import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import 'cashier_bottom_nav.dart';

/// Temporary target for routes whose screen is not built yet, so the
/// navigation flow never hits an unknown route. Each one is replaced when
/// its screen is built; this file is deleted after C17.
class CashierPlaceholderView extends StatelessWidget {
  const CashierPlaceholderView({super.key, required this.title, this.tab});

  final String title;

  /// Set for tab roots: shows the bottom nav instead of a back pill.
  final CashierTab? tab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    if (tab == null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                        child: BackPill(label: 'Back', onTap: Get.back),
                      ),
                    Center(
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
                  ],
                ),
              ),
            ),
            if (tab != null) CashierBottomNav(current: tab!),
          ],
        ),
      ),
    );
  }
}
