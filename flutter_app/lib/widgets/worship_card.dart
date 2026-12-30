import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../screens/worship_screen.dart';
import '../state/app_controller.dart';
import '../state/worship_log.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'ornament.dart';
import 'palm.dart';

/// The palm on Today with the days in a row and today's five deeds, as a line
/// under the prayers of the day. Gone when it is switched off.
class WorshipCard extends StatelessWidget {
  final AppController controller;

  const WorshipCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller.worship,
        builder: (context, _) => controller.worship.showCard
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).extension<AppThemeTokens>()!.border,
                  ),
                  _card(context),
                ],
              )
            : const SizedBox.shrink(),
      );

  Widget _card(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final log = controller.worship;
    final today = controller.worshipDay;
    final deeds = log.on(today);
    final streak = log.streak(today);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => WorshipScreen(controller: controller),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 76,
                height: 88,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: Gilt.cloth,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: PalmScene(total: log.total, today: deeds, small: true),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      streak == 0 ? l10n.worshipBegin : l10n.worshipStreak(streak),
                      style: AppThemes.heading(
                          tokens.textPrimary, 18.5, height: 1.35),
                    ),
                    Text(
                      l10n.worshipToday(deeds.length, Deed.values.length),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ExcludeSemantics(
                      child: Wrap(
                        spacing: 7,
                        children: [
                          for (final deed in Deed.values)
                            StarPlate(
                              size: 18,
                              outlined: !deeds.contains(deed),
                              fill: tokens.gold,
                              child: const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(RafikIcons.chevronRight, color: tokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
