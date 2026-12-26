import 'package:flutter/painting.dart';

import '../l10n/app_lang.dart';

/// The shape of the sebha's beads.
enum SebhaShape {
  round,
  oval,
  faceted;

  String label(AppLocalizations l10n) => switch (this) {
    round => l10n.sebhaRound,
    oval => l10n.sebhaOval,
    faceted => l10n.sebhaFaceted,
  };

  static SebhaShape fromName(String? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => round);
}

/// What the sebha is made of: its bead colours, thread and tassel.
enum SebhaColor {
  wood(
    Color(0xFFD9A874),
    Color(0xFF9A6236),
    Color(0xFF54301A),
    Color(0xFF6B4226),
  ),
  amber(
    Color(0xFFFFD98A),
    Color(0xFFE09A2B),
    Color(0xFF8A4B0C),
    Color(0xFF8A5A1E),
  ),
  carnelian(
    Color(0xFFF2937C),
    Color(0xFFB23A2A),
    Color(0xFF5C1512),
    Color(0xFF7A231B),
  ),
  emerald(
    Color(0xFF8FD8C6),
    Color(0xFF1F7A69),
    Color(0xFF0B3B33),
    Color(0xFF165E52),
  ),
  onyx(
    Color(0xFF9AA8B0),
    Color(0xFF2E3A42),
    Color(0xFF0A0F12),
    Color(0xFF3A464E),
  ),
  pearl(
    Color(0xFFFFFFFF),
    Color(0xFFE4DDD0),
    Color(0xFFA79C88),
    Color(0xFFB09A74),
  );

  const SebhaColor(this.light, this.base, this.dark, this.thread);

  final Color light;
  final Color base;
  final Color dark;
  final Color thread;

  String label(AppLocalizations l10n) => switch (this) {
    wood => l10n.sebhaWood,
    amber => l10n.sebhaAmber,
    carnelian => l10n.sebhaCarnelian,
    emerald => l10n.sebhaEmerald,
    onyx => l10n.sebhaOnyx,
    pearl => l10n.sebhaPearl,
  };

  static SebhaColor fromName(String? name) =>
      values.firstWhere((c) => c.name == name, orElse: () => wood);
}
