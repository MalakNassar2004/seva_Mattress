import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_bottom_nav.dart';
import '../widgets/cashier_widgets.dart';

enum C17MoreVariant {
  /// C17_More — profile card + settings rows.
  normal,

  /// C17_More_SignOutConfirm — static frame with the sign-out sheet open.
  signOutConfirm,
}

/// C17_More — cashier profile, terminal / printer status and session
/// actions. Route: /cashier/more
class C17MoreView extends StatelessWidget {
  const C17MoreView({super.key, this.variant = C17MoreVariant.normal});

  final C17MoreVariant variant;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onTerminalStatusPressed() {
    // TODO(controller): show card reader details / reconnect.
  }

  void onPrinterPressed() {
    // TODO(controller): show printer details / test print.
  }

  void onChangeUserPressed() {
    // TODO(controller): end this cashier's session, keep the terminal.
    Get.offAllNamed(AppRoutes.login);
  }

  void onLockScreenPressed() {
    // TODO(controller): lock the session (PIN required to continue).
    Get.offAllNamed(CashierRoutes.pin);
  }

  void onHelpPressed() {
    // TODO(controller): open help / support.
  }

  void onSignOutPressed() {
    // Destructive → confirm in a bottom sheet first.
    CashierConfirmSheet.open(_signOutSheet());
  }

  void onSignOutConfirmed() {
    // TODO(controller): sign out and clear the session.
    Get.offAllNamed(AppRoutes.login);
  }

  void onSignOutCancelled() {
    // Static frame: go back to the plain screen; live sheet: just close it.
    if (variant == C17MoreVariant.signOutConfirm) {
      Get.offAllNamed(CashierRoutes.more);
    } else {
      Get.back();
    }
  }

  CashierConfirmSheet _signOutSheet() => CashierConfirmSheet(
    icon: Icons.logout_rounded,
    title: MockMore.signOutTitle,
    message: MockMore.signOutMessage,
    confirmLabel: MockMore.signOutConfirm,
    onConfirm: onSignOutConfirmed,
    onCancel: onSignOutCancelled,
  );

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final screen = Scaffold(
      body: SoftBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    const CashierPageTitle(MockMore.title),
                    SizedBox(height: 14.h),
                    const _ProfileCard(),
                    SizedBox(height: 14.h),
                    _RowsCard(
                      rows: [
                        _MoreRow(
                          icon: Icons.point_of_sale_rounded,
                          title: MockMore.terminalStatus,
                          subtitle: MockMore.terminalStatusSub,
                          trailing: const _ConnectedChip(
                            MockMore.terminalChip,
                          ),
                          onTap: onTerminalStatusPressed,
                        ),
                        _MoreRow(
                          icon: Icons.print_outlined,
                          title: MockMore.printer,
                          subtitle: MockMore.printerSub,
                          trailing: const _ConnectedChip(MockMore.printerChip),
                          onTap: onPrinterPressed,
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    _RowsCard(
                      rows: [
                        _MoreRow(
                          icon: Icons.swap_horiz_rounded,
                          title: MockMore.changeUser,
                          subtitle: MockMore.changeUserSub,
                          onTap: onChangeUserPressed,
                        ),
                        _MoreRow(
                          icon: Icons.lock_outline_rounded,
                          title: MockMore.lockScreen,
                          subtitle: MockMore.lockScreenSub,
                          onTap: onLockScreenPressed,
                        ),
                        _MoreRow(
                          icon: Icons.help_outline_rounded,
                          title: MockMore.help,
                          subtitle: MockMore.helpSub,
                          onTap: onHelpPressed,
                        ),
                        _MoreRow(
                          icon: Icons.logout_rounded,
                          title: MockMore.signOut,
                          danger: true,
                          onTap: onSignOutPressed,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    const AuditNote(
                      MockMore.permissionsNote,
                      icon: Icons.admin_panel_settings_outlined,
                    ),
                    SizedBox(height: 8.h),
                    const AuditNote(MockCopy.auditFooter),
                  ],
                ),
              ),
            ),
            const CashierBottomNav(current: CashierTab.more),
          ],
        ),
      ),
    );

    if (variant == C17MoreVariant.signOutConfirm) {
      return CashierSheetOverlay(background: screen, sheet: _signOutSheet());
    }
    return screen;
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          const InitialsAvatar(initials: MockCashier.initials, size: 56),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MockCashier.fullName,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 6.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const StatusChip(
                      label: MockCashier.role,
                      fg: AppColors.deepBlue,
                      bg: AppColors.lightBlue,
                      icon: Icons.badge_outlined,
                    ),
                    Text(
                      MockCashier.store,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: '${MockMore.terminalIdLabel}  '),
                      TextSpan(
                        text: MockCashier.terminalId,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White card holding a group of rows separated by thin dividers.
class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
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
                  height: 1,
                  thickness: 1,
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

/// Settings row: icon box, title (+ subtitle), optional trailing, chevron.
class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = danger ? AppColors.danger : AppColors.deepBlue;
    final Color boxBg = danger ? const Color(0xFFFDECEC) : AppColors.lightBlue;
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
                  color: boxBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, size: 20.sp, color: fg),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: danger ? AppColors.danger : AppColors.textDark,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[SizedBox(width: 8.w), trailing!],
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

class _ConnectedChip extends StatelessWidget {
  const _ConnectedChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: label,
      fg: AppColors.success,
      bg: const Color(0xFFE7F6EC),
      icon: Icons.check_circle_outline_rounded,
    );
  }
}
