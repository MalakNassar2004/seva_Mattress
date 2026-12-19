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

enum D5ReportVariant {
  /// Nothing chosen, primary button disabled.
  normal,

  /// Reason, photo, note and date filled in.
  filled,

  /// "Other" chosen without a note (inline validation).
  noteRequired,

  /// Filled form + offline banner.
  offline,

  /// Filled form + "could not send" banner.
  error,
}

/// D5_Report — failed delivery report.
/// Routes: /driver/report (+ /filled, /note-required, /offline, /error).
/// Submitted is D5SubmittedView.
///
/// The only state here is what is chosen on screen.
/// TODO(controller): move it to the controller and submit it.
class D5ReportView extends StatefulWidget {
  const D5ReportView({super.key, this.variant = D5ReportVariant.normal});

  final D5ReportVariant variant;

  @override
  State<D5ReportView> createState() => _D5ReportViewState();
}

class _D5ReportViewState extends State<D5ReportView> {
  late bool _showNoteError = widget.variant == D5ReportVariant.noteRequired;
  late final bool _prefilled =
      widget.variant != D5ReportVariant.normal && !_showNoteError;

  late String? _reason = _showNoteError
      ? MockDriverCopy.otherReason
      : _prefilled
      ? MockDriverCopy.failReasons.first
      : null;
  late int _photos = _prefilled ? 1 : 0;
  late String _note = _prefilled ? 'Rang twice and called, no answer.' : '';
  late DateTime? _date = _prefilled
      ? MockDriver.todayDate.add(const Duration(days: 2))
      : null;

  // ------------------------------------------------------------------
  // Actions
  // ------------------------------------------------------------------
  void onReasonPressed(String reason) {
    setState(() {
      _reason = reason;
      _showNoteError = false;
    });
  }

  Future<void> onDatePressed() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await openDriverSheet<DateTime>(_DateSheet(initial: _date));
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void onSubmitPressed(MockStop stop) {
    if (_reason == MockDriverCopy.otherReason && _note.trim().isEmpty) {
      setState(() => _showNoteError = true);
      return;
    }
    // TODO(controller): send the report and set the status to Failed.
    Get.offNamed(DriverRoutes.reportSubmitted, arguments: stop);
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final stop = driverStopOf(context);
    return DriverScreen(
      bottom: DriverFooter(
        children: [
          if (_reason == null) ...[
            Text(
              'Choose a reason to continue',
              style: dText(12, weight: FontWeight.w600, color: AppColors.grey),
            ),
            SizedBox(height: 8.h),
          ],
          CashierPrimaryButton(
            label: 'Submit report',
            icon: Icons.send_outlined,
            onPressed: _reason == null ? null : () => onSubmitPressed(stop),
          ),
        ],
      ),
      children: [
        if (widget.variant == D5ReportVariant.offline)
          const DriverOfflineBanner(),
        if (widget.variant == D5ReportVariant.error)
          const DriverErrorBanner(
            'Could not send the report. Your entries are still here, '
            'please try again.',
          ),
        const DriverTopBar(),
        SizedBox(height: 16.h),
        const CashierPageTitle('Report a problem'),
        SizedBox(height: 2.h),
        Text(
          '${stop.customer} · ${stop.order}',
          style: dText(13, color: AppColors.grey),
        ),
        SizedBox(height: 16.h),
        _buildReasons(),
        SizedBox(height: 14.h),
        AppCard(
          child: DriverPhotoPicker(
            count: _photos,
            onChanged: (n) => setState(() => _photos = n),
          ),
        ),
        SizedBox(height: 14.h),
        _buildNoteAndDate(),
        SizedBox(height: 16.h),
        const AuditNote(MockDriverCopy.audit),
      ],
    );
  }

  Widget _buildReasons() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('What went wrong?'),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 10.h,
            children: [
              for (final r in MockDriverCopy.failReasons)
                DriverSelectChip(
                  label: r,
                  selected: r == _reason,
                  onTap: () => onReasonPressed(r),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoteAndDate() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _reason == MockDriverCopy.otherReason ? 'Note' : 'Note (optional)',
            style: dText(12, weight: FontWeight.w700),
          ),
          SizedBox(height: 6.h),
          CashierField(
            prefixIcon: Icons.sticky_note_2_outlined,
            hint: 'What happened at the address?',
            initialValue: _note,
            maxLines: 3,
            errorText: _showNoteError
                ? 'Describe the problem so dispatch can help'
                : null,
            onChanged: (v) => setState(() {
              _note = v;
              if (v.trim().isNotEmpty) _showNoteError = false;
            }),
          ),
          SizedBox(height: 16.h),
          Text(
            'Preferred new date (optional)',
            style: dText(12, weight: FontWeight.w700),
          ),
          SizedBox(height: 6.h),
          _buildDateField(),
        ],
      ),
    );
  }

  Widget _buildDateField() {
    final date = _date;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDatePressed,
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 19.sp,
                color: AppColors.grey,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  date == null
                      ? 'Choose a date'
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(date),
                  style: dText(
                    14,
                    color: date == null
                        ? AppColors.greyLight
                        : AppColors.textDark,
                  ),
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 22.sp,
                color: AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Calendar sheet, from tomorrow on. Returns the chosen day.
class _DateSheet extends StatefulWidget {
  const _DateSheet({this.initial});

  final DateTime? initial;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  static final DateTime _first = MockDriver.todayDate.add(
    const Duration(days: 1),
  );
  late DateTime _selected = widget.initial ?? _first;

  @override
  Widget build(BuildContext context) {
    return CashierSheet(
      footer: CashierPrimaryButton(
        label: 'Set date',
        icon: Icons.event_available_outlined,
        onPressed: () => driverBack(_selected),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 6.h),
          Text('Preferred new date', style: dText(20, weight: FontWeight.w800)),
          SizedBox(height: 4.h),
          Text(
            'Dispatch confirms the final date with the customer.',
            style: dText(13, color: AppColors.grey),
          ),
          CalendarDatePicker(
            initialDate: _selected,
            currentDate: MockDriver.todayDate,
            firstDate: _first,
            lastDate: _first.add(const Duration(days: 60)),
            onDateChanged: (d) => _selected = d,
          ),
        ],
      ),
    );
  }
}
