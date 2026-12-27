import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    for (final name in ['digitalkhatt-indopak-font', 'digitalkhatt-text']) {
      yield LicenseEntryWithLineBreaks(
        ['DigitalKhatt'],
        await rootBundle.loadString('assets/licenses/$name.txt'),
      );
    }
  });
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
    return platformDark ? AppThemeId.darkGold : AppThemeId.lightWhite;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final effectiveThemeId = _resolveEffectiveTheme();
        final tokens = AppThemeTokens.of(effectiveThemeId);
        final isDark = tokens.brightness == Brightness.dark;

        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            // Deep Haram teal / basalt sanctuary header sits behind status bar
            // in both Light and Dark modes, so light status icons stay crisp.
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: tokens.surface,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ),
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
          home: _controller.isLoaded && _controller.needsLanguageChoice
              ? LanguagePickerScreen(controller: _controller)
              : HomeScreen(controller: _controller),
        );
      },
    );
  }
}
