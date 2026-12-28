import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Shown once on first launch, so nobody has to find Settings in a language
/// they cannot read. Every label is in its own language.
class LanguagePickerScreen extends StatelessWidget {
  final AppController controller;

  const LanguagePickerScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    // The phone's language, if the app has it, goes first. ('in' is the old
    // code for Indonesian.)
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final phone = AppLang.values
        .where((l) => l.code == (device == 'in' ? 'id' : device));
    final order = [...phone, ...AppLang.values.where((l) => !phone.contains(l))];

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 88,
                      height: 88,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    [for (final l in AppLang.values) l.l10n.language]
                        .join(' · '),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final lang in order) ...[
                    Directionality(
                      textDirection: lang.direction,
                      child: Material(
                        color: tokens.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: tokens.border),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => controller.chooseFirstLanguage(lang),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lang.nativeName,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  lang.isRtl
                                      ? RafikIcons.chevronLeft
                                      : RafikIcons.chevronRight,
                                  color: tokens.goldStrong,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
