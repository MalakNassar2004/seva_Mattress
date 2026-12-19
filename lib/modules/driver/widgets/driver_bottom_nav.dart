import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';

/// Driver tabs, in bottom-nav order.
enum DriverTab { today, route, history, profile }

/// Floating bottom navigation for every DRIVER tab screen. Same look as the
/// Owner and Cashier bars.
class DriverBottomNav extends StatelessWidget {
  const DriverBottomNav({super.key, required this.current});

  final DriverTab current;

  static const Map<DriverTab, (IconData, IconData, String, String)> _items = {
    DriverTab.today: (
      Icons.today_outlined,
      Icons.today_rounded,
      'Today',
      DriverRoutes.today,
    ),
    DriverTab.route: (
      Icons.route_outlined,
      Icons.route_rounded,
      'Route',
      DriverRoutes.route,
    ),
    DriverTab.history: (
      Icons.history_rounded,
      Icons.history_rounded,
      'History',
      DriverRoutes.history,
    ),
    DriverTab.profile: (
      Icons.person_outline_rounded,
      Icons.person_rounded,
      'Profile',
      DriverRoutes.profile,
    ),
  };

  /// Navigation only: replaces the stack with the tab's root screen.
  static void goToTab(DriverTab tab) {
    final route = _items[tab]!.$4;
    if (Get.currentRoute == route) return;
    Get.offAllNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            for (final tab in DriverTab.values)
              Expanded(child: _buildTab(tab, tab == current)),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(DriverTab tab, bool active) {
    final item = _items[tab]!;
    final color = active ? AppColors.deepBlue : AppColors.grey;
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => goToTab(tab),
        child: Container(
          constraints: BoxConstraints(minHeight: 52.h),
          padding: EdgeInsets.symmetric(vertical: 4.h),
          decoration: BoxDecoration(
            color: active ? AppColors.lightBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(active ? item.$2 : item.$1, size: 22.sp, color: color),
              SizedBox(height: 2.h),
              Text(
                item.$3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
