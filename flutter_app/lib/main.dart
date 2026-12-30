import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'l10n/app_lang.dart';
import 'screens/home_screen.dart';
import 'screens/language_picker.dart';
import 'state/app_controller.dart';
import 'theme/app_themes.dart';

class _AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (package, file) in [
      ('DigitalKhatt', 'digitalkhatt-font'),
      ('DigitalKhatt', 'digitalkhatt-indopak-font'),
      ('DigitalKhatt', 'digitalkhatt-text'),
      ('El Messiri', 'el-messiri-font'),
      ('Hugeicons', 'hugeicons'),
      ('Photographs', 'photos'),
      ('Photos of the reciters', 'reciters'),
    ]) {
      yield LicenseEntryWithLineBreaks(
        [package],
        await rootBundle.loadString('assets/licenses/$file.txt'),
      );
    }
  });
  // Dates use the same digits as the times, counts and Hijri dates beside them.
  for (final code in ['ar', 'bn']) {
    DateFormat.useNativeDigitsByDefaultFor(code, false);
  }
  runApp(const UmrahDuasApp());
}

class UmrahDuasApp extends StatefulWidget {
  const UmrahDuasApp({super.key});

  @override
  State<UmrahDuasApp> createState() => _UmrahDuasAppState();
}

class _UmrahDuasAppState extends State<UmrahDuasApp>
    with WidgetsBindingObserver {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AppController();
    _controller.init();
  }

  @override
  void didChangePlatformBrightness() {
    if (_controller.followSystemTheme && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  AppThemeId _resolveEffectiveTheme() {
    if (!_controller.followSystemTheme) return _controller.themeId;
    final platformDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
    return platformDark ? AppThemeId.darkGold : AppThemeId.warmParchment;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final effectiveThemeId = _resolveEffectiveTheme();
        final tokens = AppThemeTokens.of(effectiveThemeId);
        final isDark = tokens.brightness == Brightness.dark;

        final systemBars = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: tokens.brightness,
          systemNavigationBarColor: tokens.surface,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        );

        final activeTheme = AppThemes.build(effectiveThemeId);

        return MaterialApp(
          title: _controller.strings.appTitle,
          debugShowCheckedModeBanner: false,
          scrollBehavior: _AppScrollBehavior(),
          locale: _controller.lang.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: activeTheme,
          darkTheme: activeTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          // MaterialApp sets its own style on every build, so a call to
          // SystemChrome here would be overwritten. Regions win over it.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: systemBars,
            child: child!,
          ),
          home: _controller.isLoaded && _controller.needsLanguageChoice
              ? LanguagePickerScreen(controller: _controller)
              // The home header is dark in every theme, so light status icons
              // stay crisp on it.
              : AnnotatedRegion<SystemUiOverlayStyle>(
                  value: systemBars.copyWith(
                    statusBarIconBrightness: Brightness.light,
                    statusBarBrightness: Brightness.dark,
                  ),
                  child: HomeScreen(controller: _controller),
                ),
        );
      },
    );
  }
}
