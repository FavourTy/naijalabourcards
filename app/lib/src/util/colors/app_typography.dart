import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class AppTypography {
  static const serifFamily = 'Literata';
  static const sansFamily = 'NotoSans';
  static const _serifFallback = ['NotoSerif'];

  static TextStyle serif({
    double size = 22,
    double height = 1.3,
    FontWeight weight = FontWeight.w500,
    Color? color,
    FontStyle? style,
  }) => TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: _serifFallback,
    fontSize: size.sp,
    height: height,
    fontWeight: weight,
    color: color,
    fontStyle: style,
    letterSpacing: size >= 24 ? -0.2 : 0.0,
  );

  static TextStyle sans({
    double size = 15,
    double height = 1.45,
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) => TextStyle(
    fontFamily: sansFamily,
    fontSize: size.sp,
    height: height,
    fontWeight: weight,
    color: color,
  );

  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
