import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';
import 'translations.dart';

export 'gen/app_localizations.dart';

/// Interface language. Menus and buttons come from the app_*.arb files.
enum AppLang {
  ar('العربية'),
  en('English'),
  ur('اردو'),
  id('Indonesia'),
  tr('Türkçe'),
  fr('Français'),
  bn('বাংলা'),
  hi('हिन्दी'),
  ms('Melayu');

  const AppLang(this.nativeName);

  final String nativeName;

  String get code => name;
  Locale get locale => Locale(name);

  /// Arabic, English, Urdu and Indonesian are written beside each other in the
  /// code and data. The others come from [Translations].
  bool get isBuiltIn => index <= id.index;
  bool get isRtl => this == ar || this == ur;
  TextDirection get direction =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  AppLocalizations get l10n => lookupAppLocalizations(locale);

  static AppLang fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => ar);

  /// Pick the value for this language. The languages without a value of their
  /// own here look the English one up in their file.
  T pick<T>({required T ar, required T en, required T ur, required T id}) =>
      switch (this) {
        AppLang.ar => ar,
        AppLang.en => en,
        AppLang.ur => ur,
        AppLang.id => id,
        _ => Translations.of(this, en),
      };
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  AppLang get appLang =>
      AppLang.fromCode(Localizations.localeOf(this).languageCode);
}
