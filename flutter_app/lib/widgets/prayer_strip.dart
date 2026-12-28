import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../services/prayer_calculator.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// The sign of each prayer, the same everywhere in the app.
IconData prayerIcon(PrayerName prayer) => switch (prayer) {
  PrayerName.fajr => RafikIcons.sunrise,
  PrayerName.sunrise => RafikIcons.sunHigh,
  PrayerName.dhuhr => RafikIcons.wbSunny,
  PrayerName.asr => RafikIcons.sunAfternoon,
  PrayerName.maghrib => RafikIcons.sunset,
  PrayerName.isha => RafikIcons.bedtime,
};

/// The five prayers on dark glass over the photograph, the next one gilded.
class PrayerStrip extends StatelessWidget {
  final PrayerSchedule schedule;
  final DateTime now;

  const PrayerStrip({super.key, required this.schedule, required this.now});

  @override
  Widget build(BuildContext context) {
    final next = schedule.nextPrayerStatus(now).nextPrayer;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xC20B0B0F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x2EFFFFFF)),
      ),
      child: Row(
        children: [
          for (final (prayer, time) in schedule.fivePrayers)
            Expanded(child: _time(context, prayer, time, prayer == next)),
        ],
      ),
    );
  }

  Widget _time(
    BuildContext context,
    PrayerName prayer,
    DateTime time,
    bool next,
  ) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final color = next ? Gilt.ink : Colors.white;
    return Semantics(
      label:
          '${prayer.label(l10n)}, '
          '${PrayerCalculator.formatTime12h(time, lang)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
        decoration: next
            ? BoxDecoration(
                gradient: Gilt.gradient,
                borderRadius: BorderRadius.circular(14),
              )
            : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Icon(prayerIcon(prayer), size: 19, color: color),
              const SizedBox(height: 2),
              Text(
                prayer.label(l10n),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                // The hero above says morning or evening.
                PrayerCalculator.formatTime12h(time, lang).split(' ').first,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
