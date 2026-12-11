import 'package:flutter/material.dart';

/// Every colour in the app is defined in this file.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.unreadSurface,
    required this.readSurface,
    required this.border,
    required this.mutedText,
    required this.accentText,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  final Color unreadSurface;
  final Color readSurface;
  final Color border;
  final Color mutedText;
  final Color accentText;
  final Color skeletonBase;
  final Color skeletonHighlight;

  static const AppColors light = AppColors(
    unreadSurface: Color(0xFFE6F6FA),
    readSurface: Color(0xFFFFFFFF),
    border: Color(0xFFD3E4EA),
    mutedText: Color(0xFF5B7380),
    accentText: Color(0xFF0E7490),
    skeletonBase: Color(0xFFE3EAEE),
    skeletonHighlight: Color(0xFFF3F7F9),
  );

  static const AppColors dark = AppColors(
    unreadSurface: Color(0xFF12323F),
    readSurface: Color(0xFF0F222B),
    border: Color(0xFF234555),
    mutedText: Color(0xFF9DB4BF),
    accentText: Color(0xFF67D4EC),
    skeletonBase: Color(0xFF1A3340),
    skeletonHighlight: Color(0xFF244555),
  );

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0891B2),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF0E7490),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFE5484D),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F2530),
    inverseSurface: Color(0xFF0F2530),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFF67D4EC),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF22B8D6),
    onPrimary: Color(0xFF0B1B24),
    secondary: Color(0xFF67D4EC),
    onSecondary: Color(0xFF0B1B24),
    error: Color(0xFFFF6B70),
    onError: Color(0xFF0B1B24),
    surface: Color(0xFF0B1B24),
    onSurface: Color(0xFFE6F6FA),
    inverseSurface: Color(0xFFE6F6FA),
    onInverseSurface: Color(0xFF0F2530),
    inversePrimary: Color(0xFF0E7490),
  );

  @override
  AppColors copyWith({
    Color? unreadSurface,
    Color? readSurface,
    Color? border,
    Color? mutedText,
    Color? accentText,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppColors(
      unreadSurface: unreadSurface ?? this.unreadSurface,
      readSurface: readSurface ?? this.readSurface,
      border: border ?? this.border,
      mutedText: mutedText ?? this.mutedText,
      accentText: accentText ?? this.accentText,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
