import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_settings_group.dart';
import 'package:hakito/src/component/hk_switch.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/model/model.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_colors.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_dimensions.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  static const _grey = Color(0xFF565B6A);
  static const _green = Color(0xFF1E6B45);
  static const _wine = Color(0xFF9B2C4A);

  String _modelStatus(ModelState m) => switch (m.phase) {
    ModelPhase.unavailable => SettingsStrings.explainerUnavailable,
    ModelPhase.notInstalled => SettingsStrings.explainerNotInstalled,
    ModelPhase.downloading => SettingsStrings.explainerDownloading(m.percent),
    ModelPhase.paused => SettingsStrings.explainerPaused,
    ModelPhase.failed => SettingsStrings.explainerFailed,
    ModelPhase.installed => SettingsStrings.explainerInstalled,
  };

  void _about(BuildContext context) => showAboutDialog(
    context: context,
    applicationName: CommonStrings.appName,
    applicationVersion: '0.1.0',
    children: [Text(SettingsStrings.aboutBody)],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hk;
    final s = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final model = ref.watch(modelControllerProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, AppDimensions.tabBarClearance),
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4.w, bottom: 16.h),
              child: Text(SettingsStrings.title, style: AppTypography.serif(size: 31, height: 1.2, color: c.ink)),
            ),
            HkSettingsGroup(
              title: SettingsStrings.reading,
              children: [
                HkSettingsRow(
                  icon: Icons.language_rounded,
                  iconColor: AppColors.indigo,
                  label: SettingsStrings.language,
                  value: s.language.nativeName,
                  onTap: () => context.push(AppRoutes.settingsLanguage),
                ),
                HkSettingsRow(
                  icon: Icons.dark_mode_outlined,
                  iconColor: _grey,
                  label: SettingsStrings.theme,
                  trailing: _ThemePicker(value: s.themeMode, onChanged: controller.setThemeMode),
                ),
                const HkSettingsRow(
                  icon: Icons.text_fields_rounded,
                  iconColor: _grey,
                  label: SettingsStrings.textSize,
                  value: SettingsStrings.textSizeValue,
                ),
              ],
            ),
            SizedBox(height: 22.h),
            HkSettingsGroup(
              title: SettingsStrings.explainer,
              footer: SettingsStrings.explainerFoot,
              children: [
                HkSettingsRow(
                  icon: Icons.memory_rounded,
                  iconColor: AppColors.camwood,
                  label: SettingsStrings.explainerStatus,
                  value: _modelStatus(model),
                  trailing: model.isInstalled
                      ? TextButton(
                          onPressed: ref.read(modelControllerProvider.notifier).remove,
                          child: Text(SettingsStrings.remove, style: AppTypography.sans(size: 15, color: c.lost)),
                        )
                      : null,
                  onTap: model.phase == ModelPhase.unavailable || model.isInstalled
                      ? null
                      : () => context.push(AppRoutes.model),
                ),
                HkSettingsRow(
                  icon: Icons.wifi_rounded,
                  iconColor: _green,
                  label: SettingsStrings.wifiOnly,
                  trailing: HkSwitch(value: s.wifiOnlyDownloads, onChanged: controller.setWifiOnly),
                ),
              ],
            ),
            SizedBox(height: 22.h),
            HkSettingsGroup(
              title: SettingsStrings.yourData,
              footer: SettingsStrings.privacyFoot,
              children: const [
                HkSettingsRow(
                  icon: Icons.lock_outline_rounded,
                  iconColor: _wine,
                  label: SettingsStrings.noAccount,
                ),
              ],
            ),
            SizedBox(height: 22.h),
            HkSettingsGroup(
              title: SettingsStrings.help,
              children: [
                HkSettingsRow(
                  icon: Icons.support_agent_rounded,
                  iconColor: AppColors.indigo,
                  label: SettingsStrings.legalHelp,
                  onTap: () => context.showMessage(SettingsStrings.legalHelpSoon),
                ),
                HkSettingsRow(
                  icon: Icons.menu_book_outlined,
                  iconColor: AppColors.camwood,
                  label: SettingsStrings.howToRead,
                  onTap: () => context.go(AppRoutes.library),
                ),
                HkSettingsRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: _grey,
                  label: SettingsStrings.about,
                  value: 'v0.1',
                  onTap: () => _about(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    const options = [
      (ThemeMode.system, SettingsStrings.themeAuto),
      (ThemeMode.light, SettingsStrings.themeLight),
      (ThemeMode.dark, SettingsStrings.themeDark),
    ];
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(color: c.line.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(9)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (mode, label) in options)
            Semantics(
              selected: mode == value,
              button: true,
              child: GestureDetector(
                onTap: () => onChanged(mode),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: mode == value ? c.background : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.sans(size: 13, weight: mode == value ? FontWeight.w500 : FontWeight.w400, color: c.ink),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
