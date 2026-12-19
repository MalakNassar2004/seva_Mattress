import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_bottom_nav.dart';
import '../widgets/driver_widgets.dart';

/// D2_Route — stylized route (no map tiles) + ordered stop list.
/// Routes: /driver/route (+ /loading, /empty, /offline, /error, /navigate).
class D2RouteView extends StatelessWidget {
  const D2RouteView({
    super.key,
    this.state = DriverViewState.normal,
    this.navigateOpen = false,
  });

  final DriverViewState state;

  /// Static frame with the Navigate sheet open.
  final bool navigateOpen;

  void onRetryPressed() => DriverBottomNav.goToTab(DriverTab.route);

  @override
  Widget build(BuildContext context) {
    final screen = DriverScreen(
      bottom: const DriverBottomNav(current: DriverTab.route),
      children: [
        if (state == DriverViewState.offline) const DriverOfflineBanner(),
        const CashierPageTitle('Route'),
        SizedBox(height: 2.h),
        Text(
          '${MockDriver.today} · ${MockDriver.truck}',
          style: dText(13, color: AppColors.grey),
        ),
        SizedBox(height: 14.h),
        ...switch (state) {
          DriverViewState.loading => driverSkeleton(),
          DriverViewState.empty => [
            const DriverMessageCard(
              icon: Icons.route_outlined,
              title: 'No stops on your route',
              message:
                  'Your route appears once dispatch assigns deliveries to '
                  'you.',
            ),
          ],
          DriverViewState.error => [
            DriverMessageCard.error(
              title: 'Could not load your route',
              onAction: onRetryPressed,
            ),
          ],
          _ => _buildContent(),
        },
      ],
    );

    if (navigateOpen) {
      return CashierSheetOverlay(
        background: screen,
        sheet: NavigateSheet(stop: MockStops.next, onClose: onRetryPressed),
      );
    }
    return screen;
  }

  List<Widget> _buildContent() => [
    AppCard(
      child: Column(
        children: [
          const _RouteMap(stops: MockStops.today),
          SizedBox(height: 14.h),
          IntrinsicHeight(
            child: Row(
              children: [
                _stat('Total distance', MockDriverCopy.totalDistance),
                const VerticalDivider(width: 1),
                SizedBox(width: 16.w),
                _stat('Total time', MockDriverCopy.totalTime),
              ],
            ),
          ),
        ],
      ),
    ),
    SizedBox(height: 22.h),
    const CashierSectionTitle('Stops'),
    SizedBox(height: 10.h),
    for (var i = 0; i < MockStops.today.length; i++) ...[
      _StopCard(number: i + 1, stop: MockStops.today[i]),
      SizedBox(height: 10.h),
    ],
  ];

  Widget _stat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: dText(11, color: AppColors.grey)),
        SizedBox(height: 2.h),
        Text(value, style: dText(18, weight: FontWeight.w800)),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Stylized route
// ---------------------------------------------------------------------------
class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.stops});

  final List<MockStop> stops;

  /// Stop positions in a 0–1 box.
  static const List<Offset> points = [
    Offset(.10, .70),
    Offset(.29, .30),
    Offset(.49, .70),
    Offset(.71, .28),
    Offset(.89, .70),
  ];

  @override
  Widget build(BuildContext context) {
    // The driver is halfway between the last finished stop and the next one.
    const done = MockStops.completed;
    final pin = (points[done - 1] + points[done]) / 2;
    return SizedBox(
      height: 210.h,
      child: LayoutBuilder(
        builder: (context, box) {
          Widget at(Offset p, double width, double size, Widget child) =>
              Positioned(
                left: p.dx * box.maxWidth - width / 2,
                top: p.dy * box.maxHeight - size / 2,
                width: width,
                child: child,
              );
          return Semantics(
            label: 'Route with ${stops.length} stops, $done completed',
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RoutePainter(
                      points: points,
                      completed: done,
                      radius: 18.r,
                    ),
                  ),
                ),
                for (var i = 0; i < stops.length; i++)
                  if (points[i].dy < .5)
                    // Upper stops: label on top, clear of the driver pin.
                    Positioned(
                      left: points[i].dx * box.maxWidth - 35.w,
                      bottom: (1 - points[i].dy) * box.maxHeight - 17.w,
                      width: 70.w,
                      child: _marker(i + 1, stops[i], labelOnTop: true),
                    )
                  else
                    at(points[i], 70.w, 34.w, _marker(i + 1, stops[i])),
                at(pin, 40.w, 40.w, _driverPin()),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _driverPin() => Container(
    height: 40.w,
    decoration: BoxDecoration(
      color: AppColors.primaryBlue,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.white, width: 3),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Icon(
      Icons.local_shipping_rounded,
      size: 18.sp,
      color: AppColors.white,
    ),
  );

  /// Numbered circle with its ETA (or finish time) below or above.
  Widget _marker(int number, MockStop stop, {bool labelOnTop = false}) {
    final done = stop.status.isFinal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      verticalDirection: labelOnTop
          ? VerticalDirection.up
          : VerticalDirection.down,
      children: [
        Container(
          width: 34.w,
          height: 34.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? AppColors.success : AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: done ? AppColors.white : AppColors.deepBlue,
              width: 2.5,
            ),
            boxShadow: AppShadows.small,
          ),
          child: Text(
            '$number',
            style: dText(
              14,
              weight: FontWeight.w800,
              color: done ? AppColors.white : AppColors.deepBlue,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            done ? stop.finishedAt : 'ETA ${stop.eta}',
            maxLines: 1,
            style: dText(
              11,
              weight: FontWeight.w700,
              color: done ? AppColors.success : AppColors.deepBlue,
            ),
          ),
        ),
      ],
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.points,
    required this.completed,
    required this.radius,
  });

  final List<Offset> points;
  final int completed;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final area = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.clipRRect(area);
    canvas.drawRRect(area, Paint()..color = const Color(0xFFEFF4FC));

    // Faint street grid, only to hint at a map.
    final street = Paint()
      ..color = AppColors.white
      ..strokeWidth = 7;
    for (final y in [.16, .46, .80]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * (y - .06)),
        street,
      );
    }
    for (final x in [.18, .40, .60, .82]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * (x + .05), size.height),
        street,
      );
    }

    Path leg(int i) {
      final a = points[i].scale(size.width, size.height);
      final b = points[i + 1].scale(size.width, size.height);
      final mx = (a.dx + b.dx) / 2;
      return Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i + 1 < points.length; i++) {
      final path = leg(i);
      if (i < completed - 1) {
        canvas.drawPath(path, line..color = AppColors.success);
        continue;
      }
      canvas.drawPath(path, line..color = const Color(0xFFA9C6EE));
      if (i == completed - 1) {
        // Half of the current leg is already driven.
        final metric = path.computeMetrics().first;
        canvas.drawPath(
          metric.extractPath(0, metric.length / 2),
          line..color = AppColors.primaryBlue,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.completed != completed || old.points != points;
}

// ---------------------------------------------------------------------------
// Stop card
// ---------------------------------------------------------------------------
class _StopCard extends StatelessWidget {
  const _StopCard({required this.number, required this.stop});

  final int number;
  final MockStop stop;

  @override
  Widget build(BuildContext context) {
    final done = stop.status.isFinal;
    return DriverTapCard(
      onTap: () => openDriverDelivery(stop),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? kSuccessBg : AppColors.lightBlue,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: dText(
                    14,
                    weight: FontWeight.w800,
                    color: done ? AppColors.success : AppColors.deepBlue,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stop.customer,
                            style: dText(15, weight: FontWeight.w700),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        DeliveryStatusChip(stop.status),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(stop.street, style: dText(14, height: 1.3)),
                    SizedBox(height: 2.h),
                    Text(
                      done
                          ? 'Delivered at ${stop.finishedAt}'
                          : 'ETA ${stop.eta} · window ${stop.window}',
                      style: dText(12.5, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!done) ...[
            SizedBox(height: 14.h),
            if (stop == MockStops.next)
              CashierPrimaryButton(
                label: 'Navigate',
                icon: Icons.near_me_outlined,
                onPressed: () => NavigateSheet.open(stop),
              )
            else
              CashierSecondaryButton(
                label: 'Navigate',
                icon: Icons.near_me_outlined,
                height: 52,
                fg: AppColors.deepBlue,
                onPressed: () => NavigateSheet.open(stop),
              ),
          ],
        ],
      ),
    );
  }
}
