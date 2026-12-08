import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/owner_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Checkout screen.
enum C7CheckoutVariant {
  /// C7_Checkout — Full payment, Card (Clover Flex) selected.
  full,

  /// C7_Checkout_Cash — amount tendered, keypad, quick chips, change due.
  cash,

  /// C7_Checkout_Deposit — 50% deposit, balance owing, delivery date.
  deposit,

  /// C7_Checkout_Split — one approved card payment, remaining amount.
  split,

  /// C7_Checkout_Processing — pay button disabled with spinner.
  processing,

  /// C7_Checkout_Balance — collect the balance of #SM-10485 ($1,146.88),
  /// opened from C11 / C13 "Collect balance".
  balance,
}

/// C7_Checkout — take payment. Never shows a payment as complete before
/// it is confirmed; pay button disabled while processing.
/// Routes: /cashier/checkout (+ /cash, /deposit, /split, /processing,
/// /balance).
class C7CheckoutView extends StatelessWidget {
  const C7CheckoutView({super.key, this.variant = C7CheckoutVariant.full});

  final C7CheckoutVariant variant;

  bool get _cash => variant == C7CheckoutVariant.cash;
  bool get _deposit => variant == C7CheckoutVariant.deposit;
  bool get _split => variant == C7CheckoutVariant.split;
  bool get _processing => variant == C7CheckoutVariant.processing;
  bool get _balance => variant == C7CheckoutVariant.balance;

  int get _typeIndex => _deposit
      ? 1
      : _split
      ? 2
      : 0;

  MockPayMethod get _method => _cash ? MockPayMethod.cash : MockPayMethod.card;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save — cart stays locked until paid.
    Get.back();
  }

  void onPaymentTypeChanged(int index) {
    // TODO(controller): switch payment type (full / deposit / split).
    // Navigation between the static frames:
    final route = switch (index) {
      1 => CashierRoutes.checkoutDeposit,
      2 => CashierRoutes.checkoutSplit,
      _ => CashierRoutes.checkout,
    };
    if (Get.currentRoute != route) Get.offNamed(route);
  }

  void onMethodSelected(MockPayMethod method) {
    // TODO(controller): select payment method.
    // Navigation between the static frames (full payment only):
    if (_deposit || _split || _balance) return;
    final route = method == MockPayMethod.cash
        ? CashierRoutes.checkoutCash
        : CashierRoutes.checkout;
    if (Get.currentRoute != route) Get.offNamed(route);
  }

  void onOrderSummaryToggled(bool expanded) {
    // TODO(controller): nothing to load — summary lines come with the cart.
  }

  void onTenderedDigit(String digit) {
    // TODO(controller): append digit to the amount tendered.
  }

  void onTenderedBackspace() {
    // TODO(controller): remove the last digit of the amount tendered.
  }

  void onQuickCashSelected(String chip) {
    // TODO(controller): set tendered to exact / $2,300 / $2,400 / $2,500.
  }

  void onDepositChipSelected(String chip) {
    // TODO(controller): set deposit to 25% / 50% / custom amount.
  }

  void onDeliveryDatePressed() {
    // TODO(controller): open a date picker for the promised delivery date.
  }

  void onAddSplitPaymentPressed() {
    // TODO(controller): add another payment part (method + amount).
  }

  void onChargePressed() {
    // TODO(controller): start the payment (card → Clover Flex; cash /
    // other → record it). Disable the button while processing (show the
    // C7_Checkout_Processing frame) — never charge twice.
    if (_method == MockPayMethod.card) {
      Get.toNamed(CashierRoutes.terminal);
    } else {
      Get.toNamed(CashierRoutes.saleComplete);
    }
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
                    CashierPageTitle(
                      _balance ? MockCheckout.balanceTitle : MockCheckout.title,
                    ),
                    SizedBox(height: 14.h),
                    _buildAmountDue(),
                    if (!_balance) ...[
                      SizedBox(height: 16.h),
                      SegmentedTabs(
                        labels: MockCheckout.paymentTypes,
                        selectedIndex: _typeIndex,
                        onChanged: onPaymentTypeChanged,
                        style: SegmentedStyle.soft,
                      ),
                    ],
                    if (_deposit) ...[SizedBox(height: 16.h), _buildDeposit()],
                    if (_split) ...[SizedBox(height: 16.h), _buildSplit()],
                    SizedBox(height: 18.h),
                    const CashierSectionTitle('Payment method'),
                    SizedBox(height: 10.h),
                    _buildMethods(),
                    SizedBox(height: 14.h),
                    if (_cash) _buildCash() else _buildCardHint(),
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

  // ---------------- Amount due + summary ----------------
  Widget _buildAmountDue() {
    final amount = _balance ? MockCart.balanceOwing : MockCheckout.amountDue;
    return AppCard(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _balance
                ? MockCheckout.balanceOwingLabel
                : MockCheckout.amountDueLabel,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.grey,
            ),
          ),
          SizedBox(height: 4.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.deepBlue,
                letterSpacing: -0.8,
              ),
            ),
          ),
          if (_balance) ...[
            SizedBox(height: 4.h),
            Text(
              MockCheckout.balanceContext,
              style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
            ),
          ],
          Theme(
            data: ThemeData(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.only(bottom: 10.h),
              minTileHeight: 44.h,
              onExpansionChanged: onOrderSummaryToggled,
              iconColor: AppColors.primaryBlue,
              collapsedIconColor: AppColors.grey,
              title: Text(
                MockCheckout.summaryLabel,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              children: [
                for (final (label, value) in MockCheckout.summaryLines)
                  TotalsRow(label: label, value: value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Methods ----------------
  Widget _buildMethods() {
    Widget tile(MockPayMethod m, IconData icon, String label, String? sub) {
      return Expanded(
        child: _MethodTile(
          icon: icon,
          label: label,
          subtitle: sub,
          selected: m == _method,
          disabled: _processing,
          onTap: () => onMethodSelected(m),
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(
            MockPayMethod.cash,
            Icons.payments_outlined,
            MockCheckout.cashLabel,
            null,
          ),
          SizedBox(width: 8.w),
          tile(
            MockPayMethod.card,
            Icons.contactless_outlined,
            MockCheckout.cardLabel,
            MockCheckout.cardSub,
          ),
          SizedBox(width: 8.w),
          tile(
            MockPayMethod.other,
            Icons.account_balance_outlined,
            MockCheckout.otherLabel,
            MockCheckout.otherSub,
          ),
        ],
      ),
    );
  }

  Widget _buildCardHint() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsExtra.panelBorder),
      ),
      child: Row(
        children: [
          Icon(
            Icons.point_of_sale_rounded,
            size: 20.sp,
            color: AppColors.deepBlue,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              MockCheckout.cardHint,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.35,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Cash ----------------
  Widget _buildCash() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                MockCheckout.tenderedLabel,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                MockCheckout.tendered,
                style: TextStyle(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  letterSpacing: -0.6,
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F6EC),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.change_circle_outlined,
                      size: 18.sp,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        MockCheckout.changeDueLabel,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                    Text(
                      MockCheckout.changeDue,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final c in MockCheckout.quickCash)
              OptionChip(
                label: c,
                selected: c == MockCheckout.quickCashSelected,
                onTap: () => onQuickCashSelected(c),
              ),
          ],
        ),
        SizedBox(height: 14.h),
        CashierKeypad(
          onDigit: onTenderedDigit,
          onBackspace: onTenderedBackspace,
          bottomLeft: CashierKey(
            onTap: () => onTenderedDigit('00'),
            child: Text(
              '00',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Deposit ----------------
  Widget _buildDeposit() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel(label: 'Deposit'),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final c in MockCheckout.depositChips)
                OptionChip(
                  label: c,
                  selected: c == MockCheckout.depositSelected,
                  onTap: () => onDepositChipSelected(c),
                ),
            ],
          ),
          SizedBox(height: 14.h),
          TotalsRow(
            label: MockCheckout.depositAmountLabel,
            value: MockCheckout.depositAmount,
          ),
          TotalsRow(
            label: MockCheckout.balanceOwingLabel,
            value: MockCheckout.balanceOwing,
            valueColor: AppColors.warning,
          ),
          SizedBox(height: 12.h),
          const FieldLabel(label: MockCheckout.deliveryDateLabel),
          Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              onTap: onDeliveryDatePressed,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_outlined,
                      size: 20.sp,
                      color: AppColors.grey,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        MockCheckout.deliveryDate,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 22.sp,
                      color: AppColors.grey,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Split ----------------
  Widget _buildSplit() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Payments added'),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColorsExtra.panelGrey,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsExtra.panelBorder),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.credit_card_rounded,
                  size: 20.sp,
                  color: AppColors.deepBlue,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MockCheckout.splitPaidMethod,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        MockCheckout.splitPaidAmount,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusChip(
                  label: 'Approved',
                  fg: AppColors.success,
                  bg: Color(0xFFE7F6EC),
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          TotalsRow(
            label: MockCheckout.splitRemainingLabel,
            value: MockCheckout.splitRemaining,
            valueColor: AppColors.deepBlue,
          ),
          SizedBox(height: 10.h),
          CashierSecondaryButton(
            label: '+ Add payment',
            onPressed: onAddSplitPaymentPressed,
          ),
        ],
      ),
    );
  }

  // ---------------- Footer ----------------
  Widget _buildFooter() {
    final label = _processing
        ? MockCheckout.processingLabel
        : _cash
        ? MockCheckout.cashChargeLabel
        : _deposit
        ? MockCheckout.depositChargeLabel
        : _split
        ? MockCheckout.splitChargeLabel
        : _balance
        ? MockCheckout.balanceChargeLabel
        : MockCheckout.chargeLabel;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PaymentFooterNote(),
          SizedBox(height: 10.h),
          CashierPrimaryButton(
            label: label,
            icon: _cash ? Icons.payments_outlined : Icons.contactless_outlined,
            loading: _processing,
            onPressed: _processing ? null : onChargePressed,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Payment method tile
// ---------------------------------------------------------------------------
class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.disabled = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    final fg = selected ? AppColors.deepBlue : AppColors.textDark;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      label: label,
      child: Opacity(
        opacity: disabled && !selected ? 0.5 : 1,
        // Shadow outside the Material so it never tints the tile face.
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: selected ? null : AppShadows.small,
          ),
          child: Material(
            color: selected ? AppColors.lightBlue : AppColors.white,
            borderRadius: radius,
            child: InkWell(
              onTap: disabled ? null : onTap,
              borderRadius: radius,
              child: Container(
                constraints: BoxConstraints(minHeight: 96.h),
                padding: EdgeInsets.fromLTRB(10.w, 12.h, 10.w, 10.h),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: selected ? AppColors.primaryBlue : AppColors.border,
                    width: selected ? 1.6 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 22.sp, color: fg),
                        const Spacer(),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18.sp,
                            color: AppColors.primaryBlue,
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          height: 1.3,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
