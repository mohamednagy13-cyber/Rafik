import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/holy_places.dart';

/// Makkah or Madinah.
class CitySwitch extends StatelessWidget {
  final HolyCity city;
  final ValueChanged<HolyCity> onChanged;

  const CitySwitch({super.key, required this.city, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<HolyCity>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
      ),
      segments: [
        ButtonSegment(value: HolyCity.makkah, label: Text(l10n.cityMakkah)),
        ButtonSegment(value: HolyCity.madinah, label: Text(l10n.cityMadinah)),
      ],
      selected: {city},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}
