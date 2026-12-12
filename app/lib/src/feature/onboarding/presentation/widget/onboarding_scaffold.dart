import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/component/hk_step_dots.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.title,
    this.subtitle,
    required this.children,
    required this.actions,
    this.showSteps = true,
  });

  final int step;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;
  final bool showSteps;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 16.h),
                children: [
                  if (showSteps) HkStepDots(step: step),
                  SizedBox(height: 28.h),
                  Text(title, style: AppTypography.serif(size: 34, height: 1.18, color: c.ink)),
                  if (subtitle != null) ...[
                    SizedBox(height: 12.h),
                    Text(subtitle!, style: AppTypography.sans(size: 15, color: c.inkMuted)),
                  ],
                  SizedBox(height: 24.h),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 4.h, 24.w, 16.h),
              child: Column(mainAxisSize: MainAxisSize.min, children: actions),
            ),
          ],
        ),
      ),
    );
  }
}
