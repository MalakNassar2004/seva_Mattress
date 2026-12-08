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

/// Static frames of the Held carts screen.
enum C10HeldCartsVariant {
  /// C10_HeldCarts — two held carts.
  list,

  /// C10_HeldCarts_DeleteConfirm — "Delete held cart?" sheet.
  deleteConfirm,

  /// C10_HeldCarts_Empty — "No held carts".
  empty,
}

/// C10_HeldCarts — carts parked on this terminal.
/// Routes: /cashier/held-carts (+ /delete-confirm, /empty).
class C10HeldCartsView extends StatelessWidget {
  const C10HeldCartsView({super.key, this.variant = C10HeldCartsVariant.list});

  final C10HeldCartsVariant variant;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): nothing to save.
    Get.back();
  }

  void onResumePressed(MockHeldCart cart) {
    // TODO(controller): load this held cart into the active cart (warn
    // first if the active cart is not empty), then open it.
    Get.toNamed(CashierRoutes.cart);
  }

  void onDeletePressed(MockHeldCart cart) {
    // TODO(controller): remember which cart to delete; asks first.
    CashierConfirmSheet.open(_deleteSheet());
  }

  void onDeleteConfirmed() {
    // TODO(controller): delete the held cart.
    Get.back();
  }

  void onStartSalePressed() {
    // TODO(controller): nothing to load — opens Sell (C2).
    CashierBottomNav.goToTab(CashierTab.sell);
  }

  CashierConfirmSheet _deleteSheet() => CashierConfirmSheet(
    icon: Icons.delete_outline_rounded,
    title: MockHeldCarts.deleteTitle,
    message: MockHeldCarts.deleteMessage,
    confirmLabel: 'Delete cart',
    cancelLabel: 'Keep cart',
    onConfirm: onDeleteConfirmed,
  );

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final empty = variant == C10HeldCartsVariant.empty;
    final page = Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              CashierTopBar(onBack: onBackPressed),
              SizedBox(height: 14.h),
              const CashierPageTitle(MockHeldCarts.title),
              SizedBox(height: 4.h),
              Text(
                MockHeldCarts.subtitle,
                style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
              ),
              SizedBox(height: 16.h),
              if (empty)
                _buildEmpty()
              else
                for (final c in MockHeldCarts.carts) ...[
                  _HeldCartCard(
                    cart: c,
                    onResume: () => onResumePressed(c),
                    onDelete: () => onDeletePressed(c),
                  ),
                  SizedBox(height: 12.h),
                ],
            ],
          ),
        ),
      ),
    );

    if (variant == C10HeldCartsVariant.deleteConfirm) {
      return CashierSheetOverlay(background: page, sheet: _deleteSheet());
    }
    return page;
  }

  Widget _buildEmpty() {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
                border: Border.all(color: AppColorsExtra.infoBorder),
              ),
              child: Icon(
                Icons.pause_circle_outline_rounded,
                size: 32.sp,
                color: AppColors.primaryBlue,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              MockHeldCarts.emptyMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: AppColors.grey,
              ),
            ),
            SizedBox(height: 16.h),
            CashierSecondaryButton(
              label: 'Start a new sale',
              icon: Icons.point_of_sale_outlined,
              fg: AppColors.primaryBlue,
              onPressed: onStartSalePressed,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeldCartCard extends StatelessWidget {
  const _HeldCartCard({
    required this.cart,
    required this.onResume,
    required this.onDelete,
  });

  final MockHeldCart cart;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hasCustomer = cart.initials != null;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              hasCustomer
                  ? InitialsAvatar(initials: cart.initials!, size: 42)
                  : Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: const BoxDecoration(
                        color: AppColorsExtra.panelGrey,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_off_outlined,
                        size: 20.sp,
                        color: AppColors.greyLight,
                      ),
                    ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          cart.customer ?? MockHeldCarts.noCustomer,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: hasCustomer
                                ? AppColors.textDark
                                : AppColors.grey,
                          ),
                        ),
                        if (cart.isVip) const VipChip(),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.sp,
                          color: AppColors.greyLight,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          cart.heldAgo,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColorsExtra.panelGrey,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColorsExtra.panelBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cart.itemsLabel,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        cart.itemsPreview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  cart.total,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepBlue,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              CashierTextLink(
                label: 'Delete',
                color: AppColors.danger,
                onTap: onDelete,
              ),
              const Spacer(),
              SoftButton(
                label: 'Resume',
                icon: Icons.play_arrow_rounded,
                filled: true,
                height: 44,
                radius: 14,
                fontSize: 14,
                onTap: onResume,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
