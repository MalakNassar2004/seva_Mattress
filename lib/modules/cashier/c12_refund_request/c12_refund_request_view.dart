import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../../../app/widgets/owner_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the refund / exchange request.
enum C12RefundVariant {
  /// C12_Refund_Request — pick items, reason, refund/exchange, note.
  request,

  /// C12_Refund_Pending — waiting for James Carter (Manager).
  pending,

  /// C12_Refund_Approved — process on Clover Flex, waiting for provider.
  approved,

  /// C12_Refund_Rejected — danger chip + manager's reason.
  rejected,
}

/// C12_Refund — restricted: the cashier can only *request* a refund,
/// exchange or cancel; a manager approves it and the payment provider
/// must confirm before it is complete.
/// Routes: /cashier/refund-request (+ /pending, /approved, /rejected).
class C12RefundRequestView extends StatelessWidget {
  const C12RefundRequestView({
    super.key,
    this.variant = C12RefundVariant.request,
  });

  final C12RefundVariant variant;

  bool get _isRequest => variant == C12RefundVariant.request;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): discard the unsent request (request frame only).
    Get.back();
  }

  void onLineToggled(MockRefundLine line) {
    // TODO(controller): include / exclude this item from the request.
  }

  void onLineQtyMinus(MockRefundLine line) {
    // TODO(controller): decrease the returned quantity (min 1).
  }

  void onLineQtyPlus(MockRefundLine line) {
    // TODO(controller): increase the returned quantity (max bought).
  }

  void onReasonSelected(String reason) {
    // TODO(controller): store the reason.
  }

  void onTypeChanged(int index) {
    // TODO(controller): refund or exchange.
  }

  void onNoteChanged(String value) {
    // TODO(controller): store the note for the manager.
  }

  void onSendToManagerPressed() {
    // TODO(controller): send the request to the manager; never refunds.
    Get.offNamed(CashierRoutes.refundPending);
  }

  void onBackToInvoicePressed() {
    // TODO(controller): refresh the invoice status.
    Get.back();
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                  children: [
                    CashierTopBar(onBack: onBackPressed),
                    SizedBox(height: 14.h),
                    const CashierPageTitle(MockRefund.title),
                    SizedBox(height: 4.h),
                    Text(
                      MockRefund.context,
                      style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
                    ),
                    SizedBox(height: 16.h),
                    ...switch (variant) {
                      C12RefundVariant.request => _buildRequest(),
                      C12RefundVariant.pending => _buildPending(),
                      C12RefundVariant.approved => _buildApproved(),
                      C12RefundVariant.rejected => _buildRejected(),
                    },
                  ],
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Frame 1: request ----------------
  List<Widget> _buildRequest() => [
    AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Items to return'),
          SizedBox(height: 8.h),
          for (var i = 0; i < MockRefund.lines.length; i++) ...[
            if (i > 0) const Divider(),
            _LineRow(
              line: MockRefund.lines[i],
              onToggle: () => onLineToggled(MockRefund.lines[i]),
              onMinus: () => onLineQtyMinus(MockRefund.lines[i]),
              onPlus: () => onLineQtyPlus(MockRefund.lines[i]),
            ),
          ],
        ],
      ),
    ),
    SizedBox(height: 12.h),
    AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel(label: 'Reason'),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final r in MockRefund.reasons)
                OptionChip(
                  label: r,
                  selected: r == MockRefund.selectedReason,
                  onTap: () => onReasonSelected(r),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          const FieldLabel(label: 'Request type'),
          SegmentedTabs(
            labels: MockRefund.types,
            selectedIndex: MockRefund.selectedType,
            onChanged: onTypeChanged,
            style: SegmentedStyle.soft,
          ),
          SizedBox(height: 16.h),
          const FieldLabel(label: 'Note'),
          CashierField(
            prefixIcon: Icons.notes_rounded,
            hint: MockRefund.noteHint,
            initialValue: MockRefund.note,
            maxLines: 3,
            onChanged: onNoteChanged,
          ),
        ],
      ),
    ),
    SizedBox(height: 12.h),
    _summaryCard(),
  ];

  // ---------------- Frame 2: pending ----------------
  List<Widget> _buildPending() => [
    _statusCard(
      chip: const StatusChip(
        label: MockRefund.pendingChip,
        fg: AppColors.warning,
        bg: Color(0xFFFEF3E2),
        border: AppColorsExtra.warningBorder,
        icon: Icons.hourglass_top_rounded,
      ),
      lines: const [MockRefund.sentTo, MockRefund.sentAt],
    ),
    SizedBox(height: 12.h),
    _summaryCard(),
    SizedBox(height: 12.h),
    _timelineCard(MockRefund.pendingSteps),
  ];

  // ---------------- Frame 3: approved ----------------
  List<Widget> _buildApproved() => [
    _statusCard(
      chip: const StatusChip(
        label: MockRefund.approvedChip,
        fg: AppColors.success,
        bg: Color(0xFFE7F6EC),
        icon: Icons.verified_outlined,
      ),
      lines: const [MockRefund.summaryReason],
    ),
    SizedBox(height: 12.h),
    _timelineCard(MockRefund.approvedSteps),
    SizedBox(height: 12.h),
    Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.infoBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorsExtra.infoBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 18.w,
            height: 18.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColors.primaryBlue,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              MockRefund.notCompleteNote,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: AppColors.deepBlue,
              ),
            ),
          ),
        ],
      ),
    ),
    SizedBox(height: 12.h),
    _summaryCard(),
  ];

  // ---------------- Frame 4: rejected ----------------
  List<Widget> _buildRejected() => [
    _statusCard(
      chip: const StatusChip(
        label: MockRefund.rejectedChip,
        fg: AppColors.danger,
        bg: Color(0xFFFDECEC),
        border: AppColorsExtra.dangerBorder,
        icon: Icons.block_rounded,
      ),
      lines: const [MockRefund.rejectedAt],
      quote: MockRefund.rejectedReason,
    ),
    SizedBox(height: 12.h),
    _summaryCard(),
  ];

  // ---------------- Pieces ----------------
  Widget _statusCard({
    required Widget chip,
    required List<String> lines,
    String? quote,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          chip,
          SizedBox(height: 10.h),
          for (final l in lines)
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Text(
                l,
                style: TextStyle(fontSize: 13.sp, color: AppColors.textDark),
              ),
            ),
          if (quote != null) ...[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(12.r),
                border: Border(
                  left: BorderSide(color: AppColors.danger, width: 3.w),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Manager's reason",
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    quote,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.4,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorsExtra.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Request summary',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.grey,
            ),
          ),
          SizedBox(height: 6.h),
          const TotalsRow(label: 'Item', value: MockRefund.summaryItem),
          const TotalsRow(label: 'Type', value: MockRefund.summaryReason),
          const TotalsRow(
            label: 'Refund amount',
            value: MockRefund.refundAmount,
            valueColor: AppColors.deepBlue,
          ),
          Text(
            MockRefund.refundAmountNote,
            style: TextStyle(fontSize: 11.sp, color: AppColors.greyLight),
          ),
        ],
      ),
    );
  }

  Widget _timelineCard(List<MockTimelineStep> steps) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashierSectionTitle('Status'),
          SizedBox(height: 14.h),
          StepTimeline(steps: steps),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: _isRequest
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 13.sp,
                      color: AppColors.grey,
                    ),
                    SizedBox(width: 5.w),
                    Flexible(
                      child: Text(
                        MockRefund.caption,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                CashierPrimaryButton(
                  label: MockRefund.sendLabel,
                  icon: Icons.send_outlined,
                  onPressed: onSendToManagerPressed,
                ),
              ],
            )
          : CashierPrimaryButton(
              label: 'Back to invoice',
              icon: Icons.receipt_long_outlined,
              showArrow: false,
              onPressed: onBackToInvoicePressed,
            ),
    );
  }
}

/// Item row: checkbox, name, detail, price, quantity stepper when selected.
class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.onToggle,
    required this.onMinus,
    required this.onPlus,
  });

  final MockRefundLine line;
  final VoidCallback onToggle;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        children: [
          Semantics(
            checked: line.selected,
            label: line.name,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(12.r),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 44.h),
                child: Row(
                  children: [
                    Container(
                      width: 24.w,
                      height: 24.w,
                      decoration: BoxDecoration(
                        color: line.selected
                            ? AppColors.primaryBlue
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(7.r),
                        border: Border.all(
                          color: line.selected
                              ? AppColors.primaryBlue
                              : AppColors.greyLight,
                          width: 1.6,
                        ),
                      ),
                      child: line.selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 16.sp,
                              color: AppColors.white,
                            )
                          : null,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.name,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            line.detail,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      line.price,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (line.selected) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                SizedBox(width: 36.w),
                Expanded(
                  child: Text(
                    'Quantity to return',
                    style: TextStyle(fontSize: 12.sp, color: AppColors.grey),
                  ),
                ),
                QtyStepper(
                  value: line.quantity,
                  onMinus: onMinus,
                  onPlus: onPlus,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
