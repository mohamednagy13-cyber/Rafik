import 'dart:math' as math;

import '../l10n/app_lang.dart';
import '../state/quran_progress.dart';
import 'quran.dart';

/// Five famous offline Muadhin voices bundled in assets/audio/azan/.
enum MuadhinVoice {
  makkah('makkah', 'audio/azan/azan_makkah.mp3'),
  madinah('madinah', 'audio/azan/azan_madinah.mp3'),
  alafasy('alafasy', 'audio/azan/azan_alafasy.mp3'),
  abdulbasit('abdulbasit', 'audio/azan/azan_abdulbasit.mp3'),
  rifat('rifat', 'audio/azan/azan_rifat.mp3');

  const MuadhinVoice(this.id, this.assetPath);

  final String id;
  final String assetPath;

  static MuadhinVoice fromId(String? id) =>
      values.firstWhere((v) => v.id == id, orElse: () => makkah);

  String label(AppLocalizations l10n) => switch (this) {
        MuadhinVoice.makkah => l10n.muadhinMakkah,
        MuadhinVoice.madinah => l10n.muadhinMadinah,
        MuadhinVoice.alafasy => l10n.muadhinAlafasy,
        MuadhinVoice.abdulbasit => l10n.muadhinAbdulBasit,
        MuadhinVoice.rifat => l10n.muadhinRifat,
      };
}

/// Supported pre-prayer lead times in minutes (0 = Off).
const List<int> kPrePrayerMinuteOptions = [0, 5, 10, 15, 20, 30];

/// Computed snapshot synced to the native Khatma daily reminder.
class KhatmaReminderSnapshot {
  final bool active;
  final int dayNumber;
  final int totalDays;
  final String targetPlace;
  final String remainingJuzText;
  final bool todayDone;

  const KhatmaReminderSnapshot({
    required this.active,
    this.dayNumber = 1,
    this.totalDays = 30,
    this.targetPlace = '',
    this.remainingJuzText = '',
    this.todayDone = false,
  });

  static const inactive = KhatmaReminderSnapshot(active: false);

  /// Computes today's Khatma goal and remaining portion from [progress].
  static KhatmaReminderSnapshot compute({
    required Quran quran,
    required QuranProgress progress,
    required AppLang lang,
    DateTime? now,
  }) {
    final khatma = progress.khatma;
    if (khatma == null) return inactive;

    final today = now ?? DateTime.now();
    final day = khatma.dayNumber(today).clamp(1, khatma.days);
    final read = progress.readCount;
    final targetCount = khatma.targetCount(quran, day);
    final todayDone = read >= targetCount;

    final targetRef = quran.ref(math.max(0, targetCount - 1));
    final targetPlace =
        '${quran.sura(targetRef.sura).name(lang)} ${targetRef.sura}:${targetRef.aya}';

    final targetJuz = quran.juzProgress(targetCount);
    final readJuz = quran.juzProgress(read);
    final remainingJuz = math.max(0.0, targetJuz - readJuz);

    final remainingText = todayDone
        ? ''
        : lang.l10n.khatmaRemainingJuz(
            remainingJuz < 0.1 ? '0.1' : remainingJuz.toStringAsFixed(1),
          );

    return KhatmaReminderSnapshot(
      active: true,
      dayNumber: day,
      totalDays: khatma.days,
      targetPlace: targetPlace,
      remainingJuzText: remainingText,
      todayDone: todayDone,
    );
  }
}
