import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_dimensions.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

enum HkButtonKind { primary, outline, text }

class HkButton extends StatelessWidget {
  const HkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = HkButtonKind.primary,
    this.color,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final HkButtonKind kind;

  final Color? color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final radius = BorderRadius.circular(AppDimensions.radiusButton.r);
    final height = (kind == HkButtonKind.primary ? AppDimensions.buttonHeight : 48.0).h;
    final textColor = switch (kind) {
      HkButtonKind.primary => c.onBrand,
      _ => color ?? c.brand,
    };
    final child = Text(
      label,
      style: AppTypography.sans(size: 16, weight: FontWeight.w500, color: textColor),
      textAlign: TextAlign.center,
    );
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(expand ? double.infinity : 0, height)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16.w)),
      overlayColor: WidgetStatePropertyAll(c.brand.withValues(alpha: 0.08)),
    );
    return switch (kind) {
      HkButtonKind.primary => FilledButton(
        onPressed: onPressed,
        style: style.copyWith(backgroundColor: WidgetStatePropertyAll(c.brand)),
        child: child,
      ),
      HkButtonKind.outline => OutlinedButton(
        onPressed: onPressed,
        style: style.copyWith(side: WidgetStatePropertyAll(BorderSide(color: c.line))),
        child: child,
      ),
      HkButtonKind.text => TextButton(onPressed: onPressed, style: style, child: child),
    };
  }
}
