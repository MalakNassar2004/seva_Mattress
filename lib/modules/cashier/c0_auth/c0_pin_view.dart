import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the cashier PIN screen.
enum C0PinVariant {
  /// C0_Pin — default (2 of 4 digits entered).
  normal,

  /// C0_Pin_WrongPin — dots shake red + "Incorrect PIN. 2 attempts left".
  wrongPin,

  /// C0_Pin_Locked — keypad disabled + "Too many attempts. Ask a manager…".
  locked,
}

/// C0_Pin — Cashier PIN unlock.
/// Routes: /cashier/pin · /cashier/pin/wrong · /cashier/pin/locked
/// Pure UI. The controller decides which variant to show.
class C0PinView extends StatelessWidget {
  const C0PinView({super.key, this.variant = C0PinVariant.normal});

  final C0PinVariant variant;

  bool get _isWrong => variant == C0PinVariant.wrongPin;
  bool get _isLocked => variant == C0PinVariant.locked;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onDigitPressed(String digit) {
    // TODO(controller): append digit; when 4 digits are entered call
    // onPinCompleted().
  }

  void onBackspacePressed() {
    // TODO(controller): remove the last PIN digit.
  }

  void onPinCompleted() {
    // TODO(controller): verify the PIN; on failure show C0_Pin_WrongPin,
    // after the last attempt show C0_Pin_Locked; on success go to C1.
    Get.offAllNamed(CashierRoutes.home);
  }

  void onFaceIdPressed() {
    // TODO(controller): run Face ID; on success go to C1 Home.
    // Navigation kept so the UI flow can be clicked through:
    Get.offAllNamed(CashierRoutes.home);
  }

  void onChangeUserPressed() {
    // TODO(controller): clear the remembered cashier.
    Get.offAllNamed(AppRoutes.login);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        SizedBox(height: 20.h),
                        const BrandBadge(),
                        SizedBox(height: 36.h),
                        _buildUser(),
                        SizedBox(height: 28.h),
                        _buildPrompt(),
                        SizedBox(height: 20.h),
                        PinDots(
                          length: MockAuth.pinLength,
                          filled: _isLocked
                              ? 0
                              : _isWrong
                              ? MockAuth.pinFilledWrong
                              : MockAuth.pinFilledDefault,
                          error: _isWrong,
                          disabled: _isLocked,
                        ),
                        SizedBox(height: 16.h),
                        _buildMessage(),
                        const Spacer(),
                        SizedBox(height: 20.h),
                        CashierKeypad(
                          disabled: _isLocked,
                          onDigit: onDigitPressed,
                          onBackspace: onBackspacePressed,
                          bottomLeft: FaceIdKey(
                            disabled: _isLocked,
                            onTap: onFaceIdPressed,
                          ),
                        ),
                        _buildChangeUser(),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUser() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const InitialsAvatar(initials: MockCashier.initials, size: 68),
        ),
        SizedBox(height: 12.h),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: MockCashier.fullName),
              TextSpan(
                text: '  ·  ${MockCashier.role}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Terminal ID ${MockCashier.terminalId}',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.greyLight,
          ),
        ),
      ],
    );
  }

  Widget _buildPrompt() {
    return Text(
      MockAuth.pinPrompt,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: _isLocked ? AppColors.greyLight : AppColors.textDark,
      ),
    );
  }

  /// Fixed-height slot so the layout does not jump between variants.
  Widget _buildMessage() {
    Widget content;
    if (_isWrong) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 16.sp, color: AppColors.danger),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              MockAuth.pinWrongMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      );
    } else if (_isLocked) {
      content = Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColorsExtra.dangerSoft,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColorsExtra.dangerBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.lock_outline,
                size: 20.sp,
                color: AppColors.danger,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MockAuth.pinLockedTitle,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.danger,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    MockAuth.pinLockedMessage,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      content = const SizedBox.shrink();
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 24.h),
      child: Center(child: content),
    );
  }

  Widget _buildChangeUser() {
    return TextButton.icon(
      onPressed: onChangeUserPressed,
      style: TextButton.styleFrom(minimumSize: Size(120.w, 44.h)),
      icon: Icon(
        Icons.swap_horiz_rounded,
        size: 18.sp,
        color: AppColors.primaryBlue,
      ),
      label: Text(
        'Change user',
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }
}
