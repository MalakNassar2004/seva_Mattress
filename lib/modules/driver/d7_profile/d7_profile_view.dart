import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_bottom_nav.dart';
import '../widgets/driver_widgets.dart';

/// D7_Profile — driver card and session actions.
/// Routes: /driver/profile (+ /loading, /offline, /error,
/// /sign-out-confirm).
class D7ProfileView extends StatelessWidget {
  const D7ProfileView({
    super.key,
    this.state = DriverViewState.normal,
    this.signOutOpen = false,
  });

  final DriverViewState state;

  /// Static frame with the sign-out sheet open.
  final bool signOutOpen;

  // ------------------------------------------------------------------
  // Actions (navigation only — for the controller)
  // ------------------------------------------------------------------
  void onCallDispatchPressed() {
    // TODO(controller): open the phone app with the dispatch number.
    showDriverToast('Calling dispatch…', success: false);
  }

  void onChangeUserPressed() {
    // TODO(controller): end this driver's session.
    Get.offAllNamed(AppRoutes.login);
  }

  void onLockScreenPressed() {
    // TODO(controller): lock the session and open the driver's PIN screen
    // (no driver PIN route exists yet).
    showDriverToast('Screen lock is not available yet', success: false);
  }

  void onHelpPressed() {
    // TODO(controller): open help / support.
    showDriverToast('Need help? Call dispatch', success: false);
  }

  void onSignOutPressed() {
    CashierConfirmSheet.open(_signOutSheet(onCancel: driverBack));
  }

  void onSignOutConfirmed() {
    // TODO(controller): sign out and clear the session.
    Get.offAllNamed(AppRoutes.login);
  }

  void onRetryPressed() => DriverBottomNav.goToTab(DriverTab.profile);

  CashierConfirmSheet _signOutSheet({required VoidCallback onCancel}) =>
      CashierConfirmSheet(
        icon: Icons.logout_rounded,
        title: 'Sign out?',
        message:
            'You still have open deliveries today. You will need your email '
            'and password to sign in again.',
        confirmLabel: 'Sign out',
        onConfirm: onSignOutConfirmed,
        onCancel: onCancel,
      );

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final screen = DriverScreen(
      bottom: const DriverBottomNav(current: DriverTab.profile),
      children: [
        if (state == DriverViewState.offline) const DriverOfflineBanner(),
        const CashierPageTitle('Profile'),
        SizedBox(height: 14.h),
        // The rows below (dispatch, sign out) stay usable in every state.
        ...switch (state) {
          DriverViewState.loading => driverSkeleton(cards: 0),
          DriverViewState.error => [
            DriverMessageCard.error(
              title: 'Could not load your profile',
              onAction: onRetryPressed,
            ),
          ],
          _ => [const _ProfileCard()],
        },
        SizedBox(height: 14.h),
        _buildRows(),
        SizedBox(height: 16.h),
        const AuditNote(
          MockDriverCopy.permissions,
          icon: Icons.admin_panel_settings_outlined,
        ),
      ],
    );

    if (signOutOpen) {
      return CashierSheetOverlay(
        background: screen,
        sheet: _signOutSheet(onCancel: onRetryPressed),
      );
    }
    return screen;
  }

  Widget _buildRows() {
    final radius = BorderRadius.circular(22.r);
    final rows = [
      _ProfileRow(
        icon: Icons.headset_mic_outlined,
        title: 'Call dispatch',
        subtitle: MockDriver.dispatch,
        onTap: onCallDispatchPressed,
      ),
      _ProfileRow(
        icon: Icons.swap_horiz_rounded,
        title: 'Change user',
        subtitle: 'Hand this phone to another driver',
        onTap: onChangeUserPressed,
      ),
      _ProfileRow(
        icon: Icons.lock_outline_rounded,
        title: 'Lock screen',
        subtitle: 'Ask for your PIN to continue',
        onTap: onLockScreenPressed,
      ),
      _ProfileRow(
        icon: Icons.help_outline_rounded,
        title: 'Help',
        subtitle: 'Guides and support',
        onTap: onHelpPressed,
      ),
      _ProfileRow(
        icon: Icons.logout_rounded,
        title: 'Sign out',
        danger: true,
        onTap: onSignOutPressed,
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Divider(
                  indent: 66.w,
                  color: AppColors.border.withValues(alpha: 0.7),
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              const InitialsAvatar(initials: MockDriver.initials, size: 60),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MockDriver.fullName,
                      style: dText(18, weight: FontWeight.w800),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      MockDriver.email,
                      style: dText(12.5, color: AppColors.grey),
                    ),
                    SizedBox(height: 8.h),
                    const StatusChip(
                      label: MockDriver.role,
                      fg: AppColors.deepBlue,
                      bg: AppColors.lightBlue,
                      icon: Icons.badge_outlined,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(),
          Row(
            children: [
              const Expanded(
                child: DriverInfoRow(
                  icon: Icons.local_shipping_outlined,
                  label: 'Vehicle',
                  value: MockDriver.truck,
                ),
              ),
              SizedBox(width: 12.w),
              const Expanded(
                child: DriverInfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Shift hours',
                  value: MockDriver.shift,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Settings row: icon box, title (+ subtitle), chevron.
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 60.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 10.h, 8.w, 10.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: danger ? kDangerBg : AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  icon,
                  size: 20.sp,
                  color: danger ? AppColors.danger : AppColors.deepBlue,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: dText(
                        14,
                        weight: FontWeight.w700,
                        color: danger ? AppColors.danger : AppColors.textDark,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(subtitle!, style: dText(12, color: AppColors.grey)),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.sp,
                color: danger
                    ? AppColors.danger.withValues(alpha: 0.6)
                    : AppColors.greyLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
