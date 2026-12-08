import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Sale complete screen.
enum C9SaleCompleteVariant {
  /// C9_SaleComplete — full card payment.
  full,

  /// C9_SaleComplete_Deposit — paid $1,146.88 + balance owing row.
  deposit,

  /// C9_SaleComplete_EmailSent — "Receipt sent to david.t@email.com".
  emailSent,

  /// C9_SaleComplete_PrinterOffline — warning card with "Retry".
  printerOffline,
}

/// C9_SaleComplete — confirmation + receipt actions.
/// Routes: /cashier/sale-complete (+ /deposit, /email-sent,
/// /printer-offline).
class C9SaleCompleteView extends StatelessWidget {
  const C9SaleCompleteView({
    super.key,
    this.variant = C9SaleCompleteVariant.full,
  });

  final C9SaleCompleteVariant variant;

  bool get _deposit => variant == C9SaleCompleteVariant.deposit;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onPrintReceiptPressed() {
    // TODO(controller): send the receipt to the printer; on failure show
    // C9_SaleComplete_PrinterOffline.
  }

  void onRetryPrintPressed() {
    // TODO(controller): retry printing.
  }

  void onEmailReceiptPressed() {
    // TODO(controller): email the receipt to the customer, then show the
    // toast: showCashierToast(MockSaleComplete.emailToast).
  }

  void onTextReceiptPressed() {
    // TODO(controller): text (SMS) the receipt to the customer.
  }

  void onNewSalePressed() {
    // TODO(controller): start a fresh cart.
    CashierBottomNav.goToTab(CashierTab.sell);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      // A finished sale has no "back" into the payment screens.
      canPop: false,
      child: Scaffold(
        body: SoftBackground(
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      ListView(
                        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                        children: [
                          _buildHeader(),
                          SizedBox(height: 20.h),
                          if (variant ==
                              C9SaleCompleteVariant.printerOffline) ...[
                            _buildPrinterOffline(),
                            SizedBox(height: 12.h),
                          ],
                          _buildPaymentSummary(),
                          SizedBox(height: 16.h),
                          _buildReceipt(),
                          SizedBox(height: 12.h),
                          const AuditNote(MockCopy.auditFooter),
                        ],
                      ),
                      if (variant == C9SaleCompleteVariant.emailSent)
                        Positioned(
                          left: 16.w,
                          right: 16.w,
                          bottom: 12.h,
                          child: const CashierToast(
                            message: MockSaleComplete.emailToast,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 84.w,
          height: 84.w,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F6EC),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.25),
              width: 6,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 44.sp,
            color: AppColors.success,
          ),
        ),
        SizedBox(height: 14.h),
        Text(
          MockSaleComplete.title,
          style: TextStyle(
            fontSize: 26.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            letterSpacing: -0.4,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          MockSaleComplete.invoice,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildPrinterOffline() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3E2),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColorsExtra.warningBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.print_disabled_outlined,
              size: 20.sp,
              color: AppColors.warning,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MockSaleComplete.printerOfflineTitle,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  MockSaleComplete.printerOfflineBody,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.35,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 84.w,
            child: CashierSecondaryButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              height: 44,
              fg: AppColors.warning,
              onPressed: onRetryPrintPressed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return AppCard(
      child: Column(
        children: [
          TotalsRow(
            label: MockSaleComplete.methodLabel,
            value: MockSaleComplete.method,
          ),
          TotalsRow(
            label: MockSaleComplete.refLabel,
            value: MockSaleComplete.ref,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: const Divider(),
          ),
          TotalsRow(
            label: MockSaleComplete.paidLabel,
            value: _deposit
                ? MockSaleComplete.paidDeposit
                : MockSaleComplete.paidFull,
            valueColor: AppColors.success,
          ),
          if (_deposit) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3E2),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorsExtra.warningBorder),
              ),
              child: TotalsRow(
                label: MockSaleComplete.balanceLabel,
                value: MockSaleComplete.balance,
                valueColor: AppColors.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReceipt() {
    Widget line(String l, String r, {bool bold = false}) => Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              l,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            r,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: AppColors.textDark,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    Widget dashed() => Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: List.generate(
          36,
          (i) => Expanded(
            child: Container(
              height: 1,
              color: i.isEven ? AppColors.border : Colors.transparent,
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CashierSectionTitle('Receipt preview'),
        SizedBox(height: 10.h),
        PhysicalShape(
          clipper: const _ZigzagClipper(),
          color: AppColors.white,
          elevation: 3,
          shadowColor: const Color(0x33101828),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 28.h),
            child: Column(
              children: [
                const BrandBadge(),
                SizedBox(height: 10.h),
                Text(
                  MockSaleComplete.storeLine,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  MockSaleComplete.storeAddress,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
                ),
                SizedBox(height: 6.h),
                Text(
                  MockSaleComplete.receiptMeta,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
                ),
                Text(
                  MockSaleComplete.receiptCashier,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
                ),
                dashed(),
                for (final (l, r) in MockSaleComplete.receiptItems) line(l, r),
                dashed(),
                line('Subtotal', MockCart.subtotal),
                line(MockCart.gstLabel, MockCart.gst),
                line(MockCart.pstLabel, MockCart.pst),
                line('Total', MockCart.total, bold: true),
                if (_deposit) ...[
                  line('Deposit paid', MockSaleComplete.paidDeposit),
                  line(MockSaleComplete.balanceLabel, MockSaleComplete.balance),
                ],
                dashed(),
                Text(
                  MockSaleComplete.thanks,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CashierPrimaryButton(
            label: 'Print receipt',
            icon: Icons.print_outlined,
            onPressed: onPrintReceiptPressed,
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: CashierSecondaryButton(
                  label: 'Email receipt',
                  icon: Icons.mail_outline_rounded,
                  onPressed: onEmailReceiptPressed,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: CashierSecondaryButton(
                  label: 'Text receipt',
                  icon: Icons.sms_outlined,
                  onPressed: onTextReceiptPressed,
                ),
              ),
            ],
          ),
          CashierTextLink(label: 'New sale', onTap: onNewSalePressed),
        ],
      ),
    );
  }
}

/// Receipt paper: straight top, zig-zag torn bottom edge.
class _ZigzagClipper extends CustomClipper<Path> {
  const _ZigzagClipper();

  @override
  Path getClip(Size size) {
    const tooth = 10.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth);
    final count = (size.width / tooth).floor();
    final step = size.width / count;
    for (var i = count; i > 0; i--) {
      final x = i * step;
      path
        ..lineTo(x - step / 2, size.height)
        ..lineTo(x - step, size.height - tooth);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_ZigzagClipper oldClipper) => false;
}
