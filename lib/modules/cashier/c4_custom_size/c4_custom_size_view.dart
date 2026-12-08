import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/routes/cashier_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';
import '../widgets/cashier_widgets.dart';

/// Static frames of the custom-size form.
enum C4CustomSizeVariant {
  /// C4_CustomSize — valid 74 × 96 × 12 in, notes filled.
  normal,

  /// C4_CustomSize_WidthError — width 85 → "Max width is 80 in".
  widthError,

  /// C4_CustomSize_NotesRequired — empty notes after submit →
  /// "Manufacturing notes are required".
  notesRequired,
}

/// C4_CustomSize — record a custom mattress exactly as the customer asks.
/// Routes: /cashier/custom-size (+ /width-error, /notes-required).
class C4CustomSizeView extends StatelessWidget {
  const C4CustomSizeView({
    super.key,
    this.variant = C4CustomSizeVariant.normal,
  });

  final C4CustomSizeVariant variant;

  bool get _widthError => variant == C4CustomSizeVariant.widthError;
  bool get _notesError => variant == C4CustomSizeVariant.notesRequired;

  // ------------------------------------------------------------------
  // Actions (empty — for the controller)
  // ------------------------------------------------------------------
  void onBackPressed() {
    // TODO(controller): discard the draft custom item.
    Get.back();
  }

  void onWidthChanged(String value) {
    // TODO(controller): store width; must be 30–80 in.
  }

  void onLengthChanged(String value) {
    // TODO(controller): store length; must be 70–96 in.
  }

  void onThicknessSelected(String inches) {
    // TODO(controller): store thickness (8 / 10 / 12 in).
  }

  void onCutFormatSelected(MockCutFormat format) {
    // TODO(controller): store cut format.
  }

  void onCoreSelected(String core) {
    // TODO(controller): store core type.
  }

  void onFirmnessSelected(String firmness) {
    // TODO(controller): store firmness.
  }

  void onNotesChanged(String value) {
    // TODO(controller): store manufacturing notes (required).
  }

  void onAddCustomItemPressed() {
    // TODO(controller): validate (width/length ranges, notes required),
    // price the item and add it to the cart. Navigation kept for the flow:
    Get.offNamed(CashierRoutes.cart);
  }

  void onCancelPressed() {
    // TODO(controller): discard the draft custom item.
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
                    SizedBox(height: 16.h),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10.w,
                      runSpacing: 6.h,
                      children: [
                        const CashierPageTitle(MockCustomSize.title),
                        const StatusChip(
                          label: MockCustomSize.baseProductChip,
                          fg: AppColors.deepBlue,
                          bg: AppColors.lightBlue,
                          icon: Icons.bed_outlined,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _buildDimensions(),
                    SizedBox(height: 12.h),
                    _buildCutFormat(),
                    SizedBox(height: 12.h),
                    _buildCoreFirmness(),
                    SizedBox(height: 12.h),
                    _buildNotes(),
                    SizedBox(height: 12.h),
                    _buildPrice(),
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

  Widget _cardTitle(IconData icon, String title, {Widget? trailing}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 17.sp, color: AppColors.deepBlue),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildDimensions() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.straighten_rounded, 'Dimensions'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(label: 'Width (in)'),
                    CashierField(
                      prefixIcon: Icons.swap_horiz_rounded,
                      initialValue: _widthError
                          ? MockCustomSize.widthInvalid
                          : MockCustomSize.width,
                      keyboardType: TextInputType.number,
                      onChanged: onWidthChanged,
                      helperText: MockCustomSize.widthHelper,
                      errorText:
                          _widthError ? MockCustomSize.widthError : null,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(label: 'Length (in)'),
                    CashierField(
                      prefixIcon: Icons.swap_vert_rounded,
                      initialValue: MockCustomSize.length,
                      keyboardType: TextInputType.number,
                      onChanged: onLengthChanged,
                      helperText: MockCustomSize.lengthHelper,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          const FieldLabel(label: 'Thickness'),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final t in MockCustomSize.thicknesses)
                OptionChip(
                  label: '$t in',
                  selected: t == MockCustomSize.selectedThickness,
                  onTap: () => onThicknessSelected(t),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCutFormat() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.crop_free_rounded, 'Cut format'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < MockCustomSize.cutFormats.length; i++) ...[
                if (i > 0) SizedBox(width: 8.w),
                Expanded(
                  child: _CutTile(
                    format: MockCustomSize.cutFormats[i].$1,
                    label: MockCustomSize.cutFormats[i].$2,
                    selected: MockCustomSize.cutFormats[i].$1 ==
                        MockCustomSize.selectedCut,
                    onTap: () =>
                        onCutFormatSelected(MockCustomSize.cutFormats[i].$1),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoreFirmness() {
    Widget chips(
      List<String> values,
      String selected,
      ValueChanged<String> onTap,
    ) => Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final v in values)
          OptionChip(
            label: v,
            selected: v == selected,
            onTap: () => onTap(v),
          ),
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.layers_outlined, 'Core & firmness'),
          const FieldLabel(label: 'Core'),
          chips(
            MockCustomSize.cores,
            MockCustomSize.selectedCore,
            onCoreSelected,
          ),
          SizedBox(height: 14.h),
          const FieldLabel(label: 'Firmness'),
          chips(
            MockCustomSize.firmness,
            MockCustomSize.selectedFirmness,
            onFirmnessSelected,
          ),
        ],
      ),
    );
  }

  Widget _buildNotes() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
            Icons.precision_manufacturing_outlined,
            'Manufacturing notes',
            trailing: Text(
              'Required',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: _notesError ? AppColors.danger : AppColors.grey,
              ),
            ),
          ),
          CashierField(
            prefixIcon: Icons.notes_rounded,
            hint: MockCustomSize.notesHint,
            initialValue: _notesError ? null : MockCustomSize.notes,
            maxLines: 4,
            onChanged: onNotesChanged,
            errorText: _notesError ? MockCustomSize.notesError : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPrice() {
    Widget line(String label, String value) => Padding(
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
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorsExtra.panelBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.sell_outlined, size: 16.sp, color: AppColors.grey),
              SizedBox(width: 6.w),
              Text(
                'Live price',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          line(MockCustomSize.baseLabel, MockCustomSize.basePrice),
          line(MockCustomSize.extraLabel, MockCustomSize.extraPrice),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: const Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  MockCustomSize.totalLabel,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                MockCustomSize.totalPrice,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepBlue,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CashierPrimaryButton(
            label: 'Add custom item to cart',
            icon: Icons.add_shopping_cart_rounded,
            onPressed: onAddCustomItemPressed,
          ),
          SizedBox(height: 8.h),
          CashierSecondaryButton(label: 'Cancel', onPressed: onCancelPressed),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cut format tile with a simple line icon.
// ---------------------------------------------------------------------------
class _CutTile extends StatelessWidget {
  const _CutTile({
    required this.format,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MockCutFormat format;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.deepBlue : AppColors.grey;
    final radius = BorderRadius.circular(16.r);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.lightBlue : AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: 104.h),
            padding: EdgeInsets.fromLTRB(8.w, 14.h, 8.w, 10.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? AppColors.primaryBlue : AppColors.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: 48.w,
                  height: 34.w,
                  child: CustomPaint(
                    painter: _CutShapePainter(format: format, color: color),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    height: 1.25,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColors.deepBlue : AppColors.textDark,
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

/// Draws a mattress outline from above: square, chamfered or rounded corners.
class _CutShapePainter extends CustomPainter {
  _CutShapePainter({required this.format, required this.color});

  final MockCutFormat format;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final r = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    switch (format) {
      case MockCutFormat.square:
        canvas.drawRect(r, paint);
      case MockCutFormat.radius:
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(size.height * 0.3)),
          paint,
        );
      case MockCutFormat.chamfer:
        final c = size.height * 0.28;
        final path = Path()
          ..moveTo(r.left + c, r.top)
          ..lineTo(r.right - c, r.top)
          ..lineTo(r.right, r.top + c)
          ..lineTo(r.right, r.bottom - c)
          ..lineTo(r.right - c, r.bottom)
          ..lineTo(r.left + c, r.bottom)
          ..lineTo(r.left, r.bottom - c)
          ..lineTo(r.left, r.top + c)
          ..close();
        canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_CutShapePainter old) =>
      old.format != format || old.color != color;
}
