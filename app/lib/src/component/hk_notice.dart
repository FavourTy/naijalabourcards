import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

enum HkNoticeKind { info, warning, error }

class HkNotice extends StatelessWidget {
  const HkNotice({super.key, required this.message, this.title, this.kind = HkNoticeKind.info});

  final String? title;
  final String message;
  final HkNoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final (bg, fg) = switch (kind) {
      HkNoticeKind.info => (c.brandTint, c.brand),
      HkNoticeKind.warning => (c.warningBg, c.warningInk),
      HkNoticeKind.error => (c.errorBg, c.lost),
    };
    return Semantics(
      liveRegion: kind != HkNoticeKind.info,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!, style: AppTypography.sans(size: 14, weight: FontWeight.w500, color: fg)),
              SizedBox(height: 3.h),
            ],
            Text(message, style: AppTypography.sans(size: 13, color: fg, height: 1.45)),
          ],
        ),
      ),
    );
  }
}
