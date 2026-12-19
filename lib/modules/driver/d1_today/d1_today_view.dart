import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_bottom_nav.dart';
import '../widgets/driver_widgets.dart';

/// D1_Today — driver home. The driver app opens here.
/// Routes: /driver/today (+ /loading, /empty, /offline, /error).
class D1TodayView extends StatelessWidget {
  const D1TodayView({super.key, this.state = DriverViewState.normal});

  final DriverViewState state;

  // ------------------------------------------------------------------
  // Actions (navigation only — for the controller)
  // ------------------------------------------------------------------
  void onNotificationsPressed() {
    // TODO(controller): open driver notifications.
    showDriverToast('No new notifications', success: false);
  }

  void onProfilePressed() => DriverBottomNav.goToTab(DriverTab.profile);

  void onStartRoutePressed() {
    // TODO(controller): mark the route as started.
    DriverBottomNav.goToTab(DriverTab.route);
  }

  void onRetryPressed() => DriverBottomNav.goToTab(DriverTab.today);

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return DriverScreen(
      bottom: const DriverBottomNav(current: DriverTab.today),
      children: [
        if (state == DriverViewState.offline) const DriverOfflineBanner(),
        _buildBrandRow(),
        SizedBox(height: 16.h),
        _buildGreeting(),
        SizedBox(height: 16.h),
        ...switch (state) {
          DriverViewState.loading => driverSkeleton(),
          DriverViewState.empty => [
            DriverMessageCard(
              icon: Icons.local_shipping_outlined,
              title: 'No deliveries assigned today',
              message:
                  'New deliveries show up here as soon as dispatch assigns '
                  'them to you.',
              actionLabel: 'Refresh',
              onAction: onRetryPressed,
            ),
          ],
          DriverViewState.error => [
            DriverMessageCard.error(
              title: 'Could not load your deliveries',
              onAction: onRetryPressed,
            ),
          ],
          _ => _buildContent(),
        },
      ],
    );
  }

  List<Widget> _buildContent() => [
    _buildProgress(),
    SizedBox(height: 22.h),
    const CashierSectionTitle('Next stop'),
    SizedBox(height: 10.h),
    _buildNextStop(MockStops.next),
    SizedBox(height: 22.h),
    const CashierSectionTitle("Today's deliveries"),
    SizedBox(height: 10.h),
    for (final stop in MockStops.today) ...[
      DeliveryListCard(
        stop: stop,
        time: stop.window,
        onTap: () => openDriverDelivery(stop),
      ),
      SizedBox(height: 10.h),
    ],
    SizedBox(height: 6.h),
    const AuditNote(MockDriverCopy.audit),
  ];

  Widget _buildBrandRow() {
    return Row(
      children: [
        const BrandBadge(),
        const Spacer(),
        Semantics(
          button: true,
          label: 'Notifications',
          child: GestureDetector(
            onTap: onNotificationsPressed,
            child: Container(
              width: 48.w,
              height: 48.w,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: AppShadows.small,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 22.sp,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Semantics(
          button: true,
          label: 'Profile',
          child: GestureDetector(
            onTap: onProfilePressed,
            child: const InitialsAvatar(
              initials: MockDriver.initials,
              size: 48,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          MockDriver.today,
          style: dText(13, weight: FontWeight.w600, color: AppColors.grey),
        ),
        SizedBox(height: 2.h),
        const CashierPageTitle(MockDriver.greeting),
        SizedBox(height: 8.h),
        const StatusChip(
          label: MockDriver.truckChip,
          fg: AppColors.deepBlue,
          bg: AppColors.lightBlue,
          icon: Icons.local_shipping_outlined,
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 88.w,
                height: 88.w,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: MockStops.completed / MockStops.today.length,
                      strokeWidth: 9.w,
                      strokeAlign: BorderSide.strokeAlignInside,
                      strokeCap: StrokeCap.round,
                      color: AppColors.primaryBlue,
                      backgroundColor: AppColors.lightBlue,
                    ),
                    Center(
                      child: Text(
                        '${MockStops.completed}',
                        style: dText(30, weight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 18.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusChip(
                      label: 'On duty',
                      fg: AppColors.success,
                      bg: kSuccessBg,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '${MockStops.completed} of ${MockStops.today.length} '
                      'completed',
                      style: dText(16, weight: FontWeight.w700),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Next window ${MockStops.next.window}',
                      style: dText(13, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          CashierPrimaryButton(
            label: 'Start route',
            icon: Icons.route_outlined,
            onPressed: onStartRoutePressed,
          ),
        ],
      ),
    );
  }

  Widget _buildNextStop(MockStop stop) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              WindowChip(stop.window),
              if (stop.twoPersonLift) const LiftChip(),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            stop.customer,
            style: dText(14, weight: FontWeight.w600, color: AppColors.grey),
          ),
          SizedBox(height: 2.h),
          Text(
            stop.street,
            style: dText(20, weight: FontWeight.w800, height: 1.25),
          ),
          Text(stop.city, style: dText(14, color: AppColors.grey)),
          SizedBox(height: 10.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 17.sp,
                color: AppColors.grey,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(stop.itemsSummary, style: dText(13, height: 1.4)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          CashierSecondaryButton(
            label: 'View details',
            height: 52,
            fg: AppColors.deepBlue,
            onPressed: () => openDriverDelivery(stop),
          ),
        ],
      ),
    );
  }
}
