import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:hakito/src/util/colors/app_colors.dart';
import 'package:hakito/src/util/colors/app_typography.dart';

abstract class AppTheme {
  static ThemeData get lightTheme => _build(Brightness.light, HkColors.light);
  static ThemeData get darkTheme => _build(Brightness.dark, HkColors.dark);

  static ThemeData _build(Brightness brightness, HkColors c) {
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: AppTypography.sansFamily,
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.indigo,
      brightness: brightness,
    ).copyWith(
      primary: c.brand,
      onPrimary: c.onBrand,
      secondary: c.accent,
      onSecondary: c.onAccent,
      surface: c.background,
      onSurface: c.ink,
      error: c.lost,
      outline: c.line,
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: AppTypography.sans(size: 14, color: c.background),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: c.brand),
      extensions: [c],
    );
  }
}
