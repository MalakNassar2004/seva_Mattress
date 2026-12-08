import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';

/// Cashier tabs, in bottom-nav order.
enum CashierTab { home, sell, orders, customers, more }

/// Floating bottom navigation for every CASHIER tab screen.
/// Tabs: Home=C1, Sell=C2, Orders=C13, Customers=C14, More=C17.
/// Active = light-blue pill, deep-blue icon and bold label.
class CashierBottomNav extends StatelessWidget {
  const CashierBottomNav({super.key, required this.current});

  final CashierTab current;

  static const Map<CashierTab, (IconData, IconData, String, String)> _items = {
    CashierTab.home: (
      Icons.home_outlined,
      Icons.home_rounded,
      'Home',
      CashierRoutes.home,
    ),
    CashierTab.sell: (
      Icons.point_of_sale_outlined,
      Icons.point_of_sale_rounded,
      'Sell',
      CashierRoutes.sell,
    ),
    CashierTab.orders: (
      Icons.receipt_long_outlined,
      Icons.receipt_long_rounded,
      'Orders',
      CashierRoutes.orders,
    ),
    CashierTab.customers: (
      Icons.people_outline_rounded,
      Icons.people_rounded,
      'Customers',
      CashierRoutes.customers,
    ),
    CashierTab.more: (
      Icons.more_horiz_rounded,
      Icons.more_horiz_rounded,
      'More',
      CashierRoutes.more,
    ),
  };

  /// Navigation only: replaces the stack with the tab's root screen.
  static void goToTab(CashierTab tab) {
    // TODO(controller): keep tab state alive if needed (e.g. shell + IndexedStack).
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
            for (final tab in CashierTab.values)
              Expanded(child: _buildTab(tab, tab == current)),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(CashierTab tab, bool active) {
    final item = _items[tab]!;
    final color = active ? AppColors.deepBlue : AppColors.grey;
    return Semantics(
      button: true,
      selected: active,
      label: item.$3,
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
                  fontSize: 10.5.sp,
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
