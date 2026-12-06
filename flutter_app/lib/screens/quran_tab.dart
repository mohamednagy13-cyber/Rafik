import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../state/app_controller.dart';
import '../state/quran_progress.dart';
import '../theme/app_themes.dart';
import '../widgets/pilgrim_sheet.dart';
import 'quran_reader.dart';

/// Surah and juz lists, search, and the khatma plan.
class QuranTab extends StatefulWidget {
  final AppController controller;

  const QuranTab({super.key, required this.controller});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  late final Future<Quran> _quran = Quran.load();
  bool _byJuz = false;
  String _query = '';
  int _planDays = 30;

  QuranProgress get _progress => widget.controller.quranProgress;

  void _open(Quran quran, int sura, int aya) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => QuranReader(
        controller: widget.controller,
        quran: quran,
        sura: sura,
        startAya: aya,
      ),
    ));
  }

  /// The ayah after the bookmark, or Al-Fatiha when nothing is read yet.
  AyahRef _nextToRead(Quran quran) {
    final mark = _progress.bookmark;
    if (mark == null) return const AyahRef(1, 1);
    return quran.ref(math.min(mark + 1, Quran.ayahTotal - 1));
  }

  String _place(Quran quran, AyahRef ref) =>
      '${quran.sura(ref.sura).name(context.appLang)} ${ref.sura}:${ref.aya}';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Quran>(
      future: _quran,
      builder: (context, snapshot) {
        final quran = snapshot.data;
        if (quran == null) {
          return Center(
            child: snapshot.hasError
                ? Text('${snapshot.error}')
                : const CircularProgressIndicator(),
          );
        }
        return ListenableBuilder(
          listenable: _progress,
          builder: (context, _) => _content(quran),
        );
      },
    );
  }

  Widget _content(Quran quran) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final query = _query.trim();
    final rows = <Widget>[
      _khatmaCard(quran, tokens),
      const SizedBox(height: 12),
      TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: l10n.searchQuran,
          prefixIcon: Icon(Icons.search_rounded, color: tokens.emerald),
          filled: true,
          fillColor: tokens.surface,
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: tokens.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: tokens.border),
          ),
        ),
      ),
      const SizedBox(height: 10),
    ];

    if (query.isEmpty) {
      rows.add(SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text(l10n.suraList)),
          ButtonSegment(value: true, label: Text(l10n.juzList)),
        ],
        selected: {_byJuz},
        showSelectedIcon: false,
        // The theme's default drew the chosen label in the fill colour.
        style: SegmentedButton.styleFrom(
          backgroundColor: tokens.surface,
          foregroundColor: tokens.textPrimary,
          selectedBackgroundColor: tokens.emerald,
          selectedForegroundColor: Colors.white,
          side: BorderSide(color: tokens.border),
        ),
        onSelectionChanged: (s) => setState(() => _byJuz = s.first),
      ));
      rows.add(const SizedBox(height: 8));
      if (_byJuz) {
        for (var juz = 1; juz <= 30; juz++) {
          final start = quran.ref(quran.juzStart(juz));
          rows.add(_tile(
            tokens,
            number: juz,
            title: l10n.juzN(juz),
            subtitle: _place(quran, start),
            onTap: () => _open(quran, start.sura, start.aya),
          ));
        }
      } else {
        for (final sura in quran.suras) {
          rows.add(_suraTile(quran, sura, tokens));
        }
      }
    } else {
      final q = Quran.normalize(query).toLowerCase();
      final number = Quran.westernDigits(query);
      final latin = Quran.latinKey(query);
      for (final sura in quran.suras) {
        final hit = '${sura.number}' == number ||
            Quran.normalize(sura.nameArabic).contains(q) ||
            (latin.isNotEmpty &&
                Quran.latinKey(sura.nameLatin).contains(latin)) ||
            sura.nameEnglish.toLowerCase().contains(q);
        if (hit) rows.add(_suraTile(quran, sura, tokens));
      }
      final ayat = quran.search(query);
      if (ayat.isNotEmpty) {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Text(
            // The search stops at 50.
            l10n.ayahMatches(ayat.length >= 50 ? '50+' : ayat.length),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: tokens.goldStrong,
            ),
          ),
        ));
        for (final i in ayat) {
          final ref = quran.ref(i);
          rows.add(PilgrimCard(
            child: ListTile(
              onTap: () => _open(quran, ref.sura, ref.aya),
              title: Text(
                _place(quran, ref),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.textSecondary,
                ),
              ),
              subtitle: Text(
                quran.text(ref.sura, ref.aya),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: AppThemes.duaTextStyle(tokens, 17),
              ),
            ),
          ));
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: rows,
    );
  }

  Widget _suraTile(Quran quran, QuranSura sura, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final details = [
      if (lang == AppLang.en) sura.nameEnglish,
      l10n.ayatCount(sura.ayahCount),
      sura.meccan ? l10n.meccan : l10n.medinan,
    ].join(' · ');
    return _tile(
      tokens,
      number: sura.number,
      title: sura.name(lang),
      subtitle: details,
      trailing: lang.isRtl
          ? null
          : Text(
              sura.nameArabic,
              textDirection: TextDirection.rtl,
              style: AppThemes.duaTextStyle(tokens, 18),
            ),
      onTap: () => _open(quran, sura.number, 1),
    );
  }

  Widget _tile(
    AppThemeTokens tokens, {
    required int number,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return PilgrimCard(
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.emeraldSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$number',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: tokens.emerald,
            ),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: tokens.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: tokens.textSecondary),
        ),
        trailing: trailing,
      ),
    );
  }

  Widget _khatmaCard(Quran quran, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final khatma = _progress.khatma;
    final read = _progress.readCount;
    final next = _nextToRead(quran);
    final heading = Row(
      children: [
        Icon(Icons.auto_stories_rounded, color: tokens.goldStrong),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.khatmaTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
        ),
        if (khatma != null)
          IconButton(
            tooltip: l10n.khatmaStop,
            icon: Icon(Icons.close_rounded, color: tokens.textSecondary),
            onPressed: () async {
              final stop = await confirmAction(
                context,
                message: l10n.khatmaStopQuestion,
                action: l10n.khatmaStop,
              );
              if (stop) await _progress.stopKhatma();
            },
          ),
      ],
    );
    final readLine = Text(
      [
        l10n.juzN(quran.juzOf(math.max(0, read - 1))),
        l10n.khatmaProgress((100 * quran.juzProgress(read) / 30).floor()),
        if (_progress.completedKhatmas > 0)
          l10n.khatmaCompleted(_progress.completedKhatmas),
      ].join(' · '),
      style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
    );
    final continueButton = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.emerald,
        foregroundColor: Colors.white,
      ),
      onPressed: () => _open(quran, next.sura, next.aya),
      icon: const Icon(Icons.menu_book_rounded),
      label: Text(
        _progress.bookmark == null ? l10n.startReading : l10n.continueReading,
      ),
    );

    final children = <Widget>[heading, const SizedBox(height: 6)];
    if (khatma == null) {
      children.addAll([
        Text(
          l10n.khatmaIntro,
          style: TextStyle(fontSize: 13, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final days in const [30, 20, 15, 10, 7])
              ChoiceChip(
                label: Text(l10n.khatmaDays(days)),
                selected: _planDays == days,
                selectedColor: tokens.emeraldSurface,
                onSelected: (_) => setState(() => _planDays = days),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: tokens.emerald,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _progress.startKhatma(_planDays),
              icon: const Icon(Icons.flag_rounded),
              label: Text(l10n.khatmaStart),
            ),
            if (_progress.bookmark != null)
              OutlinedButton.icon(
                onPressed: () => _open(quran, next.sura, next.aya),
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(l10n.continueReading),
              ),
          ],
        ),
        if (_progress.bookmark != null) ...[
          const SizedBox(height: 8),
          readLine,
        ],
      ]);
    } else {
      final day = khatma.dayNumber(DateTime.now()).clamp(1, khatma.days);
      final target = khatma.targetCount(quran, day);
      final end = quran.ref(math.max(0, target - 1));
      // Only past days count as behind: today's portion is still open.
      final behind = 30 * (day - 1) / khatma.days - quran.juzProgress(read);
      final onTrack = behind < 0.05;
      children.addAll([
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.khatmaDayOf(day, khatma.days),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: onTrack ? tokens.emeraldSurface : tokens.surfaceElevated,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                onTrack
                    ? l10n.khatmaOnTrack
                    : l10n.khatmaBehind(behind.toStringAsFixed(1)),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: onTrack ? tokens.emerald : tokens.goldStrong,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: quran.juzProgress(read) / 30,
            minHeight: 8,
            backgroundColor: tokens.surfaceElevated,
            color: tokens.emerald,
          ),
        ),
        const SizedBox(height: 6),
        readLine,
        const SizedBox(height: 6),
        Text(
          read >= target
              ? l10n.khatmaTodayDone
              : l10n.khatmaToday(_place(quran, end)),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: tokens.goldStrong,
          ),
        ),
        const SizedBox(height: 8),
        continueButton,
        const SizedBox(height: 6),
        _khatmaReminderRow(tokens),
      ]);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _khatmaReminderRow(AppThemeTokens tokens) {
    final c = widget.controller;
    final l10n = context.l10n;
    final lang = context.appLang;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final h = c.khatmaReminderHour;
        final m = c.khatmaReminderMinute;
        final isPm = h >= 12;
        var h12 = h % 12;
        if (h12 == 0) h12 = 12;
        final timeLabel =
            '$h12:${m.toString().padLeft(2, '0')} ${lang == AppLang.ar ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM')}';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: tokens.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                size: 16,
                color: c.khatmaReminderEnabled
                    ? tokens.emerald
                    : tokens.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.khatmaDailyReminder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              if (c.khatmaReminderEnabled) ...[
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: c.khatmaReminderHour,
                        minute: c.khatmaReminderMinute,
                      ),
                    );
                    if (picked != null) {
                      await c.setKhatmaReminder(
                        hour: picked.hour,
                        minute: picked.minute,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: tokens.emerald,
                      ),
                    ),
                  ),
                ),
              ],
              Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: c.khatmaReminderEnabled,
                  activeThumbColor: tokens.emerald,
                  onChanged: (v) => c.setKhatmaReminder(enabled: v),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
