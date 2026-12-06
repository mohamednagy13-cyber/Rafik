import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';

enum AppThemeId {
  darkGold,
  islamicGreen,
  lightWhite,
  warmParchment,
}

extension AppThemeIdMeta on AppThemeId {
  String get storageKey {
    switch (this) {
      case AppThemeId.darkGold:
        return 'dark-gold';
      case AppThemeId.islamicGreen:
        return 'islamic-green';
      case AppThemeId.lightWhite:
        return 'light-white';
      case AppThemeId.warmParchment:
        return 'warm-parchment';
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case AppThemeId.darkGold:
        return l10n.darkGold;
      case AppThemeId.islamicGreen:
        return l10n.haramEmerald;
      case AppThemeId.lightWhite:
        return l10n.pureDaylight;
      case AppThemeId.warmParchment:
        return l10n.warmParchment;
    }
  }

  static AppThemeId fromKey(String? key) {
    for (final t in AppThemeId.values) {
      if (t.storageKey == key) return t;
    }
    return AppThemeId.warmParchment;
  }
}

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color gold;
  final Color goldStrong;
  final Color onGold;
  final Color emerald;
  final Color emeraldSurface;
  final Color onEmeraldSurface;
  final Color textPrimary;
  final Color textDua;
  final Color textSecondary;
  final Color border;
  final Color borderStrong;
  final Color danger;
  final Color dangerSurface;
  final Brightness brightness;

  const AppThemeTokens({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.gold,
    required this.goldStrong,
    required this.onGold,
    required this.emerald,
    required this.emeraldSurface,
    required this.onEmeraldSurface,
    required this.textPrimary,
    required this.textDua,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.danger,
    required this.dangerSurface,
    required this.brightness,
  });

  static const AppThemeTokens darkGold = AppThemeTokens(
    canvas: Color(0xFF0B1210),
    surface: Color(0xFF131E1B),
    surfaceElevated: Color(0xFF1A2824),
    surfaceSubtle: Color(0xFF0F1815),
    gold: Color(0xFFE4C067),
    goldStrong: Color(0xFFF3DC9B),
    onGold: Color(0xFF0B1210),
    emerald: Color(0xFF2EB886),
    emeraldSurface: Color(0xFF123026),
    onEmeraldSurface: Color(0xFFA7F3D0),
    textPrimary: Color(0xFFF2F6F4),
    textDua: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF93A59E),
    border: Color(0x2AE4C067),
    borderStrong: Color(0x4DE4C067),
    danger: Color(0xFFE06C65),
    dangerSurface: Color(0xFF2E1517),
    brightness: Brightness.dark,
  );

  static const AppThemeTokens islamicGreen = AppThemeTokens(
    canvas: Color(0xFF041B14),
    surface: Color(0xFF082B20),
    surfaceElevated: Color(0xFF0E3B2C),
    surfaceSubtle: Color(0xFF06231A),
    gold: Color(0xFFDFBE5A),
    goldStrong: Color(0xFFFDE68A),
    onGold: Color(0xFF041B14),
    emerald: Color(0xFF34D399),
    emeraldSurface: Color(0xFF0D4432),
    onEmeraldSurface: Color(0xFFD1FAE5),
    textPrimary: Color(0xFFECFDF5),
    textDua: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA7E3CA),
    border: Color(0x52DFBE5A),
    borderStrong: Color(0x99DFBE5A),
    danger: Color(0xFFF87171),
    dangerSurface: Color(0xFF301618),
    brightness: Brightness.dark,
  );

  static const AppThemeTokens lightWhite = AppThemeTokens(
    canvas: Color(0xFFF4F6F9),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEEF2F6),
    surfaceSubtle: Color(0xFFE7ECF2),
    gold: Color(0xFF8F6400),
    goldStrong: Color(0xFF704E00),
    onGold: Color(0xFFFFFFFF),
    emerald: Color(0xFF047857),
    emeraldSurface: Color(0xFFD1FAE5),
    onEmeraldSurface: Color(0xFF064E3B),
    textPrimary: Color(0xFF0F172A),
    textDua: Color(0xFF0B1220),
    textSecondary: Color(0xFF475569),
    border: Color(0x428F6400),
    borderStrong: Color(0x8A8F6400),
    danger: Color(0xFFB91C1C),
    dangerSurface: Color(0xFFFEE2E2),
    brightness: Brightness.light,
  );

  static const AppThemeTokens warmParchment = AppThemeTokens(
    canvas: Color(0xFFF6F2EA),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEFE9DD),
    surfaceSubtle: Color(0xFFF2EDE3),
    gold: Color(0xFFB08328),
    goldStrong: Color(0xFF8C6518),
    onGold: Color(0xFFFFFFFF),
    emerald: Color(0xFF0F4C3A),
    emeraldSurface: Color(0xFFE5F1EC),
    onEmeraldSurface: Color(0xFF0F4C3A),
    textPrimary: Color(0xFF1B2420),
    textDua: Color(0xFF161E1B),
    textSecondary: Color(0xFF66726C),
    border: Color(0x1C0F4C3A),
    borderStrong: Color(0x330F4C3A),
    danger: Color(0xFFB8423B),
    dangerSurface: Color(0xFFFCEAE8),
    brightness: Brightness.light,
  );

  static AppThemeTokens of(AppThemeId id) {
    switch (id) {
      case AppThemeId.darkGold:
        return darkGold;
      case AppThemeId.islamicGreen:
        return islamicGreen;
      case AppThemeId.lightWhite:
        return lightWhite;
      case AppThemeId.warmParchment:
        return warmParchment;
    }
  }

  @override
  AppThemeTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? gold,
    Color? goldStrong,
    Color? onGold,
    Color? emerald,
    Color? emeraldSurface,
    Color? onEmeraldSurface,
    Color? textPrimary,
    Color? textDua,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? danger,
    Color? dangerSurface,
    Brightness? brightness,
  }) {
    return AppThemeTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      gold: gold ?? this.gold,
      goldStrong: goldStrong ?? this.goldStrong,
      onGold: onGold ?? this.onGold,
      emerald: emerald ?? this.emerald,
      emeraldSurface: emeraldSurface ?? this.emeraldSurface,
      onEmeraldSurface: onEmeraldSurface ?? this.onEmeraldSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textDua: textDua ?? this.textDua,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      brightness: brightness ?? this.brightness,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    return AppThemeTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldStrong: Color.lerp(goldStrong, other.goldStrong, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSurface: Color.lerp(emeraldSurface, other.emeraldSurface, t)!,
      onEmeraldSurface: Color.lerp(onEmeraldSurface, other.onEmeraldSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textDua: Color.lerp(textDua, other.textDua, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      brightness: t < 0.5 ? brightness : other.brightness,
    );
  }
}

class AppThemes {
  static ThemeData build(AppThemeId id) {
    final tokens = AppThemeTokens.of(id);
    final baseTextTheme = (tokens.brightness == Brightness.dark
            ? ThemeData.dark().textTheme
            : ThemeData.light().textTheme)
        .apply(
          fontFamily: 'NotoSansArabic',
          bodyColor: tokens.textPrimary,
          displayColor: tokens.textPrimary,
        );

    final scheme = ColorScheme(
      brightness: tokens.brightness,
      primary: tokens.gold,
      onPrimary: tokens.onGold,
      secondary: tokens.emerald,
      onSecondary: tokens.onEmeraldSurface,
      error: tokens.danger,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      outline: tokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: 'NotoSansArabic',
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: baseTextTheme,
      extensions: [tokens],
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tokens.border),
        ),
      ),
    );
  }

  static TextStyle duaTextStyle(AppThemeTokens tokens, double fontSize) {
    return TextStyle(
      fontFamily: 'Amiri',
      fontSize: fontSize,
      height: 2.05,
      color: tokens.textDua,
      fontWeight: FontWeight.w500,
    );
  }
}
