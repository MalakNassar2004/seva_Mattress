import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
// Pass [errorText] to show the static inline-validation look.
// ---------------------------------------------------------------------------
class CashierField extends StatelessWidget {
  const CashierField({
    super.key,
    required this.prefixIcon,
    this.hint,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.onChanged,
    this.errorText,
  });

  final IconData prefixIcon;
  final String? hint;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: hasError ? AppColors.danger : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                prefixIcon,
                size: 20.sp,
                color: hasError ? AppColors.danger : AppColors.grey,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  onChanged: onChanged,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textDark,
                    letterSpacing: obscureText ? 2 : 0,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 14.sp,
                      letterSpacing: 0,
                      color: AppColors.greyLight,
                    ),
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
        if (hasError) ...[
          SizedBox(height: 6.h),
          Text(
            errorText!,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.danger,
            ),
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
              boxShadow: filled && !disabled ? AppShadows.small : null,
            ),
            child: child,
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
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              color: fg,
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
