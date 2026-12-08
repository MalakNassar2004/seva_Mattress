import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// C0_Login — Cashier sign in.
/// Route: /cashier/login
/// Pure UI. All values come from cashier_mock.dart; every action is an empty
/// hook for the controller (navigation only where the route map says so).
class C0LoginView extends StatelessWidget {
  const C0LoginView({super.key});

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onEmailChanged(String value) {
    // TODO(controller): store the email value.
  }

  void onPasswordChanged(String value) {
    // TODO(controller): store the password value.
  }

  void onTogglePasswordVisibility() {
    // TODO(controller): toggle show / hide password (static: hidden).
  }

  void onSignInPressed() {
    // TODO(controller): validate fields + authenticate the cashier,
    // then navigate only on success. Navigation kept for the UI flow:
    Get.toNamed(CashierRoutes.pin);
  }

  void onForgotPasswordPressed() {
    // TODO(controller): any pre-fill before opening the reset flow.
    Get.toNamed(AppRoutes.forgotPassword);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SoftBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(height: 40.h),
                      const BrandBadge(),
                      SizedBox(height: 36.h),
                      Text(
                        MockAuth.loginTitle,
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        MockAuth.loginSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey,
                        ),
                      ),
                      SizedBox(height: 32.h),
                      _buildFormCard(),
                      const Spacer(),
                      SizedBox(height: 24.h),
                      _buildSecureNote(),
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel(label: 'Email'),
          CashierField(
            prefixIcon: Icons.mail_outline,
            hint: MockAuth.emailHint,
            keyboardType: TextInputType.emailAddress,
            onChanged: onEmailChanged,
          ),
          SizedBox(height: 16.h),
          const FieldLabel(label: 'Password'),
          CashierField(
            prefixIcon: Icons.lock_outline,
            hint: MockAuth.passwordHint,
            obscureText: true,
            onChanged: onPasswordChanged,
            suffix: Semantics(
              button: true,
              label: 'Show password',
              child: InkResponse(
                onTap: onTogglePasswordVisibility,
                radius: 22.r,
                child: Padding(
                  padding: EdgeInsets.all(6.w),
                  child: Icon(
                    Icons.visibility_outlined,
                    size: 20.sp,
                    color: AppColors.grey,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onForgotPasswordPressed,
              style: TextButton.styleFrom(
                minimumSize: Size(44.w, 44.h),
                padding: EdgeInsets.symmetric(horizontal: 4.w),
              ),
              child: Text(
                'Forgot password?',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          PrimaryArrowButton(
            label: 'Sign in',
            leadingIcon: Icons.login_rounded,
            onPressed: onSignInPressed,
          ),
        ],
      ),
    );
  }

  Widget _buildSecureNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.storefront_outlined, size: 14.sp, color: AppColors.grey),
        SizedBox(width: 6.w),
        Text(
          '${MockCashier.store} · ${MockCashier.terminalName}',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }
}
