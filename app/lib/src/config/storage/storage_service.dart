import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage_keys.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
    'storageServiceProvider must be overridden in ProviderScope',
  );
});

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async =>
      StorageService(await SharedPreferences.getInstance());

  bool hasOnboarded() => _prefs.getBool(StorageKeys.onboarded) ?? false;
  Future<void> setOnboarded(bool value) =>
      _prefs.setBool(StorageKeys.onboarded, value);

  String? getLanguage() => _prefs.getString(StorageKeys.language);
  Future<void> setLanguage(String code) =>
      _prefs.setString(StorageKeys.language, code);

  String? getThemeMode() => _prefs.getString(StorageKeys.themeMode);
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(StorageKeys.themeMode, mode);

  bool getWifiOnlyDownloads() =>
      _prefs.getBool(StorageKeys.wifiOnlyDownloads) ?? true;
  Future<void> setWifiOnlyDownloads(bool value) =>
      _prefs.setBool(StorageKeys.wifiOnlyDownloads, value);

  bool hasAcceptedNotLegalAdvice() =>
      _prefs.getBool(StorageKeys.acceptedNotLegalAdvice) ?? false;
  Future<void> setAcceptedNotLegalAdvice(bool value) =>
      _prefs.setBool(StorageKeys.acceptedNotLegalAdvice, value);

  bool isExplainerInstalled() => _prefs.getBool(StorageKeys.explainerInstalled) ?? false;
  Future<void> setExplainerInstalled(bool value) =>
      _prefs.setBool(StorageKeys.explainerInstalled, value);
}
