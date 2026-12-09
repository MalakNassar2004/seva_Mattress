import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the order / quote detail.
enum C13DetailVariant {
  /// C13_OrderDetail — #ORD-10892, in production, 50% paid.
  order,

  /// C13_QuoteDetail — #QT-2036 (custom item), "Convert to order".
  quote,
}

/// C13_OrderDetail / C13_QuoteDetail — same layout. No cost info.
/// Routes: /cashier/order-detail · /cashier/quote-detail
/// (arguments: order / quote number).
class C13OrderDetailView extends StatelessWidget {
  const C13OrderDetailView({super.key, this.variant = C13DetailVariant.order});

  final C13DetailVariant variant;

  bool get _quote => variant == C13DetailVariant.quote;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onCollectBalancePressed() {
    // TODO(controller): open Checkout in balance mode for this order.
    Get.toNamed(CashierRoutes.checkoutBalance);
  }

  void onPrintPressed() {
    // TODO(controller): print the invoice (order) or the quote.
  }

  void onConvertToOrderPressed() {
    // TODO(controller): convert the quote into an order, then take the
    // deposit. Navigation kept for the flow (deposit checkout):
    Get.toNamed(CashierRoutes.checkoutDeposit);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    CashierTopBar(onBack: onBackPressed, backLabel: 'Orders'),
                    SizedBox(height: 14.h),
                    _buildHeader(),
                    SizedBox(height: 16.h),
                    if (!_quote) ...[
                      AppCard(child: _StatusTracker()),
                      SizedBox(height: 12.h),
                    ],
                    _buildItems(),
                    SizedBox(height: 12.h),
                    _buildPayments(),
                    if (!_quote) ...[SizedBox(height: 12.h), _buildDelivery()],
                    SizedBox(height: 12.h),
                    const AuditNote(MockCopy.auditFooter),
                  ],
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: CashierPageTitle(
                _quote ? MockQuoteDetail.number : MockOrderDetail.number,
              ),
            ),
            _quote
                ? const StatusChip(
                    label: MockQuoteDetail.validChip,
                    fg: AppColors.warning,
                    bg: Color(0xFFFEF3E2),
                    border: AppColorsExtra.warningBorder,
                    icon: Icons.schedule_rounded,
                  )
                : const OrderStatusChip(status: MockOrderDetail.status),
          ],
        ),
        SizedBox(height: 6.h),
        Wrap(
          spacing: 6.w,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _quote ? MockQuoteDetail.customer : MockOrderDetail.customer,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const VipChip(),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          _quote ? MockQuoteDetail.meta : MockOrderDetail.meta,
          style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
        ),
      ],
    );
  }

  Widget _buildItems() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Items'),
          SizedBox(height: 8.h),
          if (_quote) ...[
            TotalsRow(
              label: MockQuoteDetail.itemName,
              value: MockQuoteDetail.itemPrice,
            ),
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 4.h, bottom: 6.h),
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColorsExtra.panelGrey,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorsExtra.panelBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.precision_manufacturing_outlined,
                    size: 16.sp,
                    color: AppColors.grey,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      MockQuoteDetail.itemSpec,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final (l, r) in MockQuoteDetail.otherItems)
              TotalsRow(label: l, value: r),
          ] else
            for (final (l, r) in MockOrderDetail.items)
              TotalsRow(label: l, value: r),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: const Divider(),
          ),
          TotalsRow(
            label: 'Subtotal',
            value: _quote ? MockQuoteDetail.subtotal : MockCart.subtotal,
          ),
          TotalsRow(
            label: MockCart.gstLabel,
            value: _quote ? MockQuoteDetail.gst : MockCart.gst,
          ),
          TotalsRow(
            label: MockCart.pstLabel,
            value: _quote ? MockQuoteDetail.pst : MockCart.pst,
          ),
          SizedBox(height: 6.h),
          TotalsRow(
            label: 'Total',
            value: _quote ? MockQuoteDetail.total : MockCart.total,
            emphasis: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPayments() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Payments & deposits'),
          SizedBox(height: 10.h),
          if (_quote)
            Text(
              MockQuoteDetail.noPayments,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.4,
                color: AppColors.grey,
              ),
            )
          else ...[
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.credit_card_rounded,
                    size: 20.sp,
                    color: AppColors.deepBlue,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MockOrderDetail.depositMethod,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        MockOrderDetail.depositMeta,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  MockOrderDetail.depositAmount,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            ProgressBar(
              value: MockOrderDetail.paidProgress,
              color: AppColors.primaryBlue,
              trackColor: AppColorsExtra.progressTrack,
              height: 8,
            ),
            SizedBox(height: 6.h),
            Text(
              MockOrderDetail.paidLabel,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.deepBlue,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3E2),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorsExtra.warningBorder),
              ),
              child: const TotalsRow(
                label: 'Balance owing',
                value: MockOrderDetail.balanceOwing,
                valueColor: AppColors.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDelivery() {
    Widget row(IconData icon, String text) => Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: AppColors.grey),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.35,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Delivery'),
          SizedBox(height: 8.h),
          row(Icons.location_on_outlined, MockOrderDetail.deliveryAddress),
          row(Icons.event_outlined, MockOrderDetail.deliveryWindow),
          row(Icons.vpn_key_outlined, MockOrderDetail.deliveryAccess),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _quote
              ? CashierPrimaryButton(
                  label: 'Convert to order',
                  icon: Icons.assignment_turned_in_outlined,
                  onPressed: onConvertToOrderPressed,
                )
              : CashierPrimaryButton(
                  label: MockOrderDetail.collectLabel,
                  icon: Icons.account_balance_wallet_outlined,
                  onPressed: onCollectBalancePressed,
                ),
          SizedBox(height: 8.h),
          CashierSecondaryButton(
            label: _quote ? 'Print quote' : 'Print invoice',
            icon: Icons.print_outlined,
            onPressed: onPrintPressed,
          ),
        ],
      ),
    );
  }
}

/// Horizontal status tracker:
/// Ordered → In production → Ready → Out for delivery → Delivered.
class _StatusTracker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const steps = MockOrderDetail.tracker;
    final current = steps.indexWhere((s) => s.$1 == MockOrderDetail.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CashierSectionTitle('Status'),
        SizedBox(height: 14.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == 0
                                ? Colors.transparent
                                : i <= current
                                ? AppColors.success
                                : AppColors.border,
                          ),
                        ),
                        _dot(i < current, i == current),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == steps.length - 1
                                ? Colors.transparent
                                : i < current
                                ? AppColors.success
                                : AppColors.border,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      steps[i].$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        height: 1.2,
                        fontWeight: i == current
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: i == current
                            ? AppColors.primaryBlue
                            : i < current
                            ? AppColors.textDark
                            : AppColors.greyLight,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dot(bool done, bool current) {
    return Container(
      width: 22.w,
      height: 22.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? AppColors.success
            : current
            ? AppColors.lightBlue
            : AppColors.white,
        border: Border.all(
          color: done
              ? AppColors.success
              : current
              ? AppColors.primaryBlue
              : AppColors.border,
          width: current ? 2 : 1.4,
        ),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 14.sp, color: AppColors.white)
          : current
          ? Center(
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
