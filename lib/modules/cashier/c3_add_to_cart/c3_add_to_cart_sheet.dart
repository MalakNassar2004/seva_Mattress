import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../c2_sell/c2_sell_view.dart';
import '../c16_manager_approval/c16_manager_approval_sheet.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the Add-to-cart sheet.
enum C3AddToCartVariant {
  /// C3_AddToCart — Queen selected, qty 1, no discount.
  normal,

  /// C3_AddToCart_DiscountApproval — 15% entered: warning field,
  /// NEEDS APPROVAL chip, primary becomes "Request approval".
  discountApproval,

  /// C3_AddToCart_SizeUnavailable — King picked but out of stock:
  /// chip disabled + "Not available in this size", primary disabled.
  sizeUnavailable,
}

/// C3_AddToCart — bottom sheet over C2 Sell.
/// Open from code with [C3AddToCartSheet.open]; static preview frames
/// (C2 dimmed + sheet) live at /cashier/sell/add-to-cart[/…].
class C3AddToCartSheet extends StatelessWidget {
  const C3AddToCartSheet({
    super.key,
    this.variant = C3AddToCartVariant.normal,
  });

  final C3AddToCartVariant variant;

  /// Opens the sheet over the current screen (navigation only).
  static Future<void> open({
    C3AddToCartVariant variant = C3AddToCartVariant.normal,
  }) {
    return Get.bottomSheet<void>(
      C3AddToCartSheet(variant: variant),
      isScrollControlled: true,
      barrierColor: Colors.black45,
      backgroundColor: Colors.transparent,
    );
  }

  bool get _needsApproval => variant == C3AddToCartVariant.discountApproval;
  bool get _sizeOut => variant == C3AddToCartVariant.sizeUnavailable;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onClosePressed() {
    // TODO(controller): discard unsaved sheet values.
    Get.back();
  }

  void onSizeSelected(String size) {
    // TODO(controller): select size; check availability for this size.
  }

  void onQuantityMinus() {
    // TODO(controller): decrease quantity (min 1).
  }

  void onQuantityPlus() {
    // TODO(controller): increase quantity (max available).
  }

  void onDiscountChanged(String value) {
    // TODO(controller): check role limit (10%); above it show the
    // NEEDS APPROVAL frame (C3_AddToCart_DiscountApproval).
  }

  void onNoteChanged(String value) {
    // TODO(controller): store the line note.
  }

  void onAddToCartPressed() {
    // TODO(controller): add the line to the cart, then close the sheet.
    Get.back();
  }

  void onRequestApprovalPressed() {
    // TODO(controller): build the approval request (line discount 15%).
    Get.back();
    C16ManagerApprovalSheet.open();
  }

  void onCustomSizePressed() {
    // TODO(controller): pass the base product to the custom-size form.
    Get.back();
    Get.toNamed(CashierRoutes.customSize);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return CashierSheet(
      footer: _buildFooter(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProductHeader(),
          SizedBox(height: 18.h),
          const FieldLabel(label: 'Size'),
          _buildSizes(),
          if (_sizeOut) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 14.sp,
                  color: AppColors.danger,
                ),
                SizedBox(width: 4.w),
                Text(
                  MockAddToCart.unavailableHint,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 18.h),
          _buildQtyPrice(),
          SizedBox(height: 16.h),
          _buildAvailability(),
          SizedBox(height: 18.h),
          const FieldLabel(label: 'Line discount'),
          CashierField(
            prefixIcon: Icons.local_offer_outlined,
            hint: MockAddToCart.discountHint,
            initialValue: _needsApproval ? MockAddToCart.discountOver : null,
            suffixText: '%',
            keyboardType: TextInputType.number,
            onChanged: onDiscountChanged,
            helperText: MockAddToCart.discountHelper,
            warningText:
                _needsApproval ? MockAddToCart.discountOverWarning : null,
          ),
          if (_needsApproval) ...[
            SizedBox(height: 10.h),
            const NeedsApprovalChip(label: MockCopy.needsApproval),
          ],
          SizedBox(height: 16.h),
          const FieldLabel(label: 'Line note'),
          CashierField(
            prefixIcon: Icons.sticky_note_2_outlined,
            hint: MockAddToCart.noteHint,
            onChanged: onNoteChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildProductHeader() {
    const item = MockAddToCart.item;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductThumb(category: item.category, size: 56),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.product.name,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'SKU ${item.product.sku}',
                style: TextStyle(fontSize: 11.5.sp, color: AppColors.grey),
              ),
              SizedBox(height: 4.h),
              Text(
                item.product.price,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepBlue,
                ),
              ),
            ],
          ),
        ),
        CashierCloseButton(onTap: onClosePressed),
      ],
    );
  }

  Widget _buildSizes() {
    final selected = _sizeOut
        ? MockAddToCart.unavailableSize
        : MockAddToCart.selectedSize;
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final s in MockAddToCart.item.sizes)
          OptionChip(
            label: s,
            selected: s == selected,
            disabled: _sizeOut && s == MockAddToCart.unavailableSize,
            onTap: () => onSizeSelected(s),
          ),
      ],
    );
  }

  Widget _buildQtyPrice() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel(label: 'Quantity'),
            QtyStepper(
              value: MockAddToCart.quantity,
              onMinus: onQuantityMinus,
              onPlus: onQuantityPlus,
            ),
          ],
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Unit price',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.grey,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              MockAddToCart.unitPrice,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvailability() {
    Widget tile(IconData icon, String label, String qty) {
      final empty = _sizeOut;
      return Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: AppColorsExtra.panelGrey,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColorsExtra.panelBorder),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18.sp, color: AppColors.grey),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12.5.sp, color: AppColors.grey),
                ),
              ),
              Text(
                empty ? MockAddToCart.outQty : qty,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: empty ? AppColors.danger : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(label: 'Availability by location'),
        Row(
          children: [
            tile(
              Icons.warehouse_outlined,
              MockAddToCart.warehouseLabel,
              MockAddToCart.warehouseQty,
            ),
            SizedBox(width: 10.w),
            tile(
              Icons.storefront_outlined,
              MockAddToCart.showroomLabel,
              MockAddToCart.showroomQty,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_needsApproval)
          CashierPrimaryButton(
            label: MockCopy.requestApproval,
            icon: Icons.admin_panel_settings_outlined,
            onPressed: onRequestApprovalPressed,
          )
        else
          CashierPrimaryButton(
            label: 'Add to cart',
            icon: Icons.add_shopping_cart_rounded,
            onPressed: _sizeOut ? null : onAddToCartPressed,
          ),
        if (MockAddToCart.item.allowsCustomSize) ...[
          SizedBox(height: 4.h),
          CashierTextLink(
            label: 'Custom size instead',
            onTap: onCustomSizePressed,
          ),
        ],
      ],
    );
  }
}

/// Static preview frame: C2 Sell dimmed with the C3 sheet docked on top.
class C3AddToCartFrame extends StatelessWidget {
  const C3AddToCartFrame({super.key, required this.variant});

  final C3AddToCartVariant variant;

  @override
  Widget build(BuildContext context) {
    return CashierSheetOverlay(
      background: const C2SellView(),
      sheet: C3AddToCartSheet(variant: variant),
    );
  }
}
