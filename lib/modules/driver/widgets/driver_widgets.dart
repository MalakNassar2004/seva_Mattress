import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/page_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';

/// Shared building blocks for the DRIVER screens. Buttons, fields, sheets,
/// chips and toasts come from the Cashier kit so both roles stay identical;
/// only what the driver needs on top of that lives here.
/// Every touch target is at least 48 px (drivers often wear gloves).

/// States shared by the data screens (Today, Route, Detail, History, Profile).
enum DriverViewState { normal, loading, empty, offline, error }

/// Status backgrounds from the design system.
const Color kSuccessBg = Color(0xFFE7F6EC);
const Color kWarningBg = Color(0xFFFEF3E2);
const Color kDangerBg = Color(0xFFFDECEC);

/// Short text style helper.
TextStyle dText(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color color = AppColors.textDark,
  double? height,
}) => TextStyle(
  fontSize: size.sp,
  fontWeight: weight,
  color: color,
  height: height,
);

// ---------------------------------------------------------------------------
// Navigation helpers
// ---------------------------------------------------------------------------

/// The stop passed to this route, or a sample for static frames. Read from
/// the route itself: Get.arguments changes while a bottom sheet is open.
MockStop driverStopOf(
  BuildContext context, {
  DriverStatus fallback = DriverStatus.scheduled,
}) {
  final args = ModalRoute.of(context)?.settings.arguments;
  return args is MockStop ? args : MockStops.sampleFor(fallback);
}

/// Opens D3 in the variant that matches the stop's status.
void openDriverDelivery(MockStop stop) {
  Get.toNamed(switch (stop.status) {
    DriverStatus.scheduled => DriverRoutes.delivery,
    DriverStatus.outForDelivery => DriverRoutes.deliveryOut,
    DriverStatus.arrived => DriverRoutes.deliveryArrived,
    DriverStatus.delivered => DriverRoutes.deliveryDelivered,
    DriverStatus.failed => DriverRoutes.deliveryFailed,
    DriverStatus.rescheduled => DriverRoutes.deliveryRescheduled,
  }, arguments: stop);
}

/// Closes the top sheet or screen, or opens Today when a static frame was
/// opened directly and there is nothing to go back to.
void driverBack<T>([T? result]) {
  final nav = Get.key.currentState;
  if (nav != null && nav.canPop()) {
    nav.pop<T>(result);
  } else {
    Get.offAllNamed(DriverRoutes.today);
  }
}

Future<T?> openDriverSheet<T>(Widget sheet) => Get.bottomSheet<T>(
  sheet,
  isScrollControlled: true,
  barrierColor: Colors.black45,
  backgroundColor: Colors.transparent,
);

OverlayEntry? _toast;
Timer? _toastTimer;

/// Bottom toast, same look as the Cashier one. [bottom] keeps it above the
/// nav bar or the action footer. Not a GetX snackbar: that one also blocks
/// touches in the empty margin under it, so the primary action would not
/// react while the toast is showing.
void showDriverToast(
  String message, {
  bool success = true,
  double bottom = 96,
}) {
  final overlay = Get.key.currentState?.overlay;
  if (overlay == null) return;
  _hideDriverToast();
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16.w,
      right: 16.w,
      bottom: bottom.h + MediaQuery.paddingOf(context).bottom,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 16 * (1 - t)),
              child: child,
            ),
          ),
          child: Semantics(
            liveRegion: true,
            child: Material(
              type: MaterialType.transparency,
              child: CashierToast(message: message, success: success),
            ),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(seconds: 3), _hideDriverToast);
}

void _hideDriverToast() {
  _toastTimer?.cancel();
  _toast?.remove();
  _toast = null;
}

// ---------------------------------------------------------------------------
// Screen frame
// ---------------------------------------------------------------------------

/// Soft background + scrolling content + a fixed [bottom] (nav or footer).
class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key, required this.children, this.bottom});

  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: children,
                ),
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// White action footer docked at the bottom (thumb reach).
class DriverFooter extends StatelessWidget {
  const DriverFooter({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.small,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

/// Back pill (48 px) + "Truck #2 · Driver" context chip.
class DriverTopBar extends StatelessWidget {
  const DriverTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(30.r);
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: AppShadows.small,
          ),
          child: Material(
            color: AppColors.white,
            borderRadius: radius,
            child: InkWell(
              onTap: driverBack,
              borderRadius: radius,
              child: Container(
                height: 48.h,
                padding: EdgeInsets.fromLTRB(10.w, 0, 16.w, 0),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_left_rounded,
                      size: 22.sp,
                      color: AppColors.deepBlue,
                    ),
                    Text(
                      'Back',
                      style: dText(
                        13.5,
                        weight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        const Flexible(
          child: StatusChip(
            label: MockDriver.contextChip,
            fg: AppColors.grey,
            bg: AppColors.white,
            border: AppColors.border,
            icon: Icons.local_shipping_outlined,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Chips
// ---------------------------------------------------------------------------

/// Delivery status chip, the same everywhere in the driver app.
class DeliveryStatusChip extends StatelessWidget {
  const DeliveryStatusChip(this.status, {super.key});

  final DriverStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      DriverStatus.scheduled => const StatusChip(
        label: 'Scheduled',
        fg: AppColors.deepBlue,
        bg: AppColors.lightBlue,
      ),
      DriverStatus.outForDelivery => const StatusChip(
        label: 'Out for delivery',
        fg: AppColors.white,
        bg: AppColors.deepBlue,
      ),
      DriverStatus.arrived => const StatusChip(
        label: 'Arrived',
        fg: AppColors.warning,
        bg: kWarningBg,
        border: AppColorsExtra.warningBorder,
      ),
      DriverStatus.delivered => const StatusChip(
        label: 'Delivered',
        fg: AppColors.success,
        bg: kSuccessBg,
      ),
      DriverStatus.failed => const StatusChip(
        label: 'Failed',
        fg: AppColors.danger,
        bg: kDangerBg,
        border: AppColorsExtra.dangerBorder,
      ),
      DriverStatus.rescheduled => const StatusChip(
        label: 'Rescheduled',
        fg: AppColors.grey,
        bg: AppColorsExtra.panelGrey,
        border: AppColors.border,
      ),
    };
  }
}

/// "2-person lift" warning chip.
class LiftChip extends StatelessWidget {
  const LiftChip({super.key, this.label = '2-person lift'});

  final String label;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: label,
    fg: AppColors.warning,
    bg: kWarningBg,
    border: AppColorsExtra.warningBorder,
    icon: Icons.people_alt_outlined,
  );
}

/// Time window chip ("11:30 – 13:30").
class WindowChip extends StatelessWidget {
  const WindowChip(this.window, {super.key});

  final String window;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: window,
    fg: AppColors.deepBlue,
    bg: AppColors.white,
    border: AppColorsExtra.infoBorder,
    icon: Icons.schedule_rounded,
  );
}

/// Selectable pill with a 48 px touch target (filters, problem reasons).
class DriverSelectChip extends StatelessWidget {
  const DriverSelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(30.r);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primaryBlue : AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? AppColors.primaryBlue : AppColors.border,
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: dText(
                  13,
                  weight: FontWeight.w700,
                  color: selected ? AppColors.white : AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Banners + states
// ---------------------------------------------------------------------------

class DriverOfflineBanner extends StatelessWidget {
  const DriverOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 14.h),
    child: const CashierOfflineBanner(message: MockDriverCopy.offline),
  );
}

/// Red inline banner for a failed submit.
class DriverErrorBanner extends StatelessWidget {
  const DriverErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: kDangerBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsExtra.dangerBorder),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18.sp,
            color: AppColors.danger,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: dText(
                12.5,
                weight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered message card for the empty and error states.
class DriverMessageCard extends StatelessWidget {
  const DriverMessageCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.error = false,
    this.actionLabel,
    this.onAction,
  });

  /// Error look with "Try again".
  const DriverMessageCard.error({
    super.key,
    required this.title,
    required this.onAction,
  }) : icon = Icons.cloud_off_rounded,
       message = 'Check your connection and try again.',
       error = true,
       actionLabel = 'Try again';

  final IconData icon;
  final String title;
  final String message;
  final bool error;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: error ? kDangerBg : AppColors.lightBlue,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 28.sp,
              color: error ? AppColors.danger : AppColors.primaryBlue,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: dText(16, weight: FontWeight.w700),
          ),
          SizedBox(height: 4.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: dText(13, color: AppColors.grey, height: 1.4),
          ),
          if (actionLabel != null) ...[
            SizedBox(height: 18.h),
            CashierSecondaryButton(
              label: actionLabel!,
              icon: Icons.refresh_rounded,
              fg: AppColors.deepBlue,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Skeleton cards while a screen loads.
List<Widget> driverSkeleton({int cards = 3}) => [
  const SkeletonCard(height: 120),
  for (var i = 0; i < cards; i++) ...[
    SizedBox(height: 12.h),
    const SkeletonCard(lines: 2),
  ],
];

// ---------------------------------------------------------------------------
// Cards + rows
// ---------------------------------------------------------------------------

/// White tappable card (radius 22, soft shadow).
class DriverTapCard extends StatelessWidget {
  const DriverTapCard({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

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
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: EdgeInsets.all(16.w), child: child),
        ),
      ),
    );
  }
}

/// Delivery list card (Today, History): time + status, name, address.
class DeliveryListCard extends StatelessWidget {
  const DeliveryListCard({
    super.key,
    required this.stop,
    required this.time,
    required this.onTap,
  });

  final MockStop stop;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DriverTapCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        time,
                        style: dText(
                          13,
                          weight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                    ),
                    DeliveryStatusChip(stop.status),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(stop.customer, style: dText(15, weight: FontWeight.w700)),
                SizedBox(height: 2.h),
                Text(stop.street, style: dText(13, color: AppColors.grey)),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 22.sp,
            color: AppColors.greyLight,
          ),
        ],
      ),
    );
  }
}

/// Icon + label + value line (address, gate code, floor, ...).
class DriverInfoRow extends StatelessWidget {
  const DriverInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.large = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColorsExtra.panelGrey,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, size: 18.sp, color: AppColors.deepBlue),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: dText(11, color: AppColors.grey)),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: dText(
                    large ? 17 : 14,
                    weight: large ? FontWeight.w700 : FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Photos
// ---------------------------------------------------------------------------

/// Up to 3 mock photos + a dashed "Add photo" tile. Without [onAdd] the
/// tiles are read-only thumbnails.
class DriverPhotoTiles extends StatelessWidget {
  const DriverPhotoTiles({
    super.key,
    required this.count,
    this.onAdd,
    this.onRemove,
  });

  static const int max = 3;

  final int count;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  static const List<IconData> _mock = [
    Icons.bed_outlined,
    Icons.door_front_door_outlined,
    Icons.inventory_2_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < max; i++) ...[
          if (i > 0) SizedBox(width: 10.w),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: i < count
                  ? _photo(i)
                  : i == count && onAdd != null
                  ? _add()
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _photo(int i) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          image: true,
          label: 'Photo ${i + 1}',
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F0FD), Color(0xFFBFD4F3)],
              ),
            ),
            child: Icon(_mock[i], size: 34.sp, color: AppColors.deepBlue),
          ),
        ),
        // Mock photos are interchangeable, so only the last can be removed.
        if (onRemove != null && i == count - 1)
          Positioned(
            right: 0,
            top: 0,
            child: Semantics(
              button: true,
              label: 'Remove photo ${i + 1}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: Container(
                  width: 48.w,
                  height: 48.w,
                  alignment: Alignment.topRight,
                  padding: EdgeInsets.all(6.w),
                  child: Container(
                    width: 26.w,
                    height: 26.w,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.small,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16.sp,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _add() {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAdd,
        child: DashedBox(
          radius: 16,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 24.sp,
                  color: AppColors.primaryBlue,
                ),
                SizedBox(height: 6.h),
                Text(
                  'Add photo',
                  style: dText(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Photos card title + editable tiles (D4, D5).
class DriverPhotoPicker extends StatelessWidget {
  const DriverPhotoPicker({
    super.key,
    required this.count,
    required this.onChanged,
  });

  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CashierSectionTitle(
          'Photos',
          trailing: Text(
            '$count of ${DriverPhotoTiles.max}',
            style: dText(12, weight: FontWeight.w600, color: AppColors.grey),
          ),
        ),
        SizedBox(height: 12.h),
        DriverPhotoTiles(
          count: count,
          // TODO(controller): open the camera.
          onAdd: () => onChanged(count + 1),
          onRemove: () => onChanged(count - 1),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Signature
// ---------------------------------------------------------------------------

/// Paints signature strokes. Points are relative (0–1) to the box, so the
/// same strokes work in the pad and in the thumbnail.
class SignaturePainter extends CustomPainter {
  const SignaturePainter(this.strokes);

  final List<List<Offset>> strokes;

  static List<List<Offset>> get mock => [
    for (final s in MockDriverCopy.signature)
      [for (final (x, y) in s) Offset(x, y)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height > 100 ? 2.6 : 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
    for (final stroke in strokes) {
      final start = at(stroke.first);
      final path = Path()..moveTo(start.dx, start.dy);
      for (var i = 1; i < stroke.length; i++) {
        final from = at(stroke[i - 1]);
        final mid = (from + at(stroke[i])) / 2;
        path.quadraticBezierTo(from.dx, from.dy, mid.dx, mid.dy);
      }
      final last = at(stroke.last);
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, paint);
    }
  }

  // Strokes grow in place while signing.
  @override
  bool shouldRepaint(SignaturePainter old) => true;
}

/// Claims the touch at once, so signing never scrolls the page.
class _EagerPanRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Drawing area. [onStart] / [onMove] receive relative (0–1) points.
class SignaturePad extends StatelessWidget {
  const SignaturePad({
    super.key,
    required this.strokes,
    required this.onStart,
    required this.onMove,
  });

  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onMove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160.h,
      child: LayoutBuilder(
        builder: (context, box) {
          Offset relative(Offset p) => Offset(
            (p.dx / box.maxWidth).clamp(0.0, 1.0),
            (p.dy / box.maxHeight).clamp(0.0, 1.0),
          );
          return Semantics(
            label: 'Signature area',
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: {
                _EagerPanRecognizer:
                    GestureRecognizerFactoryWithHandlers<_EagerPanRecognizer>(
                      _EagerPanRecognizer.new,
                      (r) => r
                        ..onDown = ((d) => onStart(relative(d.localPosition)))
                        ..onUpdate = ((d) => onMove(relative(d.localPosition))),
                    ),
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColorsExtra.panelGrey,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      left: 20.w,
                      right: 20.w,
                      bottom: 30.h,
                      child: const Divider(),
                    ),
                    if (strokes.isEmpty)
                      Center(
                        child: Text(
                          'Customer signs here',
                          style: dText(13, color: AppColors.grey),
                        ),
                      ),
                    CustomPaint(painter: SignaturePainter(strokes)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Success screen (delivery completed, report submitted)
// ---------------------------------------------------------------------------
class DriverDoneScreen extends StatelessWidget {
  const DriverDoneScreen({
    super.key,
    required this.title,
    required this.message,
    required this.stop,
    required this.status,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String message;
  final MockStop stop;
  final DriverStatus status;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Already sent: there is no way back into the form.
      canPop: false,
      child: DriverScreen(
        bottom: DriverFooter(
          children: [
            CashierPrimaryButton(label: buttonLabel, onPressed: onPressed),
          ],
        ),
        children: [
          SizedBox(height: 72.h),
          Center(
            child: Container(
              width: 92.w,
              height: 92.w,
              decoration: BoxDecoration(
                color: kSuccessBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.25),
                  width: 6,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 46.sp,
                color: AppColors.success,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: dText(26, weight: FontWeight.w800, height: 1.2),
          ),
          SizedBox(height: 6.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: dText(14, color: AppColors.grey, height: 1.4),
          ),
          SizedBox(height: 28.h),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stop.order,
                        style: dText(
                          13,
                          weight: FontWeight.w700,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                    DeliveryStatusChip(status),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(stop.customer, style: dText(16, weight: FontWeight.w700)),
                SizedBox(height: 2.h),
                Text(stop.fullAddress, style: dText(13, color: AppColors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Navigate sheet (D2, D3)
// ---------------------------------------------------------------------------
class NavigateSheet extends StatelessWidget {
  const NavigateSheet({
    super.key,
    required this.stop,
    this.onClose = driverBack,
  });

  final MockStop stop;
  final VoidCallback onClose;

  static void open(MockStop stop) {
    openDriverSheet<void>(NavigateSheet(stop: stop));
  }

  void onCopyPressed() {
    Clipboard.setData(ClipboardData(text: stop.fullAddress));
    onClose();
    showDriverToast('Address copied');
  }

  void onOpenMapsPressed() {
    // TODO(controller): open the address in the phone's maps app.
    onClose();
    showDriverToast('Opening Maps…', success: false);
  }

  @override
  Widget build(BuildContext context) {
    return CashierSheet(
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CashierPrimaryButton(
            label: 'Open in Maps',
            icon: Icons.near_me_outlined,
            onPressed: onOpenMapsPressed,
          ),
          SizedBox(height: 10.h),
          CashierSecondaryButton(
            label: 'Copy address',
            icon: Icons.copy_rounded,
            height: 52,
            onPressed: onCopyPressed,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Navigate to ${stop.customer}',
                  style: dText(16, weight: FontWeight.w700),
                ),
              ),
              Semantics(
                button: true,
                label: 'Close',
                child: InkResponse(
                  onTap: onClose,
                  radius: 24.r,
                  child: SizedBox(
                    width: 48.w,
                    height: 48.w,
                    child: Icon(
                      Icons.close_rounded,
                      size: 22.sp,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            stop.street,
            style: dText(24, weight: FontWeight.w800, height: 1.25),
          ),
          SizedBox(height: 2.h),
          Text(
            stop.city,
            style: dText(16, weight: FontWeight.w600, color: AppColors.grey),
          ),
          if (stop.gateCode != null)
            DriverInfoRow(
              icon: Icons.dialpad_rounded,
              label: 'Gate code',
              value: stop.gateCode!,
              large: true,
            ),
          if (stop.access != null)
            DriverInfoRow(
              icon: Icons.stairs_outlined,
              label: 'Floor and access',
              value: stop.access!,
            ),
        ],
      ),
    );
  }
}
