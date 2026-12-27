import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';

import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts(robotoPath));
  checkScreens(AppLang.tr);
  checkScreens(AppLang.tr, size: const Size(320, 640));
  checkScreens(AppLang.fr);
  checkScreens(AppLang.fr, size: const Size(320, 640));
  checkScreens(AppLang.ms);
  checkScreens(AppLang.ms, size: const Size(320, 640));
}
