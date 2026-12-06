import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';

import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts('assets/fonts/NotoSansArabic-Regular.ttf'));
  checkScreens(AppLang.ar);
  checkScreens(AppLang.ar, size: const Size(320, 640));
  checkScreens(AppLang.ur);
  checkScreens(AppLang.ur, size: const Size(320, 640));
}
