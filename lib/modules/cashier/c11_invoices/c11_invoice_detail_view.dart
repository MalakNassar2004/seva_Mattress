import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// C11_InvoiceDetail — #SM-10485: items, taxes, payments, balance and
/// timeline. Refund / exchange needs a manager (→ C12).
/// Route: /cashier/invoice-detail (arguments: invoice number).
class C11InvoiceDetailView extends StatelessWidget {
  const C11InvoiceDetailView({super.key});

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onPrintPressed() {
    // TODO(controller): print this invoice.
  }

  void onEmailPressed() {
    // TODO(controller): email this invoice to the customer.
  }

  void onCollectBalancePressed() {
    // TODO(controller): open Checkout in balance mode for this invoice.
    Get.toNamed(CashierRoutes.checkoutBalance);
  }

  void onRequestRefundPressed() {
    // TODO(controller): pass this invoice to the refund / exchange request.
    Get.toNamed(CashierRoutes.refundRequest);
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
                    CashierTopBar(onBack: onBackPressed),
                    SizedBox(height: 14.h),
                    _buildHeader(),
                    SizedBox(height: 16.h),
                    _buildItems(),
                    SizedBox(height: 12.h),
                    _buildPayments(),
                    SizedBox(height: 12.h),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CashierSectionTitle('Timeline'),
                          SizedBox(height: 14.h),
                          const StepTimeline(steps: MockInvoiceDetail.timeline),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _buildRefundRow(),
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
            const Expanded(child: CashierPageTitle(MockInvoiceDetail.number)),
            const InvoiceStatusChip(status: MockInvoiceDetail.status),
          ],
        ),
        SizedBox(height: 6.h),
        Wrap(
          spacing: 6.w,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              MockInvoiceDetail.customer,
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
          MockInvoiceDetail.meta,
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
          for (final (l, r) in MockInvoiceDetail.items)
            TotalsRow(label: l, value: r),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: const Divider(),
          ),
          const TotalsRow(label: 'Subtotal', value: MockCart.subtotal),
          const TotalsRow(label: MockCart.gstLabel, value: MockCart.gst),
          const TotalsRow(label: MockCart.pstLabel, value: MockCart.pst),
          SizedBox(height: 6.h),
          const TotalsRow(
            label: 'Total',
            value: MockCart.total,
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
          const CashierSectionTitle('Payments'),
          SizedBox(height: 10.h),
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
                      MockInvoiceDetail.paymentMethod,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      MockInvoiceDetail.paymentRef,
                      style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MockInvoiceDetail.paymentAmount,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  const StatusChip(
                    label: MockInvoiceDetail.paymentType,
                    fg: AppColors.deepBlue,
                    bg: AppColors.lightBlue,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3E2),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColorsExtra.warningBorder),
            ),
            child: const TotalsRow(
              label: 'Balance owing',
              value: MockInvoiceDetail.balanceOwing,
              valueColor: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  /// Restricted action: a cashier can only *request* a refund / exchange.
  Widget _buildRefundRow() {
    final radius = BorderRadius.circular(18.r);
    return Material(
      color: AppColors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onRequestRefundPressed,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: 56.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.assignment_return_outlined,
                size: 20.sp,
                color: AppColors.textDark,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  MockInvoiceDetail.refundLabel,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const StatusChip(
                label: MockInvoiceDetail.refundChip,
                fg: AppColors.warning,
                bg: Color(0xFFFEF3E2),
                border: AppColorsExtra.warningBorder,
                icon: Icons.lock_outline_rounded,
              ),
            ],
          ),
        ),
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
          Row(
            children: [
              Expanded(
                child: CashierSecondaryButton(
                  label: 'Print',
                  icon: Icons.print_outlined,
                  height: 44,
                  onPressed: onPrintPressed,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: CashierSecondaryButton(
                  label: 'Email',
                  icon: Icons.mail_outline_rounded,
                  height: 44,
                  onPressed: onEmailPressed,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          CashierPrimaryButton(
            label: MockInvoiceDetail.collectLabel,
            icon: Icons.account_balance_wallet_outlined,
            onPressed: onCollectBalancePressed,
          ),
        ],
      ),
    );
  }
}
