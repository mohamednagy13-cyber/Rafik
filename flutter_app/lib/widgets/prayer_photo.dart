import 'package:flutter/material.dart';

import '../services/prayer_calculator.dart';

/// A photograph of the Prophet's Mosque at the time of [prayer], shaded so that
/// white text can stand on it. All five ship with the app; where each comes
/// from is in assets/licenses/photos.txt.
class PrayerPhoto extends StatelessWidget {
  final PrayerName prayer;

  /// A wide, low card shows the mosque itself. The tall header on Today also
  /// has the sky above it, where the prayer is named.
  final bool tall;
  final Widget child;

  const PrayerPhoto({
    super.key,
    required this.prayer,
    this.tall = false,
    required this.child,
  });

  static String asset(PrayerName prayer) => switch (prayer) {
    PrayerName.fajr => 'assets/images/prayer/fajr.webp',
    PrayerName.sunrise ||
    PrayerName.dhuhr => 'assets/images/prayer/dhuhr.webp',
    PrayerName.asr => 'assets/images/prayer/asr.webp',
    PrayerName.maghrib => 'assets/images/prayer/maghrib.webp',
    PrayerName.isha => 'assets/images/prayer/isha.webp',
  };

  Alignment get _alignment => tall
      ? switch (prayer) {
          PrayerName.fajr => const Alignment(0, -0.76),
          PrayerName.asr => const Alignment(0, -0.88),
          _ => Alignment.bottomCenter,
        }
      : const Alignment(0, 0.45);

  @override
  Widget build(BuildContext context) => ShadedPhoto(
    asset: asset(prayer),
    alignment: _alignment,
    shade: tall
        ? const [0xA6, 0x66, 0x24, 0x14, 0xA6]
        : const [0x8C, 0x66, 0x47, 0x4D, 0x8C],
    child: child,
  );
}

/// A photograph under a black shade, given from the top down as five opacities
/// out of 255.
class ShadedPhoto extends StatelessWidget {
  final String asset;
  final Alignment alignment;
  final List<int> shade;
  final Widget child;

  const ShadedPhoto({
    super.key,
    required this.asset,
    this.alignment = Alignment.center,
    required this.shade,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // Seen for a moment while the photograph is read, and under a failure.
      color: const Color(0xFF1C1813),
      image: DecorationImage(
        image: AssetImage(asset),
        fit: BoxFit.cover,
        alignment: alignment,
        filterQuality: FilterQuality.medium,
        onError: (_, _) {},
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final a in shade) Color(a << 24)],
          stops: const [0, 0.32, 0.52, 0.66, 1],
        ),
      ),
      child: child,
    ),
  );
}
