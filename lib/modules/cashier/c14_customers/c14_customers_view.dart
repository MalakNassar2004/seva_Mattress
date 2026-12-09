import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// C14_Customers — find a customer (cashier view: contact details needed
/// for orders only; no spend, no credit).
/// Route: /cashier/customers
class C14CustomersView extends StatelessWidget {
  const C14CustomersView({super.key});

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onSearchChanged(String query) {
    // TODO(controller): search customers by name, phone or email.
  }

  void onCustomerPressed(MockCustomer customer) {
    // TODO(controller): load the customer.
    Get.toNamed(CashierRoutes.customerDetail, arguments: customer.name);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    const CashierPageTitle(MockCustomersScreen.title),
                    SizedBox(height: 14.h),
                    CashierSearchField(
                      hint: MockCustomersScreen.searchHint,
                      onChanged: onSearchChanged,
                    ),
                    SizedBox(height: 16.h),
                    for (final c in MockCustomersScreen.customers) ...[
                      _CustomerCard(
                        customer: c,
                        onTap: () => onCustomerPressed(c),
                      ),
                      SizedBox(height: 10.h),
                    ],
                    SizedBox(height: 6.h),
                    const AuditNote(
                      'Only details needed for orders and delivery are shown.',
                      icon: Icons.privacy_tip_outlined,
                    ),
                  ],
                ),
              ),
            ),
            const CashierBottomNav(current: CashierTab.customers),
          ],
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, required this.onTap});

  final MockCustomer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 8.w, 14.h),
            child: Row(
              children: [
                InitialsAvatar(initials: customer.initials, size: 46),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 13.sp,
                            color: AppColors.grey,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            customer.maskedPhone,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (customer.isVip) ...[const VipChip(), SizedBox(width: 4.w)],
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.sp,
                  color: AppColors.greyLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
