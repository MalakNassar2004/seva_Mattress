import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_widgets.dart';

/// D3_Delivery — one delivery. The primary action follows the status:
/// Start delivery → I have arrived → Complete delivery. Finished deliveries
/// are read-only and show the proof or the problem report.
/// No prices or amounts, only the "Cleared for delivery" chip.
/// Routes: /driver/delivery (+ one sub-route per status and state).
class D3DeliveryView extends StatelessWidget {
  const D3DeliveryView({
    super.key,
    required this.status,
    this.state = DriverViewState.normal,
  });

  final DriverStatus status;
  final DriverViewState state;

  /// Toasts sit above the two footer buttons.
  static const double _toastBottom = 156;

  // ------------------------------------------------------------------
  // Actions (navigation only — for the controller)
  // ------------------------------------------------------------------
  void onCallPressed(MockStop stop) {
    // TODO(controller): open the phone app with the customer's number.
    showDriverToast(
      'Calling ${stop.customer}…',
      success: false,
      bottom: _toastBottom,
    );
  }

  void onTextPressed(MockStop stop) {
    // TODO(controller): open the messages app with the customer's number.
    showDriverToast(
      'Opening a message to ${stop.customer}…',
      success: false,
      bottom: _toastBottom,
    );
  }

  void onPrimaryPressed(MockStop stop) {
    // TODO(controller): save the new status before moving on.
    switch (status) {
      case DriverStatus.scheduled:
        Get.offNamed(DriverRoutes.deliveryOut, arguments: stop);
        showDriverToast('Delivery started', bottom: _toastBottom);
      case DriverStatus.outForDelivery:
        Get.offNamed(DriverRoutes.deliveryArrived, arguments: stop);
        showDriverToast('Marked as arrived', bottom: _toastBottom);
      default:
        Get.toNamed(DriverRoutes.complete, arguments: stop);
    }
  }

  void onReportPressed(MockStop stop) {
    Get.toNamed(DriverRoutes.report, arguments: stop);
  }

  void onRetryPressed(MockStop stop) {
    Get.offNamed(DriverRoutes.delivery, arguments: stop);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final stop = driverStopOf(context, fallback: status);
    final hasContent =
        state == DriverViewState.normal || state == DriverViewState.offline;
    return DriverScreen(
      bottom: hasContent && !status.isFinal ? _buildFooter(stop) : null,
      children: [
        if (state == DriverViewState.offline) const DriverOfflineBanner(),
        const DriverTopBar(),
        SizedBox(height: 16.h),
        ...switch (state) {
          DriverViewState.loading => driverSkeleton(),
          DriverViewState.error => [
            DriverMessageCard.error(
              title: 'Could not load this delivery',
              onAction: () => onRetryPressed(stop),
            ),
          ],
          _ => _buildContent(stop),
        },
      ],
    );
  }

  List<Widget> _buildContent(MockStop stop) => [
    CashierPageTitle(stop.order),
    SizedBox(height: 8.h),
    Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [DeliveryStatusChip(status), WindowChip(stop.window)],
    ),
    SizedBox(height: 16.h),
    AppCard(
      padding: EdgeInsets.fromLTRB(8.w, 16.h, 8.w, 14.h),
      child: _StatusStepper(status: status),
    ),
    SizedBox(height: 14.h),
    if (status.isFinal) ...[
      status == DriverStatus.delivered
          ? _ProofCard(stop: stop)
          : _ProblemCard(stop: stop),
      SizedBox(height: 14.h),
    ],
    _buildCustomer(stop),
    SizedBox(height: 14.h),
    _buildItems(stop),
    SizedBox(height: 14.h),
    _buildPayment(),
    SizedBox(height: 16.h),
    const AuditNote(MockDriverCopy.audit),
  ];

  Widget _buildCustomer(MockStop stop) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer', style: dText(11, color: AppColors.grey)),
          SizedBox(height: 2.h),
          Text(stop.customer, style: dText(18, weight: FontWeight.w800)),
          if (!status.isFinal) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: CashierSecondaryButton(
                    label: 'Call',
                    icon: Icons.phone_outlined,
                    fg: AppColors.deepBlue,
                    onPressed: () => onCallPressed(stop),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: CashierSecondaryButton(
                    label: 'Text',
                    icon: Icons.chat_bubble_outline_rounded,
                    fg: AppColors.deepBlue,
                    onPressed: () => onTextPressed(stop),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
          ],
          DriverInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Delivery address',
            value: '${stop.street}\n${stop.city}',
            large: true,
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
          if (stop.instructions != null)
            DriverInfoRow(
              icon: Icons.sticky_note_2_outlined,
              label: 'Special instructions',
              value: stop.instructions!,
            ),
          if (!status.isFinal) ...[
            SizedBox(height: 14.h),
            CashierSecondaryButton(
              label: 'Navigate',
              icon: Icons.near_me_outlined,
              fg: AppColors.deepBlue,
              onPressed: () => NavigateSheet.open(stop),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItems(MockStop stop) {
    final tags = [
      if (stop.twoPersonLift) const LiftChip(label: '2-person lift required'),
      if (stop.whiteGlove)
        const StatusChip(
          label: 'White-glove setup',
          fg: AppColors.deepBlue,
          bg: AppColors.lightBlue,
          icon: Icons.auto_awesome_outlined,
        ),
      if (stop.removeOldMattress)
        const StatusChip(
          label: 'Remove old mattress',
          fg: AppColors.textDark,
          bg: AppColorsExtra.panelGrey,
          border: AppColors.border,
          icon: Icons.recycling_rounded,
        ),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Items'),
          for (final item in stop.items)
            DriverInfoRow(
              icon: item.isPillow ? Icons.cloud_outlined : Icons.bed_outlined,
              label: item.detail,
              value: item.name,
            ),
          DriverInfoRow(
            icon: Icons.scale_outlined,
            label: 'Approximate weight',
            value: stop.weight,
          ),
          if (tags.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Wrap(spacing: 8.w, runSpacing: 8.h, children: tags),
          ],
        ],
      ),
    );
  }

  Widget _buildPayment() {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text('Payment', style: dText(16, weight: FontWeight.w700)),
          ),
          const StatusChip(
            label: MockDriverCopy.cleared,
            fg: AppColors.success,
            bg: kSuccessBg,
            icon: Icons.verified_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(MockStop stop) {
    final (label, icon) = switch (status) {
      DriverStatus.scheduled => (
        'Start delivery',
        Icons.local_shipping_outlined,
      ),
      DriverStatus.outForDelivery => (
        'I have arrived',
        Icons.location_on_outlined,
      ),
      _ => ('Complete delivery', Icons.task_alt_rounded),
    };
    return DriverFooter(
      children: [
        CashierPrimaryButton(
          label: label,
          icon: icon,
          onPressed: () => onPrimaryPressed(stop),
        ),
        SizedBox(height: 10.h),
        CashierSecondaryButton(
          label: 'Report a problem',
          icon: Icons.report_problem_outlined,
          onPressed: () => onReportPressed(stop),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Status stepper: Scheduled → Out for delivery → Arrived → Delivered
// ---------------------------------------------------------------------------
class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.status});

  final DriverStatus status;

  @override
  Widget build(BuildContext context) {
    final current = switch (status) {
      DriverStatus.scheduled => 0,
      DriverStatus.outForDelivery => 1,
      DriverStatus.arrived => 2,
      _ => 3,
    };
    // The last step shows how the delivery ended.
    final (lastLabel, lastColor, lastIcon) = switch (status) {
      DriverStatus.failed => ('Failed', AppColors.danger, Icons.close_rounded),
      DriverStatus.rescheduled => (
        'Rescheduled',
        AppColors.grey,
        Icons.event_repeat_rounded,
      ),
      _ => ('Delivered', AppColors.success, Icons.check_rounded),
    };
    final labels = ['Scheduled', 'Out for delivery', 'Arrived', lastLabel];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    _line(visible: i > 0, done: i <= current),
                    _dot(
                      done: i < current || status.isFinal,
                      current: i == current,
                      color: i == 3 ? lastColor : AppColors.success,
                      icon: i == 3 ? lastIcon : Icons.check_rounded,
                    ),
                    _line(visible: i < labels.length - 1, done: i < current),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: dText(
                    11,
                    weight: i == current ? FontWeight.w800 : FontWeight.w500,
                    color: i == 3 && status.isFinal
                        ? lastColor
                        : i == current
                        ? AppColors.deepBlue
                        : i < current
                        ? AppColors.textDark
                        : AppColors.grey,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _line({required bool visible, required bool done}) => Expanded(
    child: Container(
      height: 2.5,
      color: !visible
          ? Colors.transparent
          : done
          ? AppColors.success
          : AppColors.border,
    ),
  );

  Widget _dot({
    required bool done,
    required bool current,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 26.w,
      height: 26.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? color
            : current
            ? AppColors.lightBlue
            : AppColors.white,
        border: Border.all(
          color: done
              ? color
              : current
              ? AppColors.primaryBlue
              : AppColors.border,
          width: 2,
        ),
      ),
      child: done
          ? Icon(icon, size: 15.sp, color: AppColors.white)
          : current
          ? Container(
              width: 9.w,
              height: 9.w,
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Read-only cards
// ---------------------------------------------------------------------------
class _ProofCard extends StatelessWidget {
  const _ProofCard({required this.stop});

  final MockStop stop;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Proof of delivery'),
          SizedBox(height: 12.h),
          DriverPhotoTiles(count: stop.photos),
          SizedBox(height: 12.h),
          Row(
            children: [
              Semantics(
                image: true,
                label: 'Signature',
                child: Container(
                  width: 120.w,
                  height: 64.h,
                  decoration: BoxDecoration(
                    color: AppColorsExtra.panelGrey,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: CustomPaint(
                    painter: SignaturePainter(SignaturePainter.mock),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Received by',
                      style: dText(11, color: AppColors.grey),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      stop.receivedBy ?? stop.customer,
                      style: dText(14, weight: FontWeight.w700),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Delivered at ${stop.finishedAt}',
                      style: dText(12, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (stop.note != null)
            DriverInfoRow(
              icon: Icons.sticky_note_2_outlined,
              label: 'Notes',
              value: stop.note!,
            ),
        ],
      ),
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.stop});

  final MockStop stop;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Problem report'),
          DriverInfoRow(
            icon: Icons.report_problem_outlined,
            label: 'Reason · reported at ${stop.finishedAt}',
            value: stop.failReason ?? MockDriverCopy.otherReason,
          ),
          if (stop.newDate != null)
            DriverInfoRow(
              icon: Icons.event_repeat_rounded,
              label: 'New date',
              value: stop.newDate!,
            ),
          if (stop.note != null)
            DriverInfoRow(
              icon: Icons.sticky_note_2_outlined,
              label: 'Note',
              value: stop.note!,
            ),
          if (stop.photos > 0) ...[
            SizedBox(height: 14.h),
            DriverPhotoTiles(count: stop.photos),
          ],
        ],
      ),
    );
  }
}
