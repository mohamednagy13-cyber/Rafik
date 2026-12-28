import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';

// Black and gold, after the Kaaba's own cloth: warm black and antique gold by
// night, white marble under a black band by day, and real photographs of the
// Prophet's Mosque behind the prayer times. DESIGN.md has the whole of it.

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

  /// Gold that stays readable as text and as thin icons.
  final Color goldStrong;
  final Color onGold;
  /// Filled buttons, and marks that are done.
  final Color primary;
  final Color onPrimary;
  final Color primarySurface;
  final Color onPrimarySurface;
  final Color textPrimary;
  final Color textDua;
  final Color textSecondary;
  final Color border;
  final Color borderStrong;

  /// Only for the Qibla once the phone points to it.
  final Color success;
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
    required this.primary,
    required this.onPrimary,
    required this.primarySurface,
    required this.onPrimarySurface,
    required this.textPrimary,
    required this.textDua,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.success,
    required this.danger,
    required this.dangerSurface,
    required this.brightness,
  });

  /// Black and gold by night, the default dark.
  static const AppThemeTokens darkGold = AppThemeTokens(
    canvas: Color(0xFF100E0B),
    surface: Color(0xFF1C1813),
    surfaceElevated: Color(0xFF29231A),
    surfaceSubtle: Color(0xFF17130F),
    headerBg: Color(0xFF0B0907),
    headerSurface: Color(0xFF2A2317),
    onHeader: Color(0xFFF7F0E1),
    onHeaderMuted: Color(0xFFD8C9A6),
    gold: Color(0xFFCFA45A),
    goldStrong: Color(0xFFE3BF7C),
    onGold: Color(0xFF1B1309),
    primary: Color(0xFFDDB669),
    onPrimary: Color(0xFF1B1309),
    primarySurface: Color(0xFF30271A),
    onPrimarySurface: Color(0xFFF5E0AE),
    textPrimary: Color(0xFFF7F0E1),
    textDua: Color(0xFFFFFBF0),
    textSecondary: Color(0xFFB3A892),
    border: Color(0xFF3D3324),
    borderStrong: Color(0xFF5C4D34),
    success: Color(0xFF86CFA0),
    danger: Color(0xFFEE8A7C),
    dangerSurface: Color(0xFF351A16),
    brightness: Brightness.dark,
  );

  /// The green of the Prophet's Mosque dome with the same gold.
  static const AppThemeTokens islamicGreen = AppThemeTokens(
    canvas: Color(0xFF071A12),
    surface: Color(0xFF0E291D),
    surfaceElevated: Color(0xFF15392A),
    surfaceSubtle: Color(0xFF0A2118),
    headerBg: Color(0xFF04120C),
    headerSurface: Color(0xFF15392A),
    onHeader: Color(0xFFF1F6EE),
    onHeaderMuted: Color(0xFFC5D8CB),
    gold: Color(0xFFD3B068),
    goldStrong: Color(0xFFE8D08E),
    onGold: Color(0xFF0A2418),
    primary: Color(0xFFDCBD78),
    onPrimary: Color(0xFF0A2418),
    primarySurface: Color(0xFF1A4332),
    onPrimarySurface: Color(0xFFF4E4B2),
    textPrimary: Color(0xFFF1F6EE),
    textDua: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA3BDAE),
    border: Color(0xFF225040),
    borderStrong: Color(0xFF34705A),
    success: Color(0xFF8BE0AE),
    danger: Color(0xFFF28B82),
    dangerSurface: Color(0xFF351A18),
    brightness: Brightness.dark,
  );

  /// White and black at full contrast, for reading in the sun.
  static const AppThemeTokens lightWhite = AppThemeTokens(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF0EEE9),
    surfaceSubtle: Color(0xFFF7F6F3),
    headerBg: Color(0xFF000000),
    headerSurface: Color(0xFF2B2418),
    onHeader: Color(0xFFFFFFFF),
    onHeaderMuted: Color(0xFFE7DBBD),
    gold: Color(0xFF94691F),
    goldStrong: Color(0xFF73500F),
    onGold: Color(0xFFFFFFFF),
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFE3A3),
    primarySurface: Color(0xFFF5EDD9),
    onPrimarySurface: Color(0xFF2E2107),
    textPrimary: Color(0xFF000000),
    textDua: Color(0xFF000000),
    textSecondary: Color(0xFF4A4438),
    border: Color(0xFFC9C2B3),
    borderStrong: Color(0xFF8F8673),
    success: Color(0xFF14593A),
    danger: Color(0xFFA31515),
    dangerSurface: Color(0xFFFDE8E6),
    brightness: Brightness.light,
  );

  /// Black and gold by day, the default light: marble, and one black band.
  static const AppThemeTokens warmParchment = AppThemeTokens(
    canvas: Color(0xFFEFEEEB),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEFECE5),
    surfaceSubtle: Color(0xFFF7F5F1),
    headerBg: Color(0xFF14110C),
    headerSurface: Color(0xFF30281A),
    onHeader: Color(0xFFF7F0E1),
    onHeaderMuted: Color(0xFFD8C9A6),
    gold: Color(0xFFB98A3B),
    goldStrong: Color(0xFF80591A),
    onGold: Color(0xFF17130D),
    primary: Color(0xFF17130D),
    onPrimary: Color(0xFFF0D59B),
    primarySurface: Color(0xFFF4EBD7),
    onPrimarySurface: Color(0xFF3A2A0B),
    textPrimary: Color(0xFF17130D),
    textDua: Color(0xFF0F0C07),
    textSecondary: Color(0xFF625949),
    border: Color(0xFFDCD7CC),
    borderStrong: Color(0xFFBDB4A2),
    success: Color(0xFF1E6B43),
    danger: Color(0xFFA93226),
    dangerSurface: Color(0xFFFBE9E6),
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
    Color? primary,
    Color? onPrimary,
    Color? primarySurface,
    Color? onPrimarySurface,
    Color? textPrimary,
    Color? textDua,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? success,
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
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySurface: primarySurface ?? this.primarySurface,
      onPrimarySurface: onPrimarySurface ?? this.onPrimarySurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textDua: textDua ?? this.textDua,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      success: success ?? this.success,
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
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySurface: Color.lerp(primarySurface, other.primarySurface, t)!,
      onPrimarySurface:
          Color.lerp(onPrimarySurface, other.onPrimarySurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textDua: Color.lerp(textDua, other.textDua, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      brightness: t < 0.5 ? brightness : other.brightness,
    );
  }
}

/// The gilded surface that marks the prayer now due, over a photograph as well
/// as on the page.
abstract final class Gilt {
  static const gradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [Color(0xFFF0D498), Color(0xFFCB9C50)],
  );
  static const ink = Color(0xFF1B1309);

  /// The dark cloth the gold lies on, the same by day and by night.
  static const cloth = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF382D1B), Color(0xFF17120C)],
  );
  static const onCloth = Color(0xFFF7F0E1);
  static const onClothGold = Color(0xFFF1D79D);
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
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.gold,
      onSecondary: tokens.onGold,
      secondaryContainer: tokens.primarySurface,
      onSecondaryContainer: tokens.onPrimarySurface,
      error: tokens.danger,
      onError: tokens.brightness == Brightness.dark
          ? tokens.canvas
          : Colors.white,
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
      appBarTheme: AppBarTheme(
        titleTextStyle: heading(tokens.onHeader, 21),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return baseTextTheme.labelMedium?.copyWith(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? tokens.goldStrong : tokens.textSecondary,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: tokens.gold),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: tokens.goldStrong,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tokens.border),
        ),
      ),
    );
  }

  /// Headings: El Messiri, drawn for Arabic and Latin together. Hindi and
  /// Bengali fall back to the phone's own font.
  static TextStyle heading(Color color, double size, {double height = 1.25}) =>
      TextStyle(
        fontFamily: 'ElMessiri',
        fontFamilyFallback: const ['NotoSansArabic'],
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w700,
        color: color,
      );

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
