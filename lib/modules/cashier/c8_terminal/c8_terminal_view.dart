import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the card terminal status screen.
enum C8TerminalVariant {
  /// C8_Terminal_Waiting — "Present card on the Clover Flex", pulsing.
  waiting,

  /// C8_Terminal_Approved — green check, reference, amount → C9.
  approved,

  /// C8_Terminal_Declined — "Card declined · Insufficient funds".
  declined,

  /// C8_Terminal_ConnectionLost — "Do not charge again…", Check status.
  connectionLost,
}

/// C8_Terminal — full-screen sheet while the Clover Flex takes the card.
/// The payment is never shown as complete before it is confirmed, and
/// there is no "Try again" when the connection is lost (no double charge).
/// Routes: /cashier/terminal (+ /approved, /declined, /connection-lost).
class C8TerminalView extends StatelessWidget {
  const C8TerminalView({super.key, this.variant = C8TerminalVariant.waiting});

  final C8TerminalVariant variant;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onCancelPressed() {
    // TODO(controller): cancel the pending request on the Clover Flex,
    // then return to Checkout (C7).
    Get.back();
  }

  void onContinuePressed() {
    // TODO(controller): the spec auto-continues after approval; the
    // controller can trigger this. Clears the payment screens from the
    // back stack so the sale can't be charged again.
    Get.offAllNamed(CashierRoutes.saleComplete);
  }

  void onTryAgainPressed() {
    // TODO(controller): send a new payment request to the Clover Flex.
    Get.offNamed(CashierRoutes.terminal);
  }

  void onUseAnotherMethodPressed() {
    // TODO(controller): clear the declined attempt; back to Checkout (C7).
    Get.back();
  }

  void onCheckStatusPressed() {
    // TODO(controller): query the payment provider for the transaction
    // status; show Approved or Declined from the real result.
    Get.offNamed(CashierRoutes.terminal);
  }

  /// System back: never leaves silently mid-payment.
  void _onSystemBack() {
    switch (variant) {
      case C8TerminalVariant.waiting:
        onCancelPressed();
      case C8TerminalVariant.declined:
        onUseAnotherMethodPressed();
      case C8TerminalVariant.approved:
      case C8TerminalVariant.connectionLost:
        break; // must continue / check status first
    }
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onSystemBack();
      },
      // Light status-bar icons over the dark strip above the sheet.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF1E2433),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(height: 10.h),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24.r),
                    ),
                    child: SoftBackground(
                      child: SafeArea(
                        top: false,
                        child: Column(
                          children: [
                            _buildHeader(),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: _buildBody(),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                8.h,
                                16.w,
                                12.h,
                              ),
                              child: _buildActions(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 40.w,
          height: 5.h,
          margin: EdgeInsets.only(top: 10.h, bottom: 14.h),
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        Text(
          MockTerminal.title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        SizedBox(height: 6.h),
        StatusChip(
          label: MockTerminal.deviceChip,
          fg: AppColors.grey,
          bg: AppColorsExtra.panelGrey,
          border: AppColors.border,
          icon: Icons.point_of_sale_outlined,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return switch (variant) {
      C8TerminalVariant.waiting => _state(
        visual: const _PulseRings(child: _CardReaderIllustration()),
        title: MockTerminal.waitingTitle,
        sub: MockTerminal.waitingSub,
      ),
      C8TerminalVariant.approved => _state(
        visual: _statusIcon(
          Icons.check_rounded,
          AppColors.success,
          const Color(0xFFE7F6EC),
        ),
        title: MockTerminal.approvedTitle,
        titleColor: AppColors.success,
        extra: _referenceCard(),
      ),
      C8TerminalVariant.declined => _state(
        visual: _statusIcon(
          Icons.close_rounded,
          AppColors.danger,
          const Color(0xFFFDECEC),
        ),
        title: MockTerminal.declinedTitle,
        titleColor: AppColors.danger,
        extra: Padding(
          padding: EdgeInsets.only(top: 10.h),
          child: StatusChip(
            label: MockTerminal.declinedReason,
            fg: AppColors.danger,
            bg: const Color(0xFFFDECEC),
            border: AppColorsExtra.dangerBorder,
            icon: Icons.error_outline_rounded,
          ),
        ),
      ),
      C8TerminalVariant.connectionLost => _state(
        visual: _statusIcon(
          Icons.wifi_off_rounded,
          AppColors.warning,
          const Color(0xFFFEF3E2),
        ),
        title: MockTerminal.lostTitle,
        titleColor: AppColors.warning,
        extra: _lostWarning(),
      ),
    };
  }

  Widget _state({
    required Widget visual,
    required String title,
    Color titleColor = AppColors.textDark,
    String? sub,
    Widget? extra,
  }) {
    return Column(
      children: [
        SizedBox(height: 36.h),
        SizedBox(
          height: 190.w,
          child: Center(child: visual),
        ),
        SizedBox(height: 22.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        if (sub != null) ...[
          SizedBox(height: 6.h),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5.sp, color: AppColors.grey),
          ),
        ],
        SizedBox(height: 18.h),
        Text(
          'Amount',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.grey,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          MockTerminal.amount,
          style: TextStyle(
            fontSize: 32.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.deepBlue,
            letterSpacing: -0.8,
          ),
        ),
        ?extra,
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _statusIcon(IconData icon, Color fg, Color bg) {
    return Container(
      width: 120.w,
      height: 120.w,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 8),
      ),
      child: Icon(icon, size: 56.sp, color: fg),
    );
  }

  Widget _referenceCard() {
    Widget row(String label, String value) => Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13.sp, color: AppColors.grey),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: AppCard(
        child: Column(
          children: [
            row('Reference', MockTerminal.reference),
            row('Card', MockTerminal.approvedCard),
          ],
        ),
      ),
    );
  }

  Widget _lostWarning() {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3E2),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColorsExtra.warningBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 20.sp,
                  color: AppColors.warning,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    MockTerminal.lostWarning,
                    style: TextStyle(
                      fontSize: 14.sp,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Padding(
              padding: EdgeInsets.only(left: 28.w),
              child: Text(
                MockTerminal.lostSub,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.4,
                  color: AppColors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return switch (variant) {
      C8TerminalVariant.waiting => CashierTextLink(
        label: 'Cancel',
        color: AppColors.danger,
        onTap: onCancelPressed,
      ),
      C8TerminalVariant.approved => CashierPrimaryButton(
        label: 'Continue',
        icon: Icons.receipt_long_outlined,
        onPressed: onContinuePressed,
      ),
      C8TerminalVariant.declined => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CashierPrimaryButton(
            label: 'Try again',
            icon: Icons.refresh_rounded,
            onPressed: onTryAgainPressed,
          ),
          SizedBox(height: 8.h),
          CashierSecondaryButton(
            label: 'Use another method',
            icon: Icons.swap_horiz_rounded,
            onPressed: onUseAnotherMethodPressed,
          ),
        ],
      ),
      // No "Try again" here on purpose — avoids a double charge.
      C8TerminalVariant.connectionLost => CashierPrimaryButton(
        label: 'Check status',
        icon: Icons.manage_search_rounded,
        onPressed: onCheckStatusPressed,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// Visual pieces (pure animation, no logic)
// ---------------------------------------------------------------------------

/// Soft rings that expand around [child] to show the reader is waiting.
class _PulseRings extends StatefulWidget {
  const _PulseRings({required this.child});

  final Widget child;

  @override
  State<_PulseRings> createState() => _PulseRingsState();
}

class _PulseRingsState extends State<_PulseRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            for (final offset in const [0.0, 0.5])
              Builder(
                builder: (_) {
                  final t = (_anim.value + offset) % 1;
                  return Opacity(
                    opacity: (1 - t) * 0.6,
                    child: Container(
                      width: (110 + 80 * t).w,
                      height: (110 + 80 * t).w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryBlue,
                          width: 2,
                        ),
                      ),
                    ),
                  );
                },
              ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

/// Simple line drawing of a handheld card reader with a card on top.
class _CardReaderIllustration extends StatelessWidget {
  const _CardReaderIllustration();

  @override
  Widget build(BuildContext context) {
    // Depend on the screen size so this const widget rebuilds once the
    // real size is known (ScreenUtil's .w is 0 on the very first frame).
    MediaQuery.sizeOf(context);
    return Container(
      width: 110.w,
      height: 110.w,
      decoration: const BoxDecoration(
        color: AppColors.lightBlue,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SizedBox(
          width: 52.w,
          height: 72.w,
          child: CustomPaint(painter: _ReaderPainter()),
        ),
      ),
    );
  }
}

class _ReaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = AppColors.deepBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = AppColors.white;

    // Card sticking out of the top.
    final card = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, 0, w * 0.64, h * 0.34),
      const Radius.circular(3),
    );
    canvas.drawRRect(card, fill);
    canvas.drawRRect(card, stroke);
    canvas.drawLine(
      Offset(w * 0.18, h * 0.1),
      Offset(w * 0.82, h * 0.1),
      stroke,
    );

    // Reader body.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h * 0.2, w, h * 0.8),
      const Radius.circular(8),
    );
    canvas.drawRRect(body, fill);
    canvas.drawRRect(body, stroke);

    // Screen.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.3, w * 0.68, h * 0.26),
        const Radius.circular(3),
      ),
      stroke,
    );

    // Keypad dots.
    final dot = Paint()..color = AppColors.deepBlue;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        canvas.drawCircle(
          Offset(w * (0.28 + c * 0.22), h * (0.68 + r * 0.1)),
          2,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ReaderPainter oldDelegate) => false;
}
