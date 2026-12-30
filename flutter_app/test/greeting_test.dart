import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/greeting.dart';
import 'package:umrah_duas/screens/greeting_card_screen.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/widgets/card_canvas.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts(robotoPath));

  test('the greeting follows the day', () {
    Greeting on(int month, int day, [int weekday = DateTime.tuesday]) =>
        Greeting.forDay(HijriDate(year: 1448, month: month, day: day), weekday);
    expect(on(8, 20), Greeting.ramadan);
    expect(on(9, 10), Greeting.ramadan);
    expect(on(9, 28), Greeting.eidFitr);
    expect(on(10, 3), Greeting.eidFitr);
    expect(on(12, 1), Greeting.hajj);
    expect(on(12, 10), Greeting.eidAdha);
    expect(on(12, 20), Greeting.hajj);
    expect(on(2, 5, DateTime.friday), Greeting.friday);
    expect(on(2, 5), Greeting.thanks);
  });

  test('every greeting has a name and two messages in every language', () {
    for (final lang in AppLang.values) {
      final l10n = lang.l10n;
      expect(
        Greeting.values.map((g) => g.label(l10n)).toSet(),
        hasLength(Greeting.values.length),
        reason: lang.code,
      );
      for (final g in Greeting.values) {
        expect(g.messages(l10n).toSet(), hasLength(2), reason: g.name);
      }
    }
  });

  Finder onCard(String text) =>
      find.descendant(of: find.byType(CardCanvas), matching: find.text(text));

  for (final lang in [AppLang.ar, AppLang.ur, AppLang.id]) {
    testWidgets('the page fits a narrow phone in ${lang.code}', (tester) async {
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(
        tester,
        c,
        () => const GreetingCardScreen(greeting: Greeting.ramadan),
        lang: lang,
        size: const Size(320, 640),
        inScaffold: false,
      );
      expect(onCard(Greeting.ramadan.headline), findsOneWidget);
      expect(find.text(lang.l10n.cardLock), findsNothing);
      await tester.tap(find.text(lang.l10n.cardStory));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the message and the name are the sender\'s own', (tester) async {
    final l10n = AppLang.en.l10n;
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => const GreetingCardScreen(greeting: Greeting.ramadan),
      size: const Size(360, 900),
      inScaffold: false,
    );
    final [first, second] = Greeting.ramadan.messages(l10n);
    expect(onCard(first), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.greetingOther));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.greetingOther));
    await tester.pumpAndSettle();
    expect(onCard(second), findsOneWidget);

    // Untouched, it follows the occasion.
    await tester.ensureVisible(find.text(Greeting.eidFitr.label(l10n)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Greeting.eidFitr.label(l10n)));
    await tester.pumpAndSettle();
    expect(onCard(Greeting.eidFitr.headline), findsOneWidget);
    expect(onCard(Greeting.eidFitr.messages(l10n).first), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, Greeting.eidFitr.messages(l10n).first),
      'See you at the prayer',
    );
    await tester.pumpAndSettle();
    expect(onCard('See you at the prayer'), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.greetingFrom));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, l10n.greetingFrom),
      'Yasmin',
    );
    await tester.pumpAndSettle();
    expect(onCard('Yasmin'), findsOneWidget);

    // Written by hand, it stays.
    await tester.ensureVisible(find.text(Greeting.ramadan.label(l10n)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Greeting.ramadan.label(l10n)));
    await tester.pumpAndSettle();
    expect(onCard(Greeting.ramadan.headline), findsOneWidget);
    expect(onCard('See you at the prayer'), findsOneWidget);
  });

  testWidgets('the card stays in view while the keyboard is open', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => const GreetingCardScreen(greeting: Greeting.thanks),
      size: const Size(320, 640),
      inScaffold: false,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const ValueKey('card-controls'))).height,
      greaterThan(90),
    );
  });
}
