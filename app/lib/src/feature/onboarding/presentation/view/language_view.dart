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
import 'package:hakito/src/util/constants/enums.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class LanguageView extends ConsumerWidget {
  const LanguageView({super.key, this.fromSettings = false});

  final bool fromSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hk;
    final selected = ref.watch(settingsControllerProvider.select((s) => s.language));
    final controller = ref.read(settingsControllerProvider.notifier);

    return OnboardingScaffold(
      step: 0,
      showSteps: !fromSettings,
      title: OnboardingStrings.languageTitle,
      subtitle: OnboardingStrings.languageBody,
      children: [
        Semantics(
          container: true,
          label: SettingsStrings.language,
          child: Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
            child: Column(
              children: [
                for (final lang in AppLanguage.values)
                  _LanguageRow(
                    language: lang,
                    selected: lang == selected,
                    onTap: () => controller.setLanguage(lang),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 18.h),
        Text(OnboardingStrings.languageNote, style: AppTypography.sans(size: 13, color: c.inkMuted)),
      ],
      actions: [
        HkButton(
          label: fromSettings ? CommonStrings.done : CommonStrings.continueLabel,
          onPressed: () => fromSettings ? context.pop() : context.push(AppRoutes.promise),
        ),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.language, required this.selected, required this.onTap});

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? c.brand : c.inkMuted, width: selected ? 2 : 1.5),
                ),
                alignment: Alignment.center,
                child: selected
                    ? Container(width: 10, height: 10, decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle))
                    : null,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  language.nativeName,
                  style: AppTypography.sans(size: 17, weight: selected ? FontWeight.w500 : FontWeight.w400, color: c.ink),
                ),
              ),
              Text(language.greeting, style: AppTypography.serif(size: 15, weight: FontWeight.w400, color: c.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
