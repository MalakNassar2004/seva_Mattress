import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/driver_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/shared_widgets.dart';
import '../../cashier/widgets/cashier_widgets.dart';
import '../driver_mock.dart';
import '../widgets/driver_widgets.dart';

enum D4CompleteVariant {
  /// Empty form, primary button disabled.
  normal,

  /// Everything filled, primary button enabled.
  ready,

  /// "Received by" missing (inline validation).
  nameError,

  /// Filled form + offline banner.
  offline,

  /// Filled form + "could not send" banner.
  error,

  /// Static frame with the confirmation sheet open.
  confirm,
}

/// D4_Complete — proof of completion: checklist, photos, signature, notes.
/// Routes: /driver/complete (+ /ready, /name-error, /offline, /error,
/// /confirm). Success is D4SuccessView.
///
/// The only state here is what is ticked / drawn on screen.
/// TODO(controller): move it to the controller and submit it.
class D4CompleteView extends StatefulWidget {
  const D4CompleteView({super.key, this.variant = D4CompleteVariant.normal});

  final D4CompleteVariant variant;

  @override
  State<D4CompleteView> createState() => _D4CompleteViewState();
}

class _D4CompleteViewState extends State<D4CompleteView> {
  late final bool _prefilled = widget.variant != D4CompleteVariant.normal;

  late final Set<String> _checked = _prefilled
      ? _checklist(MockStops.david).toSet()
      : {};
  late int _photos = _prefilled ? 2 : 0;
  late List<List<Offset>> _strokes = _prefilled ? SignaturePainter.mock : [];
  late bool _showNameError = widget.variant == D4CompleteVariant.nameError;
  late String _receivedBy = _prefilled && !_showNameError
      ? MockStops.david.customer
      : '';

  static List<String> _checklist(MockStop stop) => [
    'Items inspected with customer',
    'Set up in the room',
    if (stop.removeOldMattress) 'Old mattress removed',
    'Packaging removed',
  ];

  /// A single tap is not a signature.
  bool get _signed => _strokes.any((s) => s.length > 2);

  // ------------------------------------------------------------------
  // Actions
  // ------------------------------------------------------------------
  void onConfirmPressed(MockStop stop) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_receivedBy.trim().isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    openDriverSheet<void>(
      _confirmSheet(
        stop,
        onConfirm: () {
          driverBack();
          onDeliveryConfirmed(stop);
        },
        onCancel: driverBack,
      ),
    );
  }

  void onDeliveryConfirmed(MockStop stop) {
    // TODO(controller): upload the proof and set the status to Delivered.
    Get.offNamed(DriverRoutes.completeSuccess, arguments: stop);
  }

  Widget _confirmSheet(
    MockStop stop, {
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) => _ConfirmDeliverySheet(
    stop: stop,
    receivedBy: _receivedBy.trim(),
    photos: _photos,
    onConfirm: onConfirm,
    onCancel: onCancel,
  );

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final stop = driverStopOf(context);
    final checklist = _checklist(stop);
    final checksLeft = checklist.where((c) => !_checked.contains(c)).length;
    final ready = checksLeft == 0 && _signed;

    final screen = DriverScreen(
      bottom: DriverFooter(
        children: [
          if (!ready) ...[
            Text(
              _missingText(checksLeft),
              textAlign: TextAlign.center,
              style: dText(12, weight: FontWeight.w600, color: AppColors.grey),
            ),
            SizedBox(height: 8.h),
          ],
          CashierPrimaryButton(
            label: 'Confirm delivery',
            icon: Icons.task_alt_rounded,
            onPressed: ready ? () => onConfirmPressed(stop) : null,
          ),
        ],
      ),
      children: [
        if (widget.variant == D4CompleteVariant.offline)
          const DriverOfflineBanner(),
        if (widget.variant == D4CompleteVariant.error)
          const DriverErrorBanner(
            'Could not send the delivery. Your entries are still here, '
            'please try again.',
          ),
        const DriverTopBar(),
        SizedBox(height: 16.h),
        const CashierPageTitle('Complete delivery'),
        SizedBox(height: 2.h),
        Text(
          '${stop.customer} · ${stop.order}',
          style: dText(13, color: AppColors.grey),
        ),
        SizedBox(height: 16.h),
        _buildChecklist(checklist),
        SizedBox(height: 14.h),
        AppCard(
          child: DriverPhotoPicker(
            count: _photos,
            onChanged: (n) => setState(() => _photos = n),
          ),
        ),
        SizedBox(height: 14.h),
        _buildSignature(),
        SizedBox(height: 14.h),
        AppCard(
          child: Column(
            children: [
              const CashierSectionTitle('Notes'),
              SizedBox(height: 10.h),
              const CashierField(
                prefixIcon: Icons.sticky_note_2_outlined,
                hint: 'Anything dispatch should know (optional)',
                maxLines: 3,
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        const AuditNote(MockDriverCopy.audit),
      ],
    );

    if (widget.variant == D4CompleteVariant.confirm) {
      return CashierSheetOverlay(
        background: screen,
        sheet: _confirmSheet(
          stop,
          onConfirm: () => onDeliveryConfirmed(stop),
          onCancel: () => Get.offNamed(DriverRoutes.completeReady),
        ),
      );
    }
    return screen;
  }

  String _missingText(int checksLeft) {
    final checks = checksLeft == 1 ? '1 check' : '$checksLeft checks';
    if (checksLeft > 0 && !_signed) return '$checks and a signature left';
    return checksLeft > 0 ? '$checks left' : 'Signature left';
  }

  Widget _buildChecklist(List<String> checklist) {
    return AppCard(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 6.h),
      child: Column(
        children: [
          CashierSectionTitle(
            'Checklist',
            trailing: Text(
              'Required',
              style: dText(12, weight: FontWeight.w600, color: AppColors.grey),
            ),
          ),
          SizedBox(height: 4.h),
          for (final item in checklist) _buildCheck(item),
        ],
      ),
    );
  }

  Widget _buildCheck(String item) {
    final on = _checked.contains(item);
    return Semantics(
      checked: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            setState(() => on ? _checked.remove(item) : _checked.add(item)),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 52.h),
          child: Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: on ? AppColors.success : AppColors.white,
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(
                    color: on ? AppColors.success : AppColors.greyLight,
                    width: 1.6,
                  ),
                ),
                child: on
                    ? Icon(
                        Icons.check_rounded,
                        size: 19.sp,
                        color: AppColors.white,
                      )
                    : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(item, style: dText(14, weight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignature() {
    return AppCard(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48.h,
            child: CashierSectionTitle(
              'Signature',
              trailing: TextButton(
                onPressed: _strokes.isEmpty
                    ? null
                    : () => setState(() => _strokes = []),
                style: TextButton.styleFrom(minimumSize: Size(64.w, 48.h)),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          SignaturePad(
            strokes: _strokes,
            onStart: (p) => setState(() => _strokes.add([p])),
            onMove: (p) => setState(() => _strokes.last.add(p)),
          ),
          SizedBox(height: 14.h),
          Text('Received by', style: dText(12, weight: FontWeight.w700)),
          SizedBox(height: 6.h),
          CashierField(
            prefixIcon: Icons.person_outline_rounded,
            hint: 'Name of the person who signed',
            initialValue: _receivedBy,
            keyboardType: TextInputType.name,
            errorText: _showNameError
                ? 'Enter the name of the person who signed'
                : null,
            onChanged: (v) => setState(() {
              _receivedBy = v;
              if (v.trim().isNotEmpty) _showNameError = false;
            }),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Confirmation sheet
// ---------------------------------------------------------------------------
class _ConfirmDeliverySheet extends StatelessWidget {
  const _ConfirmDeliverySheet({
    required this.stop,
    required this.receivedBy,
    required this.photos,
    required this.onConfirm,
    required this.onCancel,
  });

  final MockStop stop;
  final String receivedBy;
  final int photos;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return CashierSheet(
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CashierPrimaryButton(
            label: 'Yes, confirm delivery',
            icon: Icons.task_alt_rounded,
            onPressed: onConfirm,
          ),
          SizedBox(height: 10.h),
          CashierSecondaryButton(
            label: 'Go back',
            height: 52,
            onPressed: onCancel,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 6.h),
          Text(
            'Confirm this delivery?',
            style: dText(20, weight: FontWeight.w800),
          ),
          SizedBox(height: 4.h),
          Text(
            'The customer is notified and you cannot change it afterwards.',
            style: dText(13.5, color: AppColors.grey, height: 1.4),
          ),
          DriverInfoRow(
            icon: Icons.location_on_outlined,
            label: '${stop.customer} · ${stop.order}',
            value: stop.street,
          ),
          DriverInfoRow(
            icon: Icons.draw_outlined,
            label: 'Received by',
            value: receivedBy,
          ),
          DriverInfoRow(
            icon: Icons.photo_camera_outlined,
            label: 'Photos',
            value: photos == 0 ? 'No photos added' : '$photos added',
          ),
        ],
      ),
    );
  }
}
