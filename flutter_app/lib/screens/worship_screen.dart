import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/islamic_days.dart';
import '../models/quran.dart';
import '../state/app_controller.dart';
import '../state/worship_log.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/ayah_sheet.dart';
import '../widgets/edition_builder.dart';
import '../widgets/live_clock.dart';
import '../widgets/ornament.dart';
import '../widgets/palm.dart';
import '../widgets/pilgrim_sheet.dart';
import 'prayer_tracker_screen.dart';

/// The palm, today's five deeds, and the days so far. A picture for oneself:
/// nothing is lost, nobody is compared, and a missed day is not mentioned.
class WorshipScreen extends StatefulWidget {
  final AppController controller;

  const WorshipScreen({super.key, required this.controller});

  @override
  State<WorshipScreen> createState() => _WorshipScreenState();
}

class _WorshipScreenState extends State<WorshipScreen> {
  late final Future<Quran> _quran = Quran.load();

  /// Months before the current one.
  int _back = 0;

  AppController get _c => widget.controller;
  WorshipLog get _log => _c.worship;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          context.l10n.worshipTitle,
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
      ),
      body: LiveClock(
        builder: (context) => ListenableBuilder(
          listenable: _log,
          builder: (context, _) {
            final today = _c.worshipDay;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                _header(tokens, today),
                const GoldBand(),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _page(tokens, today),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  TextStyle _caption(AppThemeTokens tokens) => TextStyle(
        fontSize: 13.5,
        height: 1.55,
        color: tokens.textSecondary,
      );

  Widget _heading(AppThemeTokens tokens, String text) => Text(
        text,
        style: AppThemes.heading(tokens.textPrimary, 18.5),
      );

  Widget _header(AppThemeTokens tokens, DateTime today) {
    final l10n = context.l10n;
    final palm = Palm.of(_log.total);
    final streak = _log.streak(today);
    return Container(
      color: tokens.headerBg,
      child: Column(
        children: [
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * 0.36).clamp(220, 320),
            child: PalmScene(total: _log.total, today: _log.on(today)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Column(
              children: [
                Text(
                  streak == 0 ? l10n.worshipBegin : l10n.worshipStreak(streak),
                  textAlign: TextAlign.center,
                  style: AppThemes.heading(tokens.onHeader, 25, height: 1.4),
                ),
                Text(
                  [
                    palmStageLabel(l10n, palm.stage),
                    if (palm.finished > 0) l10n.palmGarden(palm.finished),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.5,
                    color: tokens.onHeaderMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _page(AppThemeTokens tokens, DateTime today) {
    final l10n = context.l10n;
    return [
      _heading(tokens, l10n.worshipDeeds),
      const SizedBox(height: 8),
      _DeedList(controller: _c, day: today),
      Text(l10n.worshipAuto, style: _caption(tokens)),
      const SizedBox(height: 20),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (n, label)) in [
              (_log.streak(today), l10n.worshipRowNow),
              (_log.longest(today), l10n.worshipLongest),
              (_log.daysInAll, l10n.worshipAllDays),
            ].indexed) ...[
              if (i > 0) VerticalDivider(width: 1, color: tokens.border),
              Expanded(child: _number(tokens, n, label)),
            ],
          ],
        ),
      ),
      const SizedBox(height: 18),
      _month(tokens, today),
      const SizedBox(height: 10),
      Text(l10n.worshipRest, style: _caption(tokens)),
      const SizedBox(height: 20),
      _verse(tokens),
      PilgrimCard(
        child: SwitchListTile.adaptive(
          value: _log.showCard,
          activeThumbColor: tokens.goldStrong,
          onChanged: _log.setShowCard,
          title: Text(
            l10n.worshipShowCard,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ];
  }

  Widget _number(AppThemeTokens tokens, int n, String label) => Semantics(
        container: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            children: [
              Text(
                '$n',
                style: AppThemes.heading(tokens.goldStrong, 27, height: 1.3)
                    .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: _caption(tokens).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      );

  // The month

  Widget _month(AppThemeTokens tokens, DateTime today) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final first = DateTime(today.year, today.month - _back);
    final days = DateTime(first.year, first.month + 1, 0).day;
    // 0 is Sunday here and 7 in DateTime.
    final weekStart = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final before = (first.weekday - weekStart) % 7;
    final weeks = ((before + days) / 7).ceil();
    return PilgrimCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l10n.calendarPreviousMonth,
                  icon: const Icon(RafikIcons.chevronLeft),
                  onPressed: () => setState(() => _back++),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(lang.code).format(first),
                    textAlign: TextAlign.center,
                    style: AppThemes.heading(tokens.textPrimary, 17),
                  ),
                ),
                IconButton(
                  tooltip: l10n.calendarNextMonth,
                  icon: const Icon(RafikIcons.chevronRight),
                  onPressed: _back == 0 ? null : () => setState(() => _back--),
                ),
              ],
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          weekdayInitial(
                            DateTime(first.year, first.month, 1 - before + i),
                            lang,
                          ),
                          style: _caption(tokens).copyWith(fontSize: 12.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (var week = 0; week < weeks; week++)
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: switch (week * 7 + i - before + 1) {
                        final day when day < 1 || day > days =>
                          const SizedBox(height: 48),
                        final day => _day(
                            tokens,
                            DateTime(first.year, first.month, day),
                            today,
                          ),
                      },
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _day(AppThemeTokens tokens, DateTime day, DateTime today) {
    final l10n = context.l10n;
    final code = context.appLang.code;
    final future = day.isAfter(today);
    final n = _log.on(day).length;
    final (fill, ink) = switch (n) {
      0 => (null, future ? tokens.borderStrong : tokens.textPrimary),
      1 || 2 => (tokens.primarySurface, tokens.onPrimarySurface),
      3 || 4 => (tokens.gold, tokens.onGold),
      _ => (tokens.primary, tokens.onPrimary),
    };
    final number = Text(
      '${day.day}',
      style: TextStyle(
        fontSize: 13,
        fontWeight: day == today ? FontWeight.w900 : FontWeight.w600,
        color: ink,
        decoration: day == today ? TextDecoration.underline : null,
        decorationColor: ink,
      ),
    );
    void open() => showPilgrimSheet(
          context,
          PilgrimSheet(
            title: DateFormat.MMMMEEEEd(code).format(day),
            icon: RafikIcons.calendarMonth,
            children: [_DeedList(controller: _c, day: day)],
          ),
        );
    return Semantics(
      button: !future,
      excludeSemantics: true,
      onTap: future ? null : open,
      label: '${DateFormat.yMMMMEEEEd(code).format(day)}'
          '${future ? '' : ', ${l10n.worshipCount(n, Deed.values.length)}'}',
      child: InkWell(
        key: ValueKey('day-${day.month}-${day.day}'),
        borderRadius: BorderRadius.circular(12),
        onTap: future ? null : open,
        child: SizedBox(
          height: 48,
          child: Center(
            child: fill == null
                ? number
                : StarPlate(size: 38, fill: fill, child: number),
          ),
        ),
      ),
    );
  }

  /// Ibrahim 14:24, the good word like a good tree, from the app's own text.
  Widget _verse(AppThemeTokens tokens) {
    const sura = 14, aya = 24;
    return FutureBuilder<Quran>(
      future: _quran,
      builder: (context, snapshot) {
        final quran = snapshot.data;
        final writing = quran == null ? null : _c.quranLibrary.writing(quran);
        return PilgrimCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (quran != null && writing != null) ...[
                  Text(
                    writing.text(sura, aya),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: writing.style(tokens, 22),
                  ),
                  EditionBuilder(
                    edition: _c.quranLibrary.editionFor(context.appLang),
                    builder: (context, meaning, _) => meaning == null
                        ? const SizedBox.shrink()
                        : MeaningText(
                            text: meaning,
                            index: quran.index(sura, aya),
                            fontSize: 14.5,
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quran.place(const AyahRef(sura, aya), context.appLang),
                    style: _caption(tokens).copyWith(color: tokens.goldStrong),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  '${context.l10n.palmGrown(_log.total)}. '
                  '${context.l10n.palmPicture}',
                  style: _caption(tokens),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The five deeds of [day], to tick by hand. The prayers open their tracker.
class _DeedList extends StatelessWidget {
  final AppController controller;
  final DateTime day;

  const _DeedList({required this.controller, required this.day});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller.worship,
        builder: (context, _) {
          final tokens = Theme.of(context).extension<AppThemeTokens>()!;
          final done = controller.worship.on(day);
          return PilgrimCard(
            child: Column(
              children: [
                for (final deed in Deed.values) ...[
                  if (deed.index > 0) Divider(height: 1, color: tokens.border),
                  _row(context, tokens, deed, done.contains(deed)),
                ],
              ],
            ),
          );
        },
      );

  Widget _row(
    BuildContext context,
    AppThemeTokens tokens,
    Deed deed,
    bool done,
  ) {
    final l10n = context.l10n;
    final prayers = deed == Deed.prayers;
    final (icon, title, hint) = switch (deed) {
      Deed.prayers => (
          RafikIcons.prayerRug,
          l10n.deedPrayers,
          l10n.deedPrayersHint,
        ),
      Deed.quran => (RafikIcons.menuBook, l10n.quran, l10n.deedQuranHint),
      Deed.adhkar => (
          RafikIcons.sunrise,
          l10n.deedAdhkar,
          l10n.deedAdhkarHint,
        ),
      Deed.tasbih => (
          RafikIcons.counter,
          l10n.tasbihTitle,
          l10n.deedTasbihHint,
        ),
      Deed.kindness => (
          RafikIcons.handshake,
          l10n.deedKindness,
          l10n.deedKindnessHint,
        ),
    };
    return Semantics(
      button: prayers,
      checked: done,
      child: ListTile(
        key: ValueKey('deed-${deed.name}'),
        minTileHeight: 62,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 2, 14, 2),
        onTap: () {
          if (prayers) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PrayerTrackerScreen(
                  controller: controller,
                  day: day == controller.worshipDay ? null : day,
                ),
              ),
            );
            return;
          }
          HapticFeedback.selectionClick();
          controller.worship.toggle(day, deed);
        },
        leading: StarPlate(
          size: 42,
          child: Icon(icon, size: 21, color: tokens.goldStrong),
        ),
        title: Text(
          title,
          style: AppThemes.heading(tokens.textPrimary, 16.5),
        ),
        subtitle: Text(
          hint,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            color: tokens.textSecondary,
          ),
        ),
        trailing: done
            ? Icon(
                RafikIcons.checkCircle,
                size: 28,
                color: tokens.brightness == Brightness.dark
                    ? tokens.gold
                    : tokens.primary,
              )
            : prayers
                ? Icon(RafikIcons.chevronRight, color: tokens.textSecondary)
                : Icon(
                    RafikIcons.radioButtonOff,
                    size: 28,
                    color: tokens.borderStrong,
                  ),
      ),
    );
  }
}
