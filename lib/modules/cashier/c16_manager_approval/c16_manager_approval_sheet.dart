import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../c5_cart/c5_cart_view.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the manager approval sheet.
enum C16ApprovalVariant {
  /// C16_Approval_Choice — "Send request" or "Manager PIN".
  choice,

  /// C16_Approval_Waiting — spinner + "Waiting for James Carter…".
  waiting,

  /// C16_Approval_ManagerPin — 4 dots + keypad.
  managerPin,

  /// C16_Approval_Approved — success check.
  approved,

  /// C16_Approval_Rejected — danger chip + reason.
  rejected,
}

/// C16_ManagerApproval — bottom sheet used by every NEEDS APPROVAL action
/// (line / order discount above the role limit, etc.).
/// Open from code with [C16ManagerApprovalSheet.open]; static preview frames
/// (C5 dimmed + sheet) live at /cashier/manager-approval[/…].
class C16ManagerApprovalSheet extends StatelessWidget {
  const C16ManagerApprovalSheet({
    super.key,
    this.variant = C16ApprovalVariant.choice,
  });

  final C16ApprovalVariant variant;

  static Future<void> open({
    C16ApprovalVariant variant = C16ApprovalVariant.choice,
  }) {
    return Get.bottomSheet<void>(
      C16ManagerApprovalSheet(variant: variant),
      isScrollControlled: true,
      isDismissible: variant != C16ApprovalVariant.waiting,
      barrierColor: Colors.black45,
      backgroundColor: Colors.transparent,
    );
  }

  /// Swap the open sheet for another frame (navigation only).
  static void _switchTo(C16ApprovalVariant v) {
    Get.back();
    open(variant: v);
  }

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onClosePressed() {
    // TODO(controller): keep the request unapproved.
    Get.back();
  }

  void onSendRequestPressed() {
    // TODO(controller): send the approval request to the manager.
    _switchTo(C16ApprovalVariant.waiting);
  }

  void onManagerPinPressed() {
    // TODO(controller): nothing to load — manager types the PIN here.
    _switchTo(C16ApprovalVariant.managerPin);
  }

  void onCancelRequestPressed() {
    // TODO(controller): cancel the pending approval request.
    Get.back();
  }

  void onPinDigit(String digit) {
    // TODO(controller): append digit; on 4 digits verify the manager PIN
    // and show Approved or Rejected.
  }

  void onPinBackspace() {
    // TODO(controller): remove the last digit.
  }

  void onContinuePressed() {
    // TODO(controller): apply the approved discount, then close.
    Get.back();
  }

  void onBackToCartPressed() {
    // TODO(controller): reset the discount to the role limit (10%).
    Get.back();
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return CashierSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: 18.h),
          ...switch (variant) {
            C16ApprovalVariant.choice => _buildChoice(),
            C16ApprovalVariant.waiting => _buildWaiting(),
            C16ApprovalVariant.managerPin => _buildPin(),
            C16ApprovalVariant.approved => _buildApproved(),
            C16ApprovalVariant.rejected => _buildRejected(),
          },
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3E2),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            Icons.admin_panel_settings_outlined,
            size: 21.sp,
            color: AppColors.warning,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                MockApproval.title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                MockApproval.context,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ),
        if (variant != C16ApprovalVariant.waiting)
          CashierCloseButton(onTap: onClosePressed),
      ],
    );
  }

  // ---------------- 1. Choice ----------------
  List<Widget> _buildChoice() => [
    _OptionTile(
      icon: Icons.send_outlined,
      title: MockApproval.sendTitle,
      subtitle: MockApproval.sendSub,
      onTap: onSendRequestPressed,
    ),
    SizedBox(height: 10.h),
    _OptionTile(
      icon: Icons.pin_outlined,
      title: MockApproval.pinTitle,
      subtitle: MockApproval.pinSub,
      onTap: onManagerPinPressed,
    ),
    SizedBox(height: 8.h),
  ];

  // ---------------- 2. Waiting ----------------
  List<Widget> _buildWaiting() => [
    SizedBox(height: 8.h),
    Center(
      child: SizedBox(
        width: 48.w,
        height: 48.w,
        child: const CircularProgressIndicator(
          strokeWidth: 3.5,
          color: AppColors.primaryBlue,
          backgroundColor: AppColors.lightBlue,
        ),
      ),
    ),
    SizedBox(height: 18.h),
    Text(
      MockApproval.waiting,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    ),
    SizedBox(height: 4.h),
    Text(
      MockApproval.waitingSub,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12.5.sp, color: AppColors.grey),
    ),
    SizedBox(height: 18.h),
    CashierSecondaryButton(
      label: 'Cancel',
      fg: AppColors.danger,
      height: 52,
      onPressed: onCancelRequestPressed,
    ),
  ];

  // ---------------- 3. Manager PIN ----------------
  List<Widget> _buildPin() => [
    Text(
      MockApproval.pinPrompt,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    ),
    SizedBox(height: 16.h),
    const Center(child: PinDots(length: 4, filled: MockApproval.pinFilled)),
    SizedBox(height: 22.h),
    CashierKeypad(onDigit: onPinDigit, onBackspace: onPinBackspace),
  ];

  // ---------------- 4. Approved ----------------
  List<Widget> _buildApproved() => [
    Center(
      child: Container(
        width: 72.w,
        height: 72.w,
        decoration: BoxDecoration(
          color: const Color(0xFFE7F6EC),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.25),
            width: 6,
          ),
        ),
        child: Icon(Icons.check_rounded, size: 38.sp, color: AppColors.success),
      ),
    ),
    SizedBox(height: 14.h),
    Text(
      MockApproval.approved,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.success,
      ),
    ),
    SizedBox(height: 4.h),
    Text(
      MockApproval.approvedSub,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
    ),
    SizedBox(height: 18.h),
    CashierPrimaryButton(
      label: 'Continue',
      icon: Icons.check_circle_outline_rounded,
      onPressed: onContinuePressed,
    ),
  ];

  // ---------------- 5. Rejected ----------------
  List<Widget> _buildRejected() => [
    const Center(
      child: StatusChip(
        label: MockApproval.rejectedChip,
        fg: AppColors.danger,
        bg: Color(0xFFFDECEC),
        border: AppColorsExtra.dangerBorder,
        icon: Icons.block_rounded,
      ),
    ),
    SizedBox(height: 14.h),
    Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(14.r),
        border: Border(
          left: BorderSide(color: AppColors.danger, width: 3.w),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reason',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.danger,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            MockApproval.rejectedReason,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    ),
    SizedBox(height: 18.h),
    CashierPrimaryButton(
      label: 'Back to cart',
      icon: Icons.shopping_cart_outlined,
      showArrow: false,
      onPressed: onBackToCartPressed,
    ),
  ];
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return Semantics(
      button: true,
      label: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.small,
        ),
        child: Material(
          color: AppColors.white,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                    child: Icon(icon, size: 22.sp, color: AppColors.deepBlue),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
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
      ),
    );
  }
}

/// Static preview frame: C5 Cart (discount over limit) dimmed + C16 sheet.
class C16ManagerApprovalFrame extends StatelessWidget {
  const C16ManagerApprovalFrame({super.key, required this.variant});

  final C16ApprovalVariant variant;

  @override
  Widget build(BuildContext context) {
    return CashierSheetOverlay(
      background: const C5CartView(variant: C5CartVariant.discountApproval),
      sheet: C16ManagerApprovalSheet(variant: variant),
    );
  }
}
