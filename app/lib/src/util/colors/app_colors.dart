import 'package:flutter/material.dart';

abstract class AppColors {
  static const indigo = Color(0xFF2A2F80);
  static const periwinkle = Color(0xFFA3ABFF);
  static const camwood = Color(0xFFA23B22);
  static const camwoodLight = Color(0xFFF08A6A);
  static const cloth = Color(0xFFF7F4EE);
  static const night = Color(0xFF12131F);
}

@immutable
class HkColors extends ThemeExtension<HkColors> {
  const HkColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.onBrand,
    required this.brandTint,
    required this.accent,
    required this.onAccent,
    required this.line,
    required this.won,
    required this.partly,
    required this.lost,
    required this.notDecided,
    required this.warningBg,
    required this.warningInk,
    required this.errorBg,
    required this.sealRing,
    required this.sealDots,
    required this.sealCore,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkMuted;
  final Color brand;
  final Color onBrand;
  final Color brandTint;
  final Color accent;
  final Color onAccent;
  final Color line;
  final Color won;
  final Color partly;
  final Color lost;
  final Color notDecided;
  final Color warningBg;
  final Color warningInk;
  final Color errorBg;
  final Color sealRing;
  final Color sealDots;
  final Color sealCore;

  static const light = HkColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF4F2EE),
    ink: Color(0xFF1B1A2E),
    inkMuted: Color(0xFF55536B),
    brand: AppColors.indigo,
    onBrand: Color(0xFFFFFFFF),
    brandTint: Color(0x1A2A2F80),
    accent: AppColors.camwood,
    onAccent: Color(0xFFFFFFFF),
    line: Color(0xFFDDD7CA),
    won: Color(0xFF1E6B45),
    partly: Color(0xFF7A5200),
    lost: Color(0xFF9B2C4A),
    notDecided: Color(0xFF565B6A),
    warningBg: Color(0xFFFBF1DD),
    warningInk: Color(0xFF7A5200),
    errorBg: Color(0xFFF8E6EB),
    sealRing: AppColors.indigo,
    sealDots: AppColors.cloth,
    sealCore: AppColors.camwoodLight,
  );

  static const dark = HkColors(
    background: AppColors.night,
    surface: Color(0xFF1C1E2E),
    surfaceMuted: Color(0xFF1C1E2E),
    ink: Color(0xFFECEAF4),
    inkMuted: Color(0xFFA9A7BF),
    brand: AppColors.periwinkle,
    onBrand: AppColors.night,
    brandTint: Color(0x29A3ABFF),
    accent: AppColors.camwoodLight,
    onAccent: AppColors.night,
    line: Color(0xFF33354A),
    won: Color(0xFF6FD39C),
    partly: Color(0xFFF2C063),
    lost: Color(0xFFFF8FA8),
    notDecided: Color(0xFFB4B8C6),
    warningBg: Color(0xFF33290F),
    warningInk: Color(0xFFF2C063),
    errorBg: Color(0xFF3A1E28),
    sealRing: AppColors.periwinkle,
    sealDots: AppColors.night,
    sealCore: AppColors.camwood,
  );

  @override
  HkColors copyWith() => this;

  @override
  HkColors lerp(ThemeExtension<HkColors>? other, double t) {
    if (other is! HkColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return HkColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      brand: l(brand, other.brand),
      onBrand: l(onBrand, other.onBrand),
      brandTint: l(brandTint, other.brandTint),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      line: l(line, other.line),
      won: l(won, other.won),
      partly: l(partly, other.partly),
      lost: l(lost, other.lost),
      notDecided: l(notDecided, other.notDecided),
      warningBg: l(warningBg, other.warningBg),
      warningInk: l(warningInk, other.warningInk),
      errorBg: l(errorBg, other.errorBg),
      sealRing: l(sealRing, other.sealRing),
      sealDots: l(sealDots, other.sealDots),
      sealCore: l(sealCore, other.sealCore),
    );
  }
}
