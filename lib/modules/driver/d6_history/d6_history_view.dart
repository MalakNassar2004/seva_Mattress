import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_bottom_nav.dart';
import '../widgets/driver_widgets.dart';

/// D6_History — finished deliveries grouped by day. A tap opens the
/// read-only delivery detail.
/// Routes: /driver/history (+ /loading, /empty, /offline, /error).
class D6HistoryView extends StatefulWidget {
  const D6HistoryView({super.key, this.state = DriverViewState.normal});

  final DriverViewState state;

  @override
  State<D6HistoryView> createState() => _D6HistoryViewState();
}

class _D6HistoryViewState extends State<D6HistoryView> {
  static const List<(String, DriverStatus?)> _filters = [
    ('All', null),
    ('Delivered', DriverStatus.delivered),
    ('Failed', DriverStatus.failed),
    ('Rescheduled', DriverStatus.rescheduled),
  ];

  DriverStatus? _filter;

  void onRetryPressed() => DriverBottomNav.goToTab(DriverTab.history);

  @override
  Widget build(BuildContext context) {
    return DriverScreen(
      bottom: const DriverBottomNav(current: DriverTab.history),
      children: [
        if (widget.state == DriverViewState.offline)
          const DriverOfflineBanner(),
        const CashierPageTitle('History'),
        SizedBox(height: 14.h),
        ...switch (widget.state) {
          DriverViewState.loading => driverSkeleton(),
          DriverViewState.empty => [
            const DriverMessageCard(
              icon: Icons.history_rounded,
              title: 'No deliveries yet',
              message: 'Deliveries you finish show up here with their proof.',
            ),
          ],
          DriverViewState.error => [
            DriverMessageCard.error(
              title: 'Could not load your history',
              onAction: onRetryPressed,
            ),
          ],
          _ => _buildContent(),
        },
      ],
    );
  }

  List<Widget> _buildContent() => [
    SizedBox(
      height: 48.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, i) => DriverSelectChip(
          label: _filters[i].$1,
          selected: _filter == _filters[i].$2,
          onTap: () => setState(() => _filter = _filters[i].$2),
        ),
      ),
    ),
    for (final (day, all) in MockStops.history) ..._buildDay(day, all),
  ];

  List<Widget> _buildDay(String day, List<MockStop> all) {
    final stops = all.where((s) => _filter == null || s.status == _filter);
    if (stops.isEmpty) return const [];
    return [
      SizedBox(height: 18.h),
      Text(
        day,
        style: dText(13, weight: FontWeight.w700, color: AppColors.grey),
      ),
      SizedBox(height: 8.h),
      for (final stop in stops) ...[
        DeliveryListCard(
          stop: stop,
          time: stop.finishedAt,
          onTap: () => openDriverDelivery(stop),
        ),
        SizedBox(height: 10.h),
      ],
    ];
  }
}
