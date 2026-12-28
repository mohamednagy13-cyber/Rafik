import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/main.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

void main() {
  testWidgets(
      'Sakina Minimal renders clean 5-tab layout, physical Left=Back / Right=Next arrows, section list, translations for Duas & Illustrated Umrah Steps, Counter, and Qibla',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'umrah_app_lang': 'ar'});

    await tester.pumpWidget(const UmrahDuasApp());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 0. The app opens on Today
    expect(find.text('الآن'), findsOneWidget);
    await tester.tap(find.text('الأدعية').last);
    await tester.pumpAndSettle();

    // The Duas home; the Umrah rites are in its list
    await tester.scrollUntilVisible(
      find.text('مناسك العمرة'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('مناسك العمرة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مناسك العمرة'));
    await tester.pumpAndSettle();

    // 1. Clean Duas tab & physical Left(Back) / Right(Next) arrow check
    expect(find.text('مناسك العمرة'), findsOneWidget);
    expect(find.text('1 من 12'), findsOneWidget);
    expect(find.text('استماع'), findsOneWidget);

    final leftArrow = find.byIcon(RafikIcons.chevronLeft);
    final rightArrow = find.byIcon(RafikIcons.chevronRight);
    expect(leftArrow, findsOneWidget);
    expect(rightArrow, findsOneWidget);
    expect(
      tester.getCenter(leftArrow).dx,
      lessThan(tester.getCenter(rightArrow).dx),
    );

    // Right arrow -> Next Dua (1 -> 2), Left arrow -> Back (2 -> 1)
    await tester.tap(rightArrow);
    await tester.pump();
    expect(find.text('2 من 12'), findsOneWidget);
    await tester.tap(leftArrow);
    await tester.pump();
    expect(find.text('1 من 12'), findsOneWidget);

    // 2. The top language button offers every translation
    Future<void> translateTo(Finder button, TranslationLang lang) async {
      await tester.tap(button);
      await tester.pumpAndSettle();
      final name = find.text(lang.appLang!.nativeName);
      await tester.ensureVisible(name);
      await tester.pumpAndSettle();
      await tester.tap(name);
      // The translations of some languages load from a file.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    await translateTo(
        find.byIcon(RafikIcons.translate), TranslationLang.en);
    expect(find.textContaining('Here I am, O Allah, for Umrah'), findsOneWidget);

    await translateTo(find.text('EN'), TranslationLang.ur);
    expect(find.textContaining('حاضر ہوں اے اللہ عمرہ کے لیے'), findsOneWidget);

    await translateTo(find.text('اردو'), TranslationLang.tr);
    expect(find.textContaining('Buyur Allah\'ım'), findsOneWidget);

    await translateTo(find.text('TR'), TranslationLang.id);
    expect(find.textContaining('Aku memenuhi panggilan-Mu ya Allah'), findsOneWidget);

    // 3. Back to the Duas home, which lists every section
    await tester.tap(find.byTooltip('كل الأدعية'));
    await tester.pumpAndSettle();
    expect(find.text('أذكار اليوم'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('الأمة والمتوفى'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('القرآن الكريم'), findsOneWidget);

    // 4. Switch to Illustrated Umrah Guide tab (currently ID translation active -> step translates too!)
    await tester.tap(find.text('المناسك'));
    await tester.pumpAndSettle();
    expect(find.text('تم 0 من 9'), findsOneWidget);
    expect(find.text('Ihram di Miqat'), findsOneWidget); // Step title translated to Indonesian!
    expect(find.textContaining('نِيَّةُ الإِحْرَامِ عِنْدَ المِيقَاتِ'), findsOneWidget);
    expect(find.text('استماع للدعاء'), findsOneWidget);

    // 5. Switch to Counter tab (Tawaf / Sa'i / Jamarat)
    await tester.tap(find.text('العدّاد'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 7'), findsOneWidget);
    await tester.tap(find.text('الجمرات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 / 7'));
    await tester.pump();
    expect(find.text('1 / 7'), findsOneWidget);

    // 6. Switch to Qibla & Prayer tab
    await tester.tap(find.text('الصلاة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('مواقيت الصلاة اليوم'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('بوصلة القبلة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.text('مكة المكرمة · السعودية'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  });
}
