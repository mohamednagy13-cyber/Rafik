import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Interface language. Menus and buttons come from the app_*.arb files.
enum AppLang {
  ar('العربية'),
  en('English'),
  ur('اردو'),
  id('Indonesia');

  const AppLang(this.nativeName);

  final String nativeName;

  String get code => name;
  Locale get locale => Locale(name);
  bool get isRtl => this == ar || this == ur;
  TextDirection get direction =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  AppLocalizations get l10n => lookupAppLocalizations(locale);

  static AppLang fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => ar);

  /// Pick the value for this language.
  T pick<T>({required T ar, required T en, required T ur, required T id}) =>
      switch (this) {
        AppLang.ar => ar,
        AppLang.en => en,
        AppLang.ur => ur,
        AppLang.id => id,
      };
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  AppLang get appLang =>
      AppLang.fromCode(Localizations.localeOf(this).languageCode);
}
