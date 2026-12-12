import 'package:flutter/material.dart' show ThemeMode;

import 'package:hakito/src/util/constants/enums.dart';

class AppSettings {
  const AppSettings({
    this.onboarded = false,
    this.language = AppLanguage.en,
    this.themeMode = ThemeMode.system,
    this.wifiOnlyDownloads = true,
    this.acceptedNotLegalAdvice = false,
  });

  final bool onboarded;
  final AppLanguage language;
  final ThemeMode themeMode;
  final bool wifiOnlyDownloads;
  final bool acceptedNotLegalAdvice;

  AppSettings copyWith({
    bool? onboarded,
    AppLanguage? language,
    ThemeMode? themeMode,
    bool? wifiOnlyDownloads,
    bool? acceptedNotLegalAdvice,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    wifiOnlyDownloads: wifiOnlyDownloads ?? this.wifiOnlyDownloads,
    acceptedNotLegalAdvice: acceptedNotLegalAdvice ?? this.acceptedNotLegalAdvice,
  );
}
