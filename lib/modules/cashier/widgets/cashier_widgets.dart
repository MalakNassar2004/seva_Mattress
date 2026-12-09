import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';
import '../cashier_mock.dart';

/// Shared building blocks for the CASHIER screens.
/// Pure UI: no state, no logic. Every callback is passed in by the screen.

// ---------------------------------------------------------------------------
// Field (48 px, radius 14, 1 px border, left icon) — controller-less so the
// controller can wire its own TextEditingController / onChanged later.
// Static looks: [errorText] = red border + red text, [warningText] = amber
// border + amber text, otherwise [helperText] in grey.
// [initialValue] lets a static frame show a typed value.
// [maxLines] > 1 = multiline (height grows, icon stays at the top).
// ---------------------------------------------------------------------------
class CashierField extends StatelessWidget {
  const CashierField({
    super.key,
    required this.prefixIcon,
    this.hint,
    this.initialValue,
    this.obscureText = false,
    this.suffix,
    this.suffixText,
    this.keyboardType,
    this.onChanged,
    this.helperText,
    this.warningText,
    this.errorText,
    this.maxLines = 1,
  });

  final IconData prefixIcon;
  final String? hint;
  final String? initialValue;
  final bool obscureText;
  final Widget? suffix;
  final String? suffixText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? helperText;
  final String? warningText;
  final String? errorText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final hasWarning = !hasError && warningText != null;
    final multiline = maxLines > 1;
    final Color tone = hasError
        ? AppColors.danger
        : hasWarning
        ? AppColors.warning
        : AppColors.grey;
    final String? below = errorText ?? warningText ?? helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: 48.h),
          height: multiline ? null : 48.h,
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: multiline ? 12.h : 0,
          ),
          decoration: BoxDecoration(
            color: hasWarning ? const Color(0xFFFFFBF3) : AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: hasError
                  ? AppColors.danger
                  : hasWarning
                  ? AppColorsExtra.warningBorder
                  : AppColors.border,
              width: hasError || hasWarning ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Icon(
                prefixIcon,
                size: 20.sp,
                color: hasError || hasWarning ? tone : AppColors.grey,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextFormField(
                  initialValue: initialValue,
                  obscureText: obscureText,
                  keyboardType: multiline
                      ? TextInputType.multiline
                      : keyboardType,
                  minLines: multiline ? maxLines : 1,
                  maxLines: maxLines,
                  onChanged: onChanged,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: multiline ? 1.4 : null,
                    color: AppColors.textDark,
                    letterSpacing: obscureText ? 2 : 0,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 14.sp,
                      letterSpacing: 0,
                      color: AppColors.greyLight,
                    ),
                  ),
                ),
              ),
              if (suffixText != null)
                Text(
                  suffixText!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: hasError || hasWarning ? tone : AppColors.grey,
                  ),
                ),
              ?suffix,
            ],
          ),
        ),
        if (below != null) ...[
          SizedBox(height: 6.h),
          Row(
            children: [
              if (hasError || hasWarning) ...[
                Icon(
                  hasError
                      ? Icons.error_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 14.sp,
                  color: tone,
                ),
                SizedBox(width: 4.w),
              ],
              Expanded(
                child: Text(
                  below,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: hasError || hasWarning
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: tone,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// PIN dots. [filled] dots are drawn solid. [error] = red dots + one-shot
// shake (pure visual effect, no timer / logic). [disabled] = grey.
// ---------------------------------------------------------------------------
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.error = false,
    this.disabled = false,
  });

  final int length;
  final int filled;
  final bool error;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final Color on = error
        ? AppColors.danger
        : disabled
        ? AppColors.greyLight
        : AppColors.deepBlue;
    final Color ring = error
        ? AppColorsExtra.dangerBorder
        : disabled
        ? AppColors.border
        : AppColors.primaryBlue.withValues(alpha: 0.35);

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(length, (i) {
        final isOn = i < filled;
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 10.w),
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isOn ? on : AppColors.white,
            border: Border.all(color: isOn ? on : ring, width: 1.6),
            boxShadow: isOn && !disabled
                ? [
                    BoxShadow(
                      color: on.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );

    if (!error) return dots;

    // Visual shake for the static "wrong PIN" frame.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (context, t, child) {
        final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: dots,
    );
  }
}

// ---------------------------------------------------------------------------
// Large numeric keypad (keys ≥ 56 px). Bottom-left slot is optional
// (e.g. Face ID). [disabled] dims every key and ignores taps.
// ---------------------------------------------------------------------------
class CashierKeypad extends StatelessWidget {
  const CashierKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.bottomLeft,
    this.disabled = false,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final Widget? bottomLeft;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> children) => Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: 12.w),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );

    Widget digit(String n) => CashierKey(
      disabled: disabled,
      onTap: () => onDigit(n),
      child: Text(
        n,
        style: TextStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
          color: disabled ? AppColors.greyLight : AppColors.textDark,
        ),
      ),
    );

    return Column(
      children: [
        row([digit('1'), digit('2'), digit('3')]),
        row([digit('4'), digit('5'), digit('6')]),
        row([digit('7'), digit('8'), digit('9')]),
        row([
          bottomLeft ?? const SizedBox.shrink(),
          digit('0'),
          CashierKey(
            disabled: disabled,
            filled: false,
            onTap: onBackspace,
            semanticLabel: 'Delete',
            child: Icon(
              Icons.backspace_outlined,
              size: 22.sp,
              color: disabled ? AppColors.greyLight : AppColors.grey,
            ),
          ),
        ]),
      ],
    );
  }
}

/// One keypad key: 60 px high, radius 16, white with soft shadow.
/// [filled] = false draws a borderless, transparent key (backspace).
class CashierKey extends StatelessWidget {
  const CashierKey({
    super.key,
    required this.child,
    required this.onTap,
    this.disabled = false,
    this.filled = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool disabled;
  final bool filled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Semantics(
      button: true,
      label: semanticLabel,
      enabled: !disabled,
      // Shadow lives outside the Material so it never tints the key face.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: filled && !disabled ? AppShadows.small : null,
        ),
        child: Material(
          color: filled
              ? (disabled ? AppColorsExtra.panelGrey : AppColors.white)
              : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: disabled ? null : onTap,
            borderRadius: radius,
            child: Container(
              height: 60.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: filled
                    ? Border.all(color: AppColors.border.withValues(alpha: 0.7))
                    : null,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Face ID key for the bottom-left keypad slot.
class FaceIdKey extends StatelessWidget {
  const FaceIdKey({super.key, required this.onTap, this.disabled = false});

  final VoidCallback onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return CashierKey(
      disabled: disabled,
      filled: false,
      onTap: onTap,
      semanticLabel: 'Face ID',
      child: FaceIdIcon(
        size: 28.w,
        color: disabled ? AppColors.greyLight : AppColors.primaryBlue,
      ),
    );
  }
}

/// Fully rounded status chip (11–12 px bold, optional icon).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.fg,
    required this.bg,
    this.icon,
    this.border,
  });

  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30.r),
        border: border != null ? Border.all(color: border!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.sp, color: fg),
            SizedBox(width: 5.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// OFFLINE BANNER pattern: "You are offline. Sales are saved and will sync."
// ---------------------------------------------------------------------------
class CashierOfflineBanner extends StatelessWidget {
  const CashierOfflineBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColorsExtra.warningBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18.sp, color: AppColors.warning),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColorsExtra.amber,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// RESTRICTED pattern: lock icon + "Hidden by owner" in grey.
// ---------------------------------------------------------------------------
class RestrictedValue extends StatelessWidget {
  const RestrictedValue({super.key, required this.text, this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: (large ? 30 : 22).w,
          height: (large ? 30 : 22).w,
          decoration: BoxDecoration(
            color: AppColorsExtra.panelGrey,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(
            Icons.lock_outline_rounded,
            size: (large ? 16 : 13).sp,
            color: AppColors.grey,
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(
            fontSize: (large ? 15 : 13).sp,
            fontWeight: FontWeight.w600,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }
}

/// Section title (16 Bold) with an optional trailing widget.
class CashierSectionTitle extends StatelessWidget {
  const CashierSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Small blue text link with a ≥44 px touch target.
class CashierTextLink extends StatelessWidget {
  const CashierTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.primaryBlue,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: Size(44.w, 44.h),
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Invoice status chip: Paid = success, Deposit = blue,
/// Pending approval = warning, Refund requested = danger.
class InvoiceStatusChip extends StatelessWidget {
  const InvoiceStatusChip({super.key, required this.status});

  final MockInvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MockInvoiceStatus.paid => const StatusChip(
        label: 'Paid',
        fg: AppColors.success,
        bg: Color(0xFFE7F6EC),
      ),
      MockInvoiceStatus.deposit => const StatusChip(
        label: 'Deposit',
        fg: AppColors.deepBlue,
        bg: AppColors.lightBlue,
      ),
      MockInvoiceStatus.pendingApproval => const StatusChip(
        label: 'Pending approval',
        fg: AppColors.warning,
        bg: Color(0xFFFEF3E2),
        border: AppColorsExtra.warningBorder,
      ),
      MockInvoiceStatus.refundRequested => const StatusChip(
        label: 'Refund requested',
        fg: AppColors.danger,
        bg: Color(0xFFFDECEC),
        border: AppColorsExtra.dangerBorder,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// Search field: search icon left, optional clear, scan button right (44 px).
// [initialValue] lets a static frame show a typed query (e.g. no results).
// ---------------------------------------------------------------------------
class CashierSearchField extends StatelessWidget {
  const CashierSearchField({
    super.key,
    required this.hint,
    this.initialValue,
    this.onChanged,
    this.onClear,
    this.onScan,
  });

  final String hint;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    final hasText = (initialValue ?? '').isNotEmpty;
    return Container(
      height: 52.h,
      padding: EdgeInsets.only(left: 14.w, right: 4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.small,
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 22.sp, color: AppColors.grey),
          SizedBox(width: 10.w),
          Expanded(
            child: TextFormField(
              initialValue: initialValue,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textDark),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 13.5.sp,
                  color: AppColors.greyLight,
                ),
              ),
            ),
          ),
          if (hasText && onClear != null)
            _SquareIconButton(
              icon: Icons.cancel_rounded,
              tooltip: 'Clear search',
              onTap: onClear!,
              plain: true,
            ),
          if (onScan != null)
            _SquareIconButton(
              icon: Icons.qr_code_scanner_rounded,
              tooltip: 'Scan barcode',
              onTap: onScan!,
            ),
        ],
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.plain = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 24.r,
        child: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Center(
            child: Container(
              width: 34.w,
              height: 34.w,
              decoration: plain
                  ? null
                  : BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
              child: Icon(
                icon,
                size: plain ? 20.sp : 19.sp,
                color: plain ? AppColors.greyLight : AppColors.deepBlue,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Horizontal category chips. Active = solid primary blue. Each chip has a
// 44 px tall tap area.
// ---------------------------------------------------------------------------
class CashierChipBar extends StatelessWidget {
  const CashierChipBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: labels.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final active = i == selectedIndex;
          return Semantics(
            button: true,
            selected: active,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(i),
              child: Center(
                child: Container(
                  height: 36.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primaryBlue : AppColors.white,
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(
                      color: active ? AppColors.primaryBlue : AppColors.border,
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.white : AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Availability chip: In stock (success) / Low (warning) / Out (danger).
class StockChip extends StatelessWidget {
  const StockChip({super.key, required this.stock, required this.label});

  final MockStock stock;
  final String label;

  @override
  Widget build(BuildContext context) {
    return switch (stock) {
      MockStock.inStock => StatusChip(
        label: label,
        fg: AppColors.success,
        bg: const Color(0xFFE7F6EC),
        icon: Icons.check_circle_outline_rounded,
      ),
      MockStock.low => StatusChip(
        label: label,
        fg: AppColors.warning,
        bg: const Color(0xFFFEF3E2),
        border: AppColorsExtra.warningBorder,
        icon: Icons.error_outline_rounded,
      ),
      MockStock.out => StatusChip(
        label: label,
        fg: AppColors.danger,
        bg: const Color(0xFFFDECEC),
        border: AppColorsExtra.dangerBorder,
        icon: Icons.remove_circle_outline_rounded,
      ),
    };
  }
}

/// Product thumbnail (no photos yet): soft blue tile with a category icon.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.category, this.size = 64});

  final MockCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      MockCategory.mattress => Icons.bed_outlined,
      MockCategory.pillow => Icons.cloud_outlined,
      MockCategory.protector => Icons.shield_outlined,
      MockCategory.accessory => Icons.category_outlined,
    };
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8F0FD), AppColors.lightBlue],
        ),
        border: Border.all(color: AppColorsExtra.infoBorder),
      ),
      child: Icon(icon, size: (size * 0.45).sp, color: AppColors.deepBlue),
    );
  }
}

/// Small grey size chip ("Queen") — read-only label.
class SizeTag extends StatelessWidget {
  const SizeTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Primary button (56 px, radius 16, #0A5FC4, soft glow, arrow circle).
// [onPressed] null = disabled (grey, no glow). [loading] = spinner + label,
// disabled (no double charge).
// ---------------------------------------------------------------------------
class CashierPrimaryButton extends StatelessWidget {
  const CashierPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.showArrow = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final bg = enabled
        ? AppColors.primaryBlue
        : loading
        ? AppColors.primaryBlue.withValues(alpha: 0.6)
        : const Color(0xFFC9D3E1);
    final radius = BorderRadius.circular(16.r);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: bg,
          borderRadius: radius,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  if (loading) ...[
                    SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(width: 12.w),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 22.sp, color: AppColors.white),
                    SizedBox(width: 10.w),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  if (showArrow && !loading)
                    Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.white.withValues(alpha: 0.2),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 18.sp,
                        color: AppColors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet frame: white, top radius 24, grab handle, optional sticky
// footer. Use inside Get.bottomSheet(isScrollControlled: true) or inside a
// static frame (see CashierSheetOverlay).
// ---------------------------------------------------------------------------
class CashierSheet extends StatelessWidget {
  const CashierSheet({
    super.key,
    required this.child,
    this.footer,
    this.heightFactor,
  });

  final Widget child;
  final Widget? footer;

  /// Fixed height as a share of the screen. When set, [child] fills the
  /// space without an outer scroll view (use for tabbed sheets).
  final double? heightFactor;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fixed = heightFactor != null;
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        height: fixed ? media.size.height * heightFactor! : null,
        constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F101828),
              blurRadius: 30,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 5.h,
              margin: EdgeInsets.only(top: 10.h, bottom: 10.h),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            if (fixed)
              Expanded(child: child)
            else
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                  child: child,
                ),
              ),
            if (footer != null)
              Container(
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  12.h,
                  16.w,
                  12.h + media.padding.bottom,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

/// Static frame of a sheet: [background] screen, dimmed, with [sheet]
/// docked at the bottom. Used for the preview routes of sheet states.
class CashierSheetOverlay extends StatelessWidget {
  const CashierSheetOverlay({
    super.key,
    required this.background,
    required this.sheet,
  });

  final Widget background;
  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: background),
        const Positioned.fill(
          child: ModalBarrier(color: Colors.black45, dismissible: false),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Material(type: MaterialType.transparency, child: sheet),
        ),
      ],
    );
  }
}

/// Grey round close button (44 px touch target) for sheet headers.
class CashierCloseButton extends StatelessWidget {
  const CashierCloseButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Close',
      child: InkResponse(
        onTap: onTap,
        radius: 24.r,
        child: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Center(
            child: Container(
              width: 34.w,
              height: 34.w,
              decoration: const BoxDecoration(
                color: AppColorsExtra.chipGrey,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                size: 18.sp,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable size / option chip (≥44 px tall). [disabled] = greyed and
/// struck through; when also [selected], drawn with a dashed-look danger
/// outline to show the chosen option is unavailable.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });

  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = disabled
        ? AppColors.greyLight
        : selected
        ? AppColors.deepBlue
        : AppColors.textDark;
    final Color bg = disabled
        ? AppColorsExtra.panelGrey
        : selected
        ? AppColors.lightBlue
        : AppColors.white;
    final Color border = disabled && selected
        ? AppColorsExtra.dangerBorder
        : disabled
        ? AppColors.border
        : selected
        ? AppColors.primaryBlue
        : AppColors.border;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      label: disabled ? '$label, not available' : label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(30.r),
            border: Border.all(color: border, width: selected ? 1.6 : 1),
          ),
          // widthFactor 1 = hug the label. (Container.alignment would make
          // the chip stretch to the full Wrap width.)
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: fg,
                decoration: disabled ? TextDecoration.lineThrough : null,
                decorationColor: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quantity stepper (− 1 +) with 44 px buttons.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 24.r,
        child: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Icon(icon, size: 20.sp, color: AppColors.deepBlue),
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColorsExtra.panelGrey,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, 'Decrease quantity', onMinus),
          SizedBox(
            width: 32.w,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          btn(Icons.add_rounded, 'Increase quantity', onPlus),
        ],
      ),
    );
  }
}

/// NEEDS APPROVAL pattern: warning chip "Requires manager approval".
class NeedsApprovalChip extends StatelessWidget {
  const NeedsApprovalChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: label,
      fg: AppColors.warning,
      bg: const Color(0xFFFEF3E2),
      border: AppColorsExtra.warningBorder,
      icon: Icons.admin_panel_settings_outlined,
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar for pushed screens: white back pill (chevron) + context chip
// "Surrey Flagship · Cashier", optional trailing actions.
// ---------------------------------------------------------------------------
class CashierTopBar extends StatelessWidget {
  const CashierTopBar({
    super.key,
    required this.onBack,
    this.backLabel = 'Back',
    this.trailing,
  });

  final VoidCallback onBack;
  final String backLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Back',
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              boxShadow: AppShadows.small,
            ),
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(30.r),
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(30.r),
                child: Container(
                  height: 44.h,
                  padding: EdgeInsets.fromLTRB(8.w, 0, 14.w, 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.r),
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
                        backLabel,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6.w,
                  height: 6.w,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    MockCashier.contextChip,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (trailing != null) ...[const Spacer(), trailing!],
      ],
    );
  }
}

/// Secondary button: white, 1 px border, dark text (≥48 px).
class CashierSecondaryButton extends StatelessWidget {
  const CashierSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 48,
    this.fg = AppColors.textDark,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Material(
      color: AppColors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Container(
          height: height.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18.sp, color: fg),
                SizedBox(width: 8.w),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page title (24–28 ExtraBold).
class CashierPageTitle extends StatelessWidget {
  const CashierPageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 26.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.4,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Destructive confirmation sheet (Clear cart?, Delete held cart?, Sign out?).
// ---------------------------------------------------------------------------
class CashierConfirmSheet extends StatelessWidget {
  const CashierConfirmSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel = 'Cancel',
    this.onCancel,
  });

  final IconData icon;
  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final String cancelLabel;
  final VoidCallback? onCancel;

  /// Opens the sheet over the current screen (navigation only).
  static Future<void> open(CashierConfirmSheet sheet) {
    return Get.bottomSheet<void>(
      sheet,
      isScrollControlled: true,
      barrierColor: Colors.black45,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return CashierSheet(
      child: Column(
        children: [
          SizedBox(height: 6.h),
          Container(
            width: 56.w,
            height: 56.w,
            decoration: const BoxDecoration(
              color: Color(0xFFFDECEC),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26.sp, color: AppColors.danger),
          ),
          SizedBox(height: 14.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5.sp,
              height: 1.4,
              color: AppColors.grey,
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 56.h,
            child: Material(
              color: AppColors.danger,
              borderRadius: radius,
              child: InkWell(
                onTap: onConfirm,
                borderRadius: radius,
                child: Center(
                  child: Text(
                    confirmLabel,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          CashierSecondaryButton(
            label: cancelLabel,
            height: 52,
            onPressed: onCancel ?? Get.back,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Toast (bottom, rounded). [success] = green accent, otherwise dark.
// CashierToast is the static look; showCashierToast shows it for real
// (auto-dismiss handled by GetX).
// ---------------------------------------------------------------------------
class CashierToast extends StatelessWidget {
  const CashierToast({super.key, required this.message, this.success = true});

  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: success ? AppColors.success : AppColorsExtra.toastDark,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33101828),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              success ? Icons.check_rounded : Icons.info_outline_rounded,
              size: 15.sp,
              color: AppColors.white,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showCashierToast(String message, {bool success = true}) {
  Get.showSnackbar(
    GetSnackBar(
      messageText: CashierToast(message: message, success: success),
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 250),
    ),
  );
}

// ---------------------------------------------------------------------------
// Dashed rounded outline (e.g. "+ Add customer" row).
// ---------------------------------------------------------------------------
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.color = AppColors.primaryBlue,
    this.radius = 18,
  });

  final Widget child;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(color: color, radius: radius.r),
      child: child,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}

/// Statement-style totals row: label left, number right-aligned.
class TotalsRow extends StatelessWidget {
  const TotalsRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasis = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasis;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: emphasis ? 2.h : 5.h),
      // The label takes the remaining space; the value keeps its natural
      // width (short amounts never squeeze the label) but is capped at 55%
      // of the row, so a long value wraps instead of overflowing.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: emphasis ? 16.sp : 13.5.sp,
                  fontWeight: emphasis ? FontWeight.w800 : FontWeight.w500,
                  color: emphasis ? AppColors.textDark : AppColors.grey,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.55,
              ),
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: emphasis ? 28.sp : 14.sp,
                  fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
                  color:
                      valueColor ??
                      (emphasis ? AppColors.deepBlue : AppColors.textDark),
                  letterSpacing: emphasis ? -0.6 : 0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// VIP chip (#B45309 on #FEF3C7).
class VipChip extends StatelessWidget {
  const VipChip({super.key});

  @override
  Widget build(BuildContext context) {
    return const StatusChip(
      label: 'VIP',
      fg: AppColorsExtra.amber,
      bg: AppColorsExtra.amberBg,
      icon: Icons.workspace_premium_outlined,
    );
  }
}

/// PAYMENT FOOTER pattern: lock + "PCI-DSS Level 1 Encrypted · Store
/// Terminal #04".
class PaymentFooterNote extends StatelessWidget {
  const PaymentFooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded, size: 13.sp, color: AppColors.grey),
        SizedBox(width: 5.w),
        Flexible(
          child: Text(
            MockCopy.paymentFooter,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.grey,
            ),
          ),
        ),
      ],
    );
  }
}

/// Vertical timeline / status tracker. done = green check, current = blue
/// ring, upcoming = grey hollow dot.
class StepTimeline extends StatelessWidget {
  const StepTimeline({super.key, required this.steps});

  final List<MockTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _StepRow(step: steps[i], isLast: i == steps.length - 1),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast});

  final MockTimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final done = step.state == MockStepState.done;
    final current = step.state == MockStepState.current;
    final Color color = done
        ? AppColors.success
        : current
        ? AppColors.primaryBlue
        : AppColors.greyLight;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24.w,
            child: Column(
              children: [
                Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? AppColors.success
                        : current
                        ? AppColors.lightBlue
                        : AppColors.white,
                    border: Border.all(color: color, width: current ? 2 : 1.4),
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: 14.sp,
                          color: AppColors.white,
                        )
                      : current
                      ? Center(
                          child: Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: 2.h),
                      color: done
                          ? AppColors.success.withValues(alpha: 0.4)
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: done || current
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: done || current
                          ? AppColors.textDark
                          : AppColors.grey,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    step.subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: current ? AppColors.primaryBlue : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Order status chip: Ordered (grey), In production (warning), Ready /
/// Out for delivery (blue), Delivered (success).
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final MockOrderStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MockOrderStatus.ordered => const StatusChip(
        label: 'Ordered',
        fg: AppColors.grey,
        bg: AppColorsExtra.panelGrey,
        border: AppColors.border,
      ),
      MockOrderStatus.inProduction => const StatusChip(
        label: 'In production',
        fg: AppColors.warning,
        bg: Color(0xFFFEF3E2),
        border: AppColorsExtra.warningBorder,
      ),
      MockOrderStatus.ready => const StatusChip(
        label: 'Ready',
        fg: AppColors.deepBlue,
        bg: AppColors.lightBlue,
      ),
      MockOrderStatus.outForDelivery => const StatusChip(
        label: 'Out for delivery',
        fg: AppColors.deepBlue,
        bg: AppColors.lightBlue,
      ),
      MockOrderStatus.delivered => const StatusChip(
        label: 'Delivered',
        fg: AppColors.success,
        bg: Color(0xFFE7F6EC),
      ),
    };
  }
}
