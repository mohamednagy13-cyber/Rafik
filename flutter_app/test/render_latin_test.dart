import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';

import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts(robotoPath));
  checkScreens(AppLang.en);
  checkScreens(AppLang.en, size: const Size(320, 640));
  checkScreens(AppLang.id);
  checkScreens(AppLang.id, size: const Size(320, 640));
}
