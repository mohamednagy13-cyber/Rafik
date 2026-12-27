import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';

import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts('test/fonts/NotoSansBengali-Regular.ttf'));
  checkScreens(AppLang.bn);
  checkScreens(AppLang.bn, size: const Size(320, 640));
}
