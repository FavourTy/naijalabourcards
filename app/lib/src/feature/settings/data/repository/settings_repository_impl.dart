import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/config/storage/storage_service.dart';
import 'package:hakito/src/feature/settings/domain/entity/app_settings.dart';
import 'package:hakito/src/feature/settings/domain/repository/i_settings_repository.dart';
import 'package:hakito/src/util/constants/enums.dart';

final settingsRepositoryProvider = Provider<ISettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(storageServiceProvider));
});

class SettingsRepositoryImpl implements ISettingsRepository {
  SettingsRepositoryImpl(this._storage);

  final StorageService _storage;

  @override
  AppSettings load() => AppSettings(
    onboarded: _storage.hasOnboarded(),
    language: AppLanguage.fromCode(_storage.getLanguage()),
    themeMode: ThemeMode.values.firstWhere(
      (m) => m.name == _storage.getThemeMode(),
      orElse: () => ThemeMode.system,
    ),
    wifiOnlyDownloads: _storage.getWifiOnlyDownloads(),
    acceptedNotLegalAdvice: _storage.hasAcceptedNotLegalAdvice(),
  );

  @override
  Future<void> save(AppSettings s) async {
    await _storage.setOnboarded(s.onboarded);
    await _storage.setLanguage(s.language.code);
    await _storage.setThemeMode(s.themeMode.name);
    await _storage.setWifiOnlyDownloads(s.wifiOnlyDownloads);
    await _storage.setAcceptedNotLegalAdvice(s.acceptedNotLegalAdvice);
  }
}
