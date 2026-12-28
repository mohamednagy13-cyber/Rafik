import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../services/android_widget_reminder_service.dart';
import '../services/backup_files.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'azan_settings_card.dart';
import 'backup_card.dart';

class SettingsSheet extends StatelessWidget {
  final AppController controller;

  const SettingsSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final tokens = Theme.of(context).extension<AppThemeTokens>()!;
        final t = controller.strings;

        return Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border(
              top: BorderSide(color: tokens.borderStrong, width: 1.4),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.borderStrong,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(RafikIcons.tune, color: tokens.goldStrong),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.settingsTitle,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: tokens.goldStrong,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.close,
                        icon: Icon(
                          RafikIcons.close,
                          color: tokens.textSecondary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 1. Language Switcher
                  Text(
                    t.languageLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: tokens.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _LangGrid(
                    children: [
                      for (final lang in AppLang.values)
                        _LangOption(
                          label: lang.nativeName,
                          selected: controller.lang == lang,
                          tokens: tokens,
                          onTap: () => controller.setLanguage(lang),
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // 1b. Dua Translation & Transliteration 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Wraps on a narrow phone instead of pushing the
                      // control off the edge.
                      Expanded(
                        child: Text(
                          context.l10n.duaTranslationTransliteration,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: tokens.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.translit,
                            style: TextStyle(
                              fontSize: 12,
                              color: tokens.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Switch.adaptive(
                            value: controller.showTransliteration,
                            activeThumbColor: tokens.gold,
                            onChanged: (v) =>
                                controller.setShowTransliteration(v),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _LangGrid(
                    children: [
                      for (final lang in TranslationLang.values)
                        _LangOption(
                          label: lang.label(context.l10n),
                          selected: controller.translationLang == lang,
                          tokens: tokens,
                          onTap: () => controller.setTranslationLang(lang),
                        ),
                    ],
                  ),
                  if (controller.translationLang.quranSource
                      case final source?) ...[
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.quranTranslationSource(source),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // 2. Follow System Theme + 4 Visual Theme Swatches
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Wraps on a narrow phone instead of pushing the
                      // control off the edge.
                      Expanded(
                        child: Text(
                          t.themeLabel,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: tokens.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.autoSystem,
                            style: TextStyle(
                              fontSize: 12,
                              color: tokens.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Switch.adaptive(
                            value: controller.followSystemTheme,
                            activeThumbColor: tokens.gold,
                            onChanged: (v) =>
                                controller.setFollowSystemTheme(v),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.55,
                    children: AppThemeId.values.map((id) {
                      final preview = AppThemeTokens.of(id);
                      final selected = controller.themeId == id;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: id.label(context.l10n),
                        child: Material(
                          color: preview.surface,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => controller.setTheme(id),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? tokens.gold
                                      : preview.borderStrong,
                                  width: selected ? 2.2 : 1.1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: preview.canvas,
                                      border: Border.all(
                                        color: preview.gold,
                                        width: 2.4,
                                      ),
                                    ),
                                    child: selected
                                        ? Icon(
                                            RafikIcons.check,
                                            size: 14,
                                            color: preview.gold,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      id.label(context.l10n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: preview.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // 3. Dua Font Size Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Wraps on a narrow phone instead of pushing the
                      // control off the edge.
                      Expanded(
                        child: Text(
                          t.fontSizeLabel,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: tokens.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      Text(
                        '${controller.duaFontSize.round()} px',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: controller.duaFontSize,
                    min: 18,
                    max: 34,
                    divisions: 8,
                    activeColor: tokens.gold,
                    inactiveColor: tokens.surfaceElevated,
                    onChanged: (v) => controller.setFontSize(v),
                  ),

                  const SizedBox(height: 16),

                  // 4. Offline Azan Alerts, Pre-Prayer & 5 Muadhin Voices
                  AzanSettingsCard(
                    controller: controller,
                    tokens: tokens,
                  ),

                  const SizedBox(height: 16),

                  // 5. Offline Adhkar Reminders & Android Home-Screen Widget
                  _RemindersAndWidgetCard(
                    controller: controller,
                    tokens: tokens,
                  ),

                  const SizedBox(height: 16),

                  // 5. Offline Quran Audio Manager
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tokens.primarySurface.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: tokens.goldStrong.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              controller.isAudioCached
                                  ? RafikIcons.offlinePin
                                  : RafikIcons.cloudDownload,
                              color: tokens.goldStrong,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.offlineAudioTitle,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: tokens.onPrimarySurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.offlineAudioDesc,
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        if (controller.isDownloadingAudio) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: controller.downloadProgress,
                              minHeight: 7,
                              backgroundColor: tokens.surface,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                tokens.goldStrong,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${controller.cachedAudioCount} / ${controller.totalAudioCount}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.onPrimarySurface,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: tokens.primary,
                            foregroundColor: tokens.onPrimary,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: controller.isDownloadingAudio
                              ? null
                              : controller.downloadAllQuranAudio,
                          icon: Icon(
                            controller.isAudioCached
                                ? RafikIcons.checkCircle
                                : RafikIcons.download,
                          ),
                          label: Text(
                            controller.isAudioCached
                                ? t.offlineDoneBtn
                                : t.downloadOfflineBtn,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 6. Backup file
                  if (BackupFiles.isSupported) ...[
                    BackupCard(controller: controller),
                    const SizedBox(height: 16),
                  ],

                  // 7. Share Rafik with Others
                  Container(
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
                            Icon(RafikIcons.share, color: tokens.goldStrong),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.l10n.shareAppBtn,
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
                          context.l10n.shareAppSubtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: tokens.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: tokens.goldStrong,
                            side: BorderSide(color: tokens.goldStrong),
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final l10n = context.l10n;
                            final messenger = ScaffoldMessenger.of(context);
                            final message = _shareMessage(
                              l10n.shareAppMessage(controller.totalDuaCount),
                            );
                            final shared =
                                await AndroidWidgetReminderService.shareText(
                              text: message,
                              subject: l10n.zikrUmrahDuas,
                            );
                            if (!shared) {
                              await Clipboard.setData(
                                ClipboardData(text: message),
                              );
                              messenger.showSnackBar(
                                SnackBar(content: Text(l10n.shareAppCopied)),
                              );
                            }
                          },
                          icon: const Icon(RafikIcons.send, size: 17),
                          label: Text(
                            context.l10n.shareAppBtn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Apple does not allow an iPhone app to point to Google Play, so that line is
/// left out there. Add the App Store link once the app has one.
String _shareMessage(String message) => AndroidWidgetReminderService.isIPhone
    ? message
        .split('\n')
        .where((line) => !line.contains('play.google.com'))
        .join('\n')
    : message;

class _RemindersAndWidgetCard extends StatelessWidget {
  final AppController controller;
  final AppThemeTokens tokens;

  const _RemindersAndWidgetCard({
    required this.controller,
    required this.tokens,
  });

  String _fmtTime(int h, int m, AppLang lang) {
    final isPm = h >= 12;
    var h12 = h % 12;
    if (h12 == 0) h12 = 12;
    final mm = m.toString().padLeft(2, '0');
    final suf =
        lang == AppLang.ar ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$h12:$mm $suf';
  }

  @override
  Widget build(BuildContext context) {
    final supported = AndroidWidgetReminderService.isSupported;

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
              Icon(RafikIcons.notificationsActive, color: tokens.goldStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.adhkarRemindersAndroidWidget,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            supported
                ? (context.l10n.n100OfflineOnDeviceReminders)
                : (context.l10n.scheduledOfflineRemindersTheHome),
            style: TextStyle(
              fontSize: 11.5,
              color: tokens.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),

          // Morning Adhkar Reminder
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.morningAdhkar,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: controller.morningReminderHour,
                      minute: controller.morningReminderMinute,
                    ),
                  );
                  if (picked != null) {
                    await controller.setMorningReminder(
                      enabled: true,
                      hour: picked.hour,
                      minute: picked.minute,
                    );
                  }
                },
                child: Text(
                  _fmtTime(
                    controller.morningReminderHour,
                    controller.morningReminderMinute,
                    controller.lang,
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: tokens.goldStrong,
                  ),
                ),
              ),
              Switch.adaptive(
                value: controller.morningReminderEnabled,
                activeThumbColor: tokens.goldStrong,
                onChanged: (v) => controller.setMorningReminder(enabled: v),
              ),
            ],
          ),

          // Evening Adhkar Reminder
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.eveningAdhkar,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: controller.eveningReminderHour,
                      minute: controller.eveningReminderMinute,
                    ),
                  );
                  if (picked != null) {
                    await controller.setEveningReminder(
                      enabled: true,
                      hour: picked.hour,
                      minute: picked.minute,
                    );
                  }
                },
                child: Text(
                  _fmtTime(
                    controller.eveningReminderHour,
                    controller.eveningReminderMinute,
                    controller.lang,
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: tokens.goldStrong,
                  ),
                ),
              ),
              Switch.adaptive(
                value: controller.eveningReminderEnabled,
                activeThumbColor: tokens.goldStrong,
                onChanged: (v) => controller.setEveningReminder(enabled: v),
              ),
            ],
          ),

          // Friday Salawat & Al-Kahf Reminder
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.fridayAlKahfSalawat10,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              Switch.adaptive(
                value: controller.fridayReminderEnabled,
                activeThumbColor: tokens.goldStrong,
                onChanged: (v) => controller.setFridayReminder(v),
              ),
            ],
          ),

          if (supported) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await controller.pinCurrentDuaToHomeWidget();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? (context.l10n.homeScreenWidgetUpdatedWith)
                                : (context.l10n.addTheWidgetFromYour),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tokens.goldStrong,
                      side: BorderSide(color: tokens.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(RafikIcons.widgets, size: 16),
                    label: Text(
                      context.l10n.syncWidget,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await controller.sendTestReminder();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.l10n.testReminderNotificationSent,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tokens.goldStrong,
                      side: BorderSide(color: tokens.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(RafikIcons.notificationsNone, size: 16),
                    label: Text(
                      context.l10n.testAlert,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Languages in rows of three.
class _LangGrid extends StatelessWidget {
  final List<Widget> children;

  const _LangGrid({required this.children});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var row = 0; row < children.length; row += 3)
            Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : 8),
              child: Row(
                children: [
                  for (var i = row; i < row + 3; i++) ...[
                    if (i > row) const SizedBox(width: 8),
                    Expanded(
                      child: i < children.length
                          ? children[i]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
}

class _LangOption extends StatelessWidget {
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _LangOption({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.gold : tokens.surfaceElevated,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? tokens.gold : tokens.border,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: selected ? tokens.onGold : tokens.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
