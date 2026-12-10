import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic palette for surfaces that must adapt to light/dark mode.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.accentSoft,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.divider,
    required this.cardShadow,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.wisdomBackground,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color primary;
  final Color primaryDark;
  final Color accent;
  final Color accentSoft;
  final Color text;
  final Color textMuted;
  final Color textSubtle;
  final Color divider;
  final Color cardShadow;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color wisdomBackground;

  static const light = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceElevated: Color(0xFFFFFCF7),
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    accent: AppColors.accent,
    accentSoft: AppColors.accentSoft,
    text: AppColors.text,
    textMuted: AppColors.textMuted,
    textSubtle: AppColors.textSubtle,
    divider: AppColors.divider,
    cardShadow: AppColors.cardShadow,
    heroGradientStart: Color(0xFF1F4D3A),
    heroGradientEnd: Color(0xFF163728),
    wisdomBackground: AppColors.quoteBg,
  );

  static const dark = AppPalette(
    background: Color(0xFF121816),
    surface: Color(0xFF1A221E),
    surfaceElevated: Color(0xFF222C27),
    primary: Color(0xFF3D8B6E),
    primaryDark: Color(0xFFE8EDE9),
    accent: Color(0xFFD4A84B),
    accentSoft: Color(0xFF3A3428),
    text: Color(0xFFE8EDE9),
    textMuted: Color(0xFFA8B0AA),
    textSubtle: Color(0xFF8A938D),
    divider: Color(0xFF2E3833),
    cardShadow: Color(0x40000000),
    heroGradientStart: Color(0xFF1A2E26),
    heroGradientEnd: Color(0xFF121816),
    wisdomBackground: Color(0xFF1E2A24),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? primary,
    Color? primaryDark,
    Color? accent,
    Color? accentSoft,
    Color? text,
    Color? textMuted,
    Color? textSubtle,
    Color? divider,
    Color? cardShadow,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? wisdomBackground,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      divider: divider ?? this.divider,
      cardShadow: cardShadow ?? this.cardShadow,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      wisdomBackground: wisdomBackground ?? this.wisdomBackground,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      wisdomBackground:
          Color.lerp(wisdomBackground, other.wisdomBackground, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
