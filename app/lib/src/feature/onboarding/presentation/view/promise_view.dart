import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/onboarding/presentation/widget/onboarding_scaffold.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class PromiseView extends ConsumerStatefulWidget {
  const PromiseView({super.key});

  @override
  ConsumerState<PromiseView> createState() => _PromiseViewState();
}

class _PromiseViewState extends ConsumerState<PromiseView> {
  bool _showError = false;

  void _continue() {
    final accepted = ref.read(settingsControllerProvider).acceptedNotLegalAdvice;
    if (!accepted) {
      setState(() => _showError = true);
      return;
    }
    context.push(AppRoutes.offline);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final accepted = ref.watch(settingsControllerProvider.select((s) => s.acceptedNotLegalAdvice));

    return OnboardingScaffold(
      step: 1,
      title: OnboardingStrings.promiseTitle,
      children: [
        _ListHeading(OnboardingStrings.willHeading, color: c.brand),
        for (final line in OnboardingStrings.will) _Line(mark: '✓', markColor: c.won, text: line),
        SizedBox(height: 22.h),
        _ListHeading(OnboardingStrings.wontHeading, color: c.accent),
        for (final line in OnboardingStrings.wont) _Line(mark: '–', markColor: c.accent, text: line),
      ],
      actions: [
        Semantics(
          checked: accepted,
          child: InkWell(
            onTap: () {
              ref.read(settingsControllerProvider.notifier).acceptNotLegalAdvice(!accepted);
              setState(() => _showError = false);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: accepted ? c.brand : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: accepted ? null : Border.all(color: c.inkMuted, width: 1.5),
                    ),
                    child: accepted ? Icon(Icons.check_rounded, size: 16, color: c.onBrand) : null,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(child: Text(OnboardingStrings.accept, style: AppTypography.sans(size: 15, color: c.ink))),
                ],
              ),
            ),
          ),
        ),
        if (_showError)
          Padding(
            padding: EdgeInsets.only(left: 34.w, bottom: 8.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(OnboardingStrings.acceptError, style: AppTypography.sans(size: 13, color: c.lost)),
            ),
          ),
        SizedBox(height: 8.h),
        HkButton(label: CommonStrings.continueLabel, onPressed: _continue),
      ],
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.only(bottom: 6.h),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.hk.line))),
    child: Text(text, style: AppTypography.serif(size: 17, weight: FontWeight.w400, color: color)),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.mark, required this.markColor, required this.text});

  final String mark;
  final Color markColor;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.hk.line))),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 22.w,
          child: ExcludeSemantics(child: Text(mark, style: AppTypography.serif(size: 17, color: markColor))),
        ),
        Expanded(child: Text(text, style: AppTypography.sans(size: 15, color: context.hk.ink))),
      ],
    ),
  );
}
