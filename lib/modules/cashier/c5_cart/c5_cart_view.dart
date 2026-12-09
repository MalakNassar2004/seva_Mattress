import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../c6_customer_picker/c6_customer_picker_sheet.dart';
import '../c16_manager_approval/c16_manager_approval_sheet.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Cart screen.
enum C5CartVariant {
  /// C5_Cart — David Thompson (VIP), Queen + Pillow.
  normal,

  /// C5_Cart_NoCustomer — dashed "+ Add customer" row.
  noCustomer,

  /// C5_Cart_CustomItem — custom mattress line with its spec block.
  customItem,

  /// C5_Cart_DiscountApproval — order discount 15% (above 10% limit):
  /// warning field + NEEDS APPROVAL; checkout disabled until approved.
  discountApproval,

  /// C5_Cart_Empty — "Your cart is empty." + "Go to Sell".
  empty,

  /// C5_Cart_ClearConfirm — "Clear cart?" confirmation sheet.
  clearConfirm,

  /// C5_Cart_Held — "Cart held" success toast.
  held,
}

/// C5_Cart — review lines, customer, discount and totals before checkout.
/// Routes: /cashier/cart (+ /no-customer, /custom-item, /discount-approval,
/// /empty, /clear-confirm, /held).
class C5CartView extends StatelessWidget {
  const C5CartView({super.key, this.variant = C5CartVariant.normal});

  final C5CartVariant variant;

  bool get _empty => variant == C5CartVariant.empty;
  bool get _noCustomer => variant == C5CartVariant.noCustomer;
  bool get _custom => variant == C5CartVariant.customItem;
  bool get _needsApproval => variant == C5CartVariant.discountApproval;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save — cart stays as is.
    Get.back();
  }

  void onHoldPressed() {
    // TODO(controller): park this cart, show the "Cart held" toast
    // (showCashierToast(MockCartScreen.heldToast)), then open Held carts.
    Get.toNamed(CashierRoutes.heldCarts);
  }

  void onClearPressed() {
    // TODO(controller): nothing to load — asks for confirmation first.
    CashierConfirmSheet.open(_clearSheet());
  }

  void onClearConfirmed() {
    // TODO(controller): empty the cart and remove the customer.
    Get.back();
  }

  void onAddCustomerPressed() {
    // TODO(controller): nothing to load — opens the C6 picker sheet.
    C6CustomerPickerSheet.open();
  }

  void onChangeCustomerPressed() {
    // TODO(controller): nothing to load — opens the C6 picker sheet.
    C6CustomerPickerSheet.open();
  }

  void onQuantityMinus(MockCartLine line) {
    // TODO(controller): decrease this line's quantity (min 1).
  }

  void onQuantityPlus(MockCartLine line) {
    // TODO(controller): increase this line's quantity (max available).
  }

  void onRemoveLine(MockCartLine line) {
    // TODO(controller): remove this line from the cart.
  }

  void onOrderDiscountChanged(String value) {
    // TODO(controller): check role limit (10%); above it show the
    // NEEDS APPROVAL frame (C5_Cart_DiscountApproval).
  }

  void onSaleNotesChanged(String value) {
    // TODO(controller): store the sale note.
  }

  void onRequestApprovalPressed() {
    // TODO(controller): build the approval request (order discount 15%).
    C16ManagerApprovalSheet.open();
  }

  void onCheckoutPressed() {
    // TODO(controller): lock the cart totals before payment.
    Get.toNamed(CashierRoutes.checkout);
  }

  void onGoToSellPressed() {
    // TODO(controller): nothing to load — opens Sell (C2).
    CashierBottomNav.goToTab(CashierTab.sell);
  }

  CashierConfirmSheet _clearSheet() => CashierConfirmSheet(
    icon: Icons.remove_shopping_cart_outlined,
    title: MockCartScreen.clearTitle,
    message: MockCartScreen.clearMessage,
    confirmLabel: 'Clear cart',
    cancelLabel: 'Keep cart',
    onConfirm: onClearConfirmed,
  );

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: Column(
                  children: [
                    CashierTopBar(onBack: onBackPressed),
                    SizedBox(height: 14.h),
                    _buildTitleRow(),
                  ],
                ),
              ),
              Expanded(
                child: _empty
                    ? _buildEmpty()
                    : Stack(
                        children: [
                          _buildList(),
                          if (variant == C5CartVariant.held)
                            Positioned(
                              left: 16.w,
                              right: 16.w,
                              bottom: 12.h,
                              child: const CashierToast(
                                message: MockCartScreen.heldToast,
                              ),
                            ),
                        ],
                      ),
              ),
              if (!_empty) _buildFooter(),
            ],
          ),
        ),
      ),
    );

    if (variant == C5CartVariant.clearConfirm) {
      return CashierSheetOverlay(background: page, sheet: _clearSheet());
    }
    return page;
  }

  Widget _buildTitleRow() {
    return Row(
      children: [
        const Expanded(child: CashierPageTitle(MockCartScreen.title)),
        if (!_empty) ...[
          SizedBox(
            width: 96.w,
            child: CashierSecondaryButton(
              label: 'Hold',
              icon: Icons.pause_circle_outline_rounded,
              height: 44,
              onPressed: onHoldPressed,
            ),
          ),
          SizedBox(width: 4.w),
          CashierTextLink(
            label: 'Clear',
            color: AppColors.danger,
            onTap: onClearPressed,
          ),
        ],
      ],
    );
  }

  Widget _buildList() {
    final lines = _custom
        ? MockCartScreen.linesWithCustom
        : MockCartScreen.lines;
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 80.h),
      children: [
        _noCustomer ? _buildAddCustomer() : _buildCustomer(),
        SizedBox(height: 16.h),
        CashierSectionTitle(
          'Items',
          trailing: Text(
            'Swipe left to remove',
            style: TextStyle(fontSize: 11.sp, color: AppColors.greyLight),
          ),
        ),
        SizedBox(height: 8.h),
        for (final line in lines) ...[
          _CartLineCard(
            line: line,
            onMinus: () => onQuantityMinus(line),
            onPlus: () => onQuantityPlus(line),
            onRemove: () => onRemoveLine(line),
          ),
          SizedBox(height: 10.h),
        ],
        SizedBox(height: 6.h),
        _buildDiscountNotes(),
        SizedBox(height: 12.h),
        _buildTotals(),
      ],
    );
  }

  Widget _buildCustomer() {
    const c = MockCartScreen.customer;
    return AppCard(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 6.w, 10.h),
      child: Row(
        children: [
          InitialsAvatar(initials: c.initials, size: 42),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.grey),
                ),
                SizedBox(height: 2.h),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6.w,
                  runSpacing: 4.h,
                  children: [
                    Text(
                      c.name,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    if (c.isVip) const VipChip(),
                  ],
                ),
              ],
            ),
          ),
          CashierTextLink(label: 'Change', onTap: onChangeCustomerPressed),
        ],
      ),
    );
  }

  Widget _buildAddCustomer() {
    return Semantics(
      button: true,
      label: 'Add customer',
      child: DashedBox(
        child: Material(
          color: AppColors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18.r),
          child: InkWell(
            onTap: onAddCustomerPressed,
            borderRadius: BorderRadius.circular(18.r),
            child: SizedBox(
              height: 60.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add_alt_1_outlined,
                    size: 20.sp,
                    color: AppColors.primaryBlue,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '+ Add customer',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscountNotes() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel(label: 'Order discount'),
          CashierField(
            prefixIcon: Icons.local_offer_outlined,
            hint: MockCartScreen.discountHint,
            initialValue: _needsApproval ? MockCartScreen.discountOver : null,
            suffixText: '%',
            keyboardType: TextInputType.number,
            onChanged: onOrderDiscountChanged,
            helperText: MockCartScreen.discountHelper,
            warningText: _needsApproval
                ? MockCartScreen.discountOverWarning
                : null,
          ),
          if (_needsApproval) ...[
            SizedBox(height: 10.h),
            const NeedsApprovalChip(label: MockCopy.needsApproval),
            SizedBox(height: 10.h),
            CashierSecondaryButton(
              label: MockCopy.requestApproval,
              icon: Icons.admin_panel_settings_outlined,
              height: 48,
              fg: AppColors.warning,
              onPressed: onRequestApprovalPressed,
            ),
          ],
          SizedBox(height: 14.h),
          const FieldLabel(label: 'Sale notes'),
          CashierField(
            prefixIcon: Icons.sticky_note_2_outlined,
            hint: MockCartScreen.notesHint,
            onChanged: onSaleNotesChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTotals() {
    final subtotal = _custom
        ? MockCartScreen.customSubtotal
        : MockCart.subtotal;
    final discount = _custom
        ? MockCartScreen.customDiscount
        : MockCart.discount;
    final gst = _custom ? MockCartScreen.customGst : MockCart.gst;
    final pst = _custom ? MockCartScreen.customPst : MockCart.pst;
    final total = _custom ? MockCartScreen.customTotal : MockCart.total;
    return AppCard(
      child: Column(
        children: [
          TotalsRow(label: 'Subtotal', value: subtotal),
          TotalsRow(label: 'Discount', value: discount),
          TotalsRow(label: MockCart.gstLabel, value: gst),
          TotalsRow(label: MockCart.pstLabel, value: pst),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(),
          ),
          TotalsRow(label: 'Total', value: total, emphasis: true),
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
      child: CashierPrimaryButton(
        label: _custom
            ? MockCartScreen.customCheckoutLabel
            : MockCartScreen.checkoutLabel,
        icon: Icons.lock_outline_rounded,
        onPressed: _needsApproval ? null : onCheckoutPressed,
      ),
    );
  }

  Widget _buildEmpty() {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 40.h, 16.w, 24.h),
      children: [
        Center(
          child: Container(
            width: 88.w,
            height: 88.w,
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              shape: BoxShape.circle,
              border: Border.all(color: AppColorsExtra.infoBorder),
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 38.sp,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          MockCartScreen.emptyMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.sp,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: AppColors.grey,
          ),
        ),
        SizedBox(height: 24.h),
        CashierPrimaryButton(
          label: 'Go to Sell',
          icon: Icons.point_of_sale_outlined,
          onPressed: onGoToSellPressed,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Private pieces
// ---------------------------------------------------------------------------

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({
    required this.line,
    required this.onMinus,
    required this.onPlus,
    required this.onRemove,
  });

  final MockCartLine line;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    final card = Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductThumb(category: line.category, size: 48),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.name,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: [
                        line.customSpec != null
                            ? const StatusChip(
                                label: 'Custom size',
                                fg: AppColors.deepBlue,
                                bg: AppColors.lightBlue,
                                icon: Icons.straighten_rounded,
                              )
                            : SizeTag(line.size),
                        if (line.discountTag != null)
                          StatusChip(
                            label: line.discountTag!,
                            fg: AppColors.success,
                            bg: const Color(0xFFE7F6EC),
                            icon: Icons.local_offer_outlined,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (line.customSpec != null) ...[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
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
                      line.customSpec!,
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
          ],
          SizedBox(height: 10.h),
          Row(
            children: [
              QtyStepper(
                value: line.quantity,
                onMinus: onMinus,
                onPlus: onPlus,
              ),
              const Spacer(),
              Text(
                line.price,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    // Swipe left reveals the red "Remove" action. The row never removes
    // itself: confirmDismiss hands the decision to the controller.
    return Dismissible(
      key: ValueKey(line.name),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onRemove();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 24.w),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: radius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_outline_rounded,
              size: 22.sp,
              color: AppColors.white,
            ),
            SizedBox(height: 2.h),
            Text(
              'Remove',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
      child: card,
    );
  }
}
