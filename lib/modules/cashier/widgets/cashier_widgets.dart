import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_colors_extra.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/app_widgets.dart';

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
