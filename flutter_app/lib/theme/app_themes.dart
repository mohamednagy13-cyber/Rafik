import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';

// DIRECTION CONTRACT (Impeccable — seed 2a88fa18; mode: operate; approved comp: .impeccable/mocks/sunstone-opt2.png)
// THESIS: Al-Mataf Sunstone replaces generic green-and-gold Islamic UI clutter with Makkah's sunlit Thassos marble and Kaaba basalt shade.
// OWN-WORLD: Deep Haram teal-slate sanctuary header (#165E52 / #0E2925) curving into cool Thassos marble (#F2F4F3) or Kaaba basalt (#0F1418), crisp stone cards (#FEFEFE / #162127), warm sandstone (#C3965B / #D7AE76) focal accents, and bespoke 5-tab vector icons.
// STORY: Pilgrims and daily worshippers instantly read prayer countdowns, Duas, Quran, and vertical Umrah/Hajj stops under blazing sunlight or dim Fajr light.
// FIRST VIEWPORT: Deep teal sanctuary header with live prayer/Khatma context and Light/Dark switch curving smoothly into a 24px marble sheet and 5-tab Material 3 bar featuring the Holy Mosque Guide icon.
// FORM: Grounded #1 (Al-Mataf Sunstone, Impeccable's Pick) + Option 2 Sanctuary Header composition; seed 2a88fa18.
// FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance.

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
  final Color headerBg;
  final Color headerSurface;
  final Color onHeader;
  final Color onHeaderMuted;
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
    required this.headerBg,
    required this.headerSurface,
    required this.onHeader,
    required this.onHeaderMuted,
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

  /// Al-Mataf Sunstone — Kaaba Basalt Night (Default Dark).
  /// Sampled from approved dark/ruled-stone comp: #0F1418 canvas, #162127 cards,
  /// #38B2A0 luminous Haram sea-teal, #D7AE76 warm sandstone.
  static const AppThemeTokens darkGold = AppThemeTokens(
    canvas: Color(0xFF0F1418),
    surface: Color(0xFF162127),
    surfaceElevated: Color(0xFF1D2C34),
    surfaceSubtle: Color(0xFF121A20),
    headerBg: Color(0xFF0E2925),
    headerSurface: Color(0xFF163B36),
    onHeader: Color(0xFFEEF4F3),
    onHeaderMuted: Color(0xFFA7CFC8),
    gold: Color(0xFFD7AE76),
    goldStrong: Color(0xFFEBD0A4),
    onGold: Color(0xFF0F1418),
    emerald: Color(0xFF38B2A0),
    emeraldSurface: Color(0xFF133834),
    onEmeraldSurface: Color(0xFFC6F3EC),
    textPrimary: Color(0xFFEEF4F3),
    textDua: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF90ACA8),
    border: Color(0xFF24353D),
    borderStrong: Color(0xFF354D58),
    danger: Color(0xFFE57373),
    dangerSurface: Color(0xFF2E1618),
    brightness: Brightness.dark,
  );

  /// Deep Haram Sanctuary Night (alternate dark emerald-basalt variant).
  static const AppThemeTokens islamicGreen = AppThemeTokens(
    canvas: Color(0xFF071A16),
    surface: Color(0xFF0C2721),
    surfaceElevated: Color(0xFF13372F),
    surfaceSubtle: Color(0xFF09201B),
    headerBg: Color(0xFF0B352C),
    headerSurface: Color(0xFF12493D),
    onHeader: Color(0xFFECFDF5),
    onHeaderMuted: Color(0xFFA7E3CA),
    gold: Color(0xFFD7AE76),
    goldStrong: Color(0xFFF3DC9B),
    onGold: Color(0xFF071A16),
    emerald: Color(0xFF34D399),
    emeraldSurface: Color(0xFF104235),
    onEmeraldSurface: Color(0xFFD1FAE5),
    textPrimary: Color(0xFFECFDF5),
    textDua: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF98C9B6),
    border: Color(0xFF1D4A3E),
    borderStrong: Color(0xFF2E6B5B),
    danger: Color(0xFFF87171),
    dangerSurface: Color(0xFF301618),
    brightness: Brightness.dark,
  );

  /// Pure Daylight High-Contrast Marble (alternate glare-shielded bright variant).
  static const AppThemeTokens lightWhite = AppThemeTokens(
    canvas: Color(0xFFF7F9F8),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEDF2F0),
    surfaceSubtle: Color(0xFFF1F5F4),
    headerBg: Color(0xFF124D43),
    headerSurface: Color(0xFF1B6155),
    onHeader: Color(0xFFFFFFFF),
    onHeaderMuted: Color(0xFFD4ECE8),
    gold: Color(0xFFAF8042),
    goldStrong: Color(0xFF8A6028),
    onGold: Color(0xFFFFFFFF),
    emerald: Color(0xFF124D43),
    emeraldSurface: Color(0xFFE1EFEC),
    onEmeraldSurface: Color(0xFF0B3A32),
    textPrimary: Color(0xFF0B1416),
    textDua: Color(0xFF060C0E),
    textSecondary: Color(0xFF475B58),
    border: Color(0xFFD0DCDA),
    borderStrong: Color(0xFFAABEB9),
    danger: Color(0xFFB91C1C),
    dangerSurface: Color(0xFFFEE2E2),
    brightness: Brightness.light,
  );

  /// Al-Mataf Sunstone — Cool Thassos Marble Day (Default Light).
  /// Sampled directly from approved Option 2 comp: #165E52 sanctuary header,
  /// #F2F4F3 Thassos marble sheet, #FEFEFE cards, #E5EFEE celadon nav pill,
  /// #C3965B warm sandstone accent.
  static const AppThemeTokens warmParchment = AppThemeTokens(
    canvas: Color(0xFFF2F4F3),
    surface: Color(0xFFFEFEFE),
    surfaceElevated: Color(0xFFE8EEEC),
    surfaceSubtle: Color(0xFFEDF2F0),
    headerBg: Color(0xFF165E52),
    headerSurface: Color(0xFF216E61),
    onHeader: Color(0xFFFFFFFF),
    onHeaderMuted: Color(0xFFCDE6E1),
    gold: Color(0xFFC3965B),
    goldStrong: Color(0xFF9E7238),
    onGold: Color(0xFFFFFFFF),
    emerald: Color(0xFF165E52),
    emeraldSurface: Color(0xFFE5EFEE),
    onEmeraldSurface: Color(0xFF0E453C),
    textPrimary: Color(0xFF0F191C),
    textDua: Color(0xFF0B1416),
    textSecondary: Color(0xFF4E615E),
    border: Color(0xFFD5DFDC),
    borderStrong: Color(0xFFB5C8C3),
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
    Color? headerBg,
    Color? headerSurface,
    Color? onHeader,
    Color? onHeaderMuted,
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
      headerBg: headerBg ?? this.headerBg,
      headerSurface: headerSurface ?? this.headerSurface,
      onHeader: onHeader ?? this.onHeader,
      onHeaderMuted: onHeaderMuted ?? this.onHeaderMuted,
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
      headerBg: Color.lerp(headerBg, other.headerBg, t)!,
      headerSurface: Color.lerp(headerSurface, other.headerSurface, t)!,
      onHeader: Color.lerp(onHeader, other.onHeader, t)!,
      onHeaderMuted: Color.lerp(onHeaderMuted, other.onHeaderMuted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldStrong: Color.lerp(goldStrong, other.goldStrong, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSurface: Color.lerp(emeraldSurface, other.emeraldSurface, t)!,
      onEmeraldSurface:
          Color.lerp(onEmeraldSurface, other.onEmeraldSurface, t)!,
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
      primary: tokens.emerald,
      onPrimary: tokens.brightness == Brightness.dark
          ? tokens.canvas
          : Colors.white,
      secondary: tokens.gold,
      onSecondary: tokens.onGold,
      secondaryContainer: tokens.emeraldSurface,
      onSecondaryContainer: tokens.onEmeraldSurface,
      error: tokens.danger,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.border,
      outlineVariant: tokens.borderStrong,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: 'NotoSansArabic',
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: baseTextTheme,
      extensions: [tokens],
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.emeraldSurface,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return baseTextTheme.labelMedium?.copyWith(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? tokens.emerald : tokens.textSecondary,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: tokens.emerald,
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
