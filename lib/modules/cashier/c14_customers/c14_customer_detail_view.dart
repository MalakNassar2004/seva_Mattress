import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// C14_CustomerDetail — contact, delivery addresses, order history.
/// No lifetime spend, no credit information.
/// Route: /cashier/customer-detail (arguments: customer name / id).
class C14CustomerDetailView extends StatelessWidget {
  const C14CustomerDetailView({super.key});

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onCallPressed() {
    // TODO(controller): start a phone call to the customer.
  }

  void onTextPressed() {
    // TODO(controller): open SMS to the customer.
  }

  void onEmailPressed() {
    // TODO(controller): open email to the customer.
  }

  void onOrderPressed(MockOrderHistoryRow order) {
    // TODO(controller): load the order by number.
    Get.toNamed(CashierRoutes.orderDetail, arguments: order.number);
  }

  void onNewOrderPressed() {
    // TODO(controller): start a new cart with this customer attached.
    CashierBottomNav.goToTab(CashierTab.sell);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    const c = MockCustomerDetail.customer;
    return Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    CashierTopBar(
                      onBack: onBackPressed,
                      backLabel: 'Customers',
                    ),
                    SizedBox(height: 18.h),
                    _buildProfile(c),
                    SizedBox(height: 16.h),
                    _buildContactButtons(),
                    SizedBox(height: 16.h),
                    _buildAddresses(),
                    SizedBox(height: 12.h),
                    _buildOrders(),
                    SizedBox(height: 12.h),
                    const AuditNote(
                      'Only details needed for orders and delivery are shown.',
                      icon: Icons.privacy_tip_outlined,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.92),
                  border: const Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                ),
                child: CashierPrimaryButton(
                  label: 'New order',
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: onNewOrderPressed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfile(MockCustomer c) {
    return Column(
      children: [
        InitialsAvatar(initials: c.initials, size: 72),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 6.w,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          children: [
            Text(
              c.name,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            if (c.isVip) const VipChip(),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          '${c.maskedPhone} · ${c.email}',
          style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
        ),
        SizedBox(height: 2.h),
        Text(
          MockCustomerDetail.since,
          style: TextStyle(fontSize: 12.sp, color: AppColors.greyLight),
        ),
      ],
    );
  }

  Widget _buildContactButtons() {
    Widget btn(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: AppShadows.small,
          ),
          child: Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18.r),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18.r),
              child: SizedBox(
                height: 72.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      child: Icon(icon, size: 19.sp, color: AppColors.deepBlue),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        btn(Icons.call_outlined, 'Call', onCallPressed),
        SizedBox(width: 10.w),
        btn(Icons.sms_outlined, 'Text', onTextPressed),
        SizedBox(width: 10.w),
        btn(Icons.mail_outline_rounded, 'Email', onEmailPressed),
      ],
    );
  }

  Widget _buildAddresses() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Delivery addresses'),
          SizedBox(height: 10.h),
          for (var i = 0; i < MockCustomerDetail.addresses.length; i++) ...[
            if (i > 0) const Divider(),
            _addressRow(MockCustomerDetail.addresses[i]),
          ],
        ],
      ),
    );
  }

  Widget _addressRow(MockAddress a) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.location_on_outlined, size: 20.sp, color: AppColors.grey),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      a.label,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    if (a.isDefault) ...[
                      SizedBox(width: 6.w),
                      const StatusChip(
                        label: 'Default',
                        fg: AppColors.deepBlue,
                        bg: AppColors.lightBlue,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 3.h),
                Text(
                  a.line,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.35,
                    color: AppColors.textDark,
                  ),
                ),
                if (a.note != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    a.note!,
                    style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrders() {
    return AppCard(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 8.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Order history'),
          SizedBox(height: 6.h),
          for (var i = 0; i < MockCustomerDetail.orders.length; i++) ...[
            if (i > 0) const Divider(),
            _orderRow(MockCustomerDetail.orders[i]),
          ],
        ],
      ),
    );
  }

  Widget _orderRow(MockOrderHistoryRow o) {
    return InkWell(
      onTap: () => onOrderPressed(o),
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 10.h, 4.w, 10.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColorsExtra.panelGrey,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 18.sp,
                color: AppColors.grey,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.number,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    o.date,
                    style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            OrderStatusChip(status: o.status),
            Icon(
              Icons.chevron_right_rounded,
              size: 22.sp,
              color: AppColors.greyLight,
            ),
          ],
        ),
      ),
    );
  }
}
