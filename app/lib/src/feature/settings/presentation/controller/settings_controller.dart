import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/feature/settings/data/repository/settings_repository_impl.dart';
import 'package:hakito/src/feature/settings/domain/entity/app_settings.dart';
import 'package:hakito/src/util/constants/enums.dart';

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsRepositoryProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setLanguage(AppLanguage language) => _update(state.copyWith(language: language));
  Future<void> setThemeMode(ThemeMode mode) => _update(state.copyWith(themeMode: mode));
  Future<void> setWifiOnly(bool value) => _update(state.copyWith(wifiOnlyDownloads: value));
  Future<void> acceptNotLegalAdvice(bool value) =>
      _update(state.copyWith(acceptedNotLegalAdvice: value));
  Future<void> completeOnboarding() => _update(state.copyWith(onboarded: true));
}
