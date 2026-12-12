import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkEmptyState extends StatelessWidget {
  const HkEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: c.brand, size: 22),
          ),
          SizedBox(height: 14.h),
          Text(title, style: AppTypography.serif(size: 19, color: c.ink)),
          SizedBox(height: 6.h),
          Text(body, style: AppTypography.sans(size: 14, color: c.inkMuted)),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            HkButton(label: actionLabel!, onPressed: onAction, kind: HkButtonKind.outline, expand: false),
          ],
        ],
      ),
    );
  }
}
