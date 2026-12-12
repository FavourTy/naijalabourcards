import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkSettingsGroup extends StatelessWidget {
  const HkSettingsGroup({super.key, this.title, required this.children, this.footer});

  final String? title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 7.h),
            child: Text(title!, style: AppTypography.sans(size: 13, color: c.inkMuted)),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: c.surfaceMuted,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++)
                  _Divided(showLine: i < children.length - 1, child: children[i]),
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 7.h, 16.w, 0),
            child: Text(footer!, style: AppTypography.sans(size: 12, color: c.inkMuted, height: 1.4)),
          ),
      ],
    );
  }
}

class _Divided extends StatelessWidget {
  const _Divided({required this.showLine, required this.child});

  final bool showLine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!showLine) return child;
    return Stack(
      children: [
        child,
        Positioned(
          left: 53,
          right: 0,
          bottom: 0,
          child: Container(height: 0.5, color: context.hk.line),
        ),
      ],
    );
  }
}

class HkSettingsRow extends StatelessWidget {
  const HkSettingsRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.trailing,
    this.value,
    this.onTap,
    this.labelColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 14),
          child: Row(
            children: [
              Container(
                width: 29,
                height: 29,
                decoration: BoxDecoration(color: iconColor, borderRadius: BorderRadius.circular(7)),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label, style: AppTypography.sans(size: 16, color: labelColor ?? c.ink)),
              ),
              if (value != null)
                Text(value!, style: AppTypography.sans(size: 15, color: c.inkMuted)),
              if (trailing != null) trailing!,
              if (onTap != null && trailing == null) ...[
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 20, color: c.inkMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
