import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/azan_settings.dart';
import '../services/android_widget_reminder_service.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Offline Azan alerts, pre-prayer lead time, and 5-Muadhin voice selector.
class AzanSettingsCard extends StatelessWidget {
  final AppController controller;
  final AppThemeTokens tokens;

  const AzanSettingsCard({
    super.key,
    required this.controller,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final supported = AndroidWidgetReminderService.isSupported;
    final prayerNames = [
      l10n.fajr,
      l10n.dhuhr,
      l10n.asr,
      l10n.maghrib,
      l10n.isha,
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(RafikIcons.mosque, color: tokens.goldStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.azanAlertsTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.azanAlertsSubtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: tokens.textSecondary,
              height: 1.45,
            ),
          ),
          if (AndroidWidgetReminderService.isIPhone) ...[
            const SizedBox(height: 6),
            Text(
              l10n.azanIphoneNote,
              style: TextStyle(
                fontSize: 11.5,
                color: tokens.textSecondary,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Master Azan switch
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.azanMasterToggle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              Switch.adaptive(
                value: controller.azanEnabled,
                activeThumbColor: tokens.goldStrong,
                onChanged: controller.setAzanEnabled,
              ),
            ],
          ),

          // Individual 5 prayer chips
          const SizedBox(height: 6),
          Text(
            l10n.azanPrayersLabel,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < 5; i++)
                FilterChip(
                  label: Text(
                    prayerNames[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: controller.azanPrayers[i]
                          ? tokens.goldStrong
                          : tokens.textSecondary,
                    ),
                  ),
                  selected: controller.azanPrayers[i],
                  selectedColor: tokens.primarySurface,
                  checkmarkColor: tokens.goldStrong,
                  backgroundColor: tokens.surface,
                  side: BorderSide(
                    color: controller.azanPrayers[i]
                        ? tokens.goldStrong
                        : tokens.border,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  onSelected: (v) => controller.setAzanPrayerEnabled(i, v),
                ),
            ],
          ),

          // Pre-prayer lead time
          const SizedBox(height: 12),
          Text(
            l10n.prePrayerReminder,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final mins in kPrePrayerMinuteOptions)
                ChoiceChip(
                  label: Text(
                    mins == 0 ? l10n.prePrayerOff : l10n.prePrayerMins(mins),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: controller.prePrayerMinutes == mins
                          ? tokens.onPrimary
                          : tokens.textPrimary,
                    ),
                  ),
                  selected: controller.prePrayerMinutes == mins,
                  selectedColor: tokens.primary,
                  backgroundColor: tokens.surface,
                  side: BorderSide(
                    color: controller.prePrayerMinutes == mins
                        ? tokens.primary
                        : tokens.border,
                  ),
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => controller.setPrePrayerMinutes(mins),
                ),
            ],
          ),

          // 5 Muadhin voices with offline preview
          const SizedBox(height: 14),
          Text(
            l10n.muadhinVoiceLabel,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          for (final voice in MuadhinVoice.values) ...[
            _MuadhinTile(
              voice: voice,
              selected: controller.muadhin == voice,
              previewing: controller.previewingMuadhin == voice,
              tokens: tokens,
              onSelect: () => controller.setMuadhin(voice),
              onPreview: () => controller.toggleAzanPreview(voice),
            ),
            const SizedBox(height: 6),
          ],

          if (supported) ...[
            const SizedBox(height: 4),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: tokens.goldStrong,
                side: BorderSide(color: tokens.goldStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              onPressed: () {
                if (controller.testingAzan) {
                  controller.stopNativeAzan();
                  return;
                }
                controller.testAzan();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AndroidWidgetReminderService.isIPhone
                          ? l10n.azanTestStartedIphone
                          : l10n.azanTestStarted,
                    ),
                  ),
                );
              },
              icon: Icon(
                controller.testingAzan
                    ? RafikIcons.stop
                    : RafikIcons.volumeUp,
                size: 17,
              ),
              label: Text(
                controller.testingAzan ? l10n.stopAzan : l10n.testAzanBtn,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MuadhinTile extends StatelessWidget {
  final MuadhinVoice voice;
  final bool selected;
  final bool previewing;
  final AppThemeTokens tokens;
  final VoidCallback onSelect;
  final VoidCallback onPreview;

  const _MuadhinTile({
    required this.voice,
    required this.selected,
    required this.previewing,
    required this.tokens,
    required this.onSelect,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: selected ? tokens.primarySurface : tokens.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onSelect,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? tokens.goldStrong : tokens.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? RafikIcons.radioButtonChecked
                    : RafikIcons.radioButtonOff,
                size: 18,
                color: selected ? tokens.goldStrong : tokens.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  voice.label(l10n),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: previewing ? l10n.stopAzan : l10n.previewAzan,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  previewing ? RafikIcons.stopCircle : RafikIcons.playCircle,
                  color: previewing ? tokens.danger : tokens.goldStrong,
                  size: 22,
                ),
                onPressed: onPreview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
