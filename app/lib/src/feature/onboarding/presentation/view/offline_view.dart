import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_switch.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/onboarding/presentation/widget/onboarding_scaffold.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class OfflineView extends ConsumerWidget {
  const OfflineView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hk;
    final wifiOnly = ref.watch(settingsControllerProvider.select((s) => s.wifiOnlyDownloads));
    final settings = ref.read(settingsControllerProvider.notifier);

    return OnboardingScaffold(
      step: 2,
      title: OnboardingStrings.offlineTitle,
      subtitle: OnboardingStrings.offlineBody,
      children: [
        _Part(
          number: '1',
          numberColor: c.brand,
          title: OnboardingStrings.libraryPart,
          tag: OnboardingStrings.libraryPartTag,
          tagColor: c.won,
          body: OnboardingStrings.libraryPartBody,
        ),
        _Part(
          number: '2',
          numberColor: c.accent,
          title: OnboardingStrings.explainerPart,
          tag: OnboardingStrings.explainerPartTag,
          tagColor: c.inkMuted,
          body: OnboardingStrings.explainerPartBody,
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
          child: Row(
            children: [
              Expanded(child: Text(OnboardingStrings.wifiOnly, style: AppTypography.sans(size: 15, color: c.ink))),
              HkSwitch(value: wifiOnly, onChanged: settings.setWifiOnly),
            ],
          ),
        ),
      ],
      actions: [
        HkButton(
          label: OnboardingStrings.startReading,
          onPressed: () async {
            await settings.completeOnboarding();
            if (context.mounted) context.go(AppRoutes.library);
          },
        ),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.number,
    required this.numberColor,
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.body,
  });

  final String number;
  final Color numberColor;
  final String title;
  final String tag;
  final Color tagColor;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44.w,
            child: Text(number, style: AppTypography.serif(size: 34, height: 1, weight: FontWeight.w400, color: numberColor)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(TextSpan(
                  text: title,
                  style: AppTypography.sans(size: 16, weight: FontWeight.w500, color: c.ink),
                  children: [TextSpan(text: '  ·  $tag', style: AppTypography.sans(size: 13, color: tagColor))],
                )),
                SizedBox(height: 4.h),
                Text(body, style: AppTypography.sans(size: 14, color: c.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
