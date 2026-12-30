import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/greeting.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/card_canvas.dart';
import '../widgets/ornament.dart';
import 'card_studio.dart';

/// A card to send for Ramadan, the Eids, Hajj, Umrah, Friday or in thanks.
class GreetingCardScreen extends StatefulWidget {
  final Greeting greeting;

  const GreetingCardScreen({super.key, required this.greeting});

  /// Opened on the greeting that fits today.
  factory GreetingCardScreen.forToday(AppController controller) {
    final now = controller.selectedCityNow;
    final hijri = PrayerCalculator.gregorianToHijri(
      now,
      adjustment: controller.hijriAdjustment,
    );
    return GreetingCardScreen(greeting: Greeting.forDay(hijri, now.weekday));
  }

  @override
  State<GreetingCardScreen> createState() => _GreetingCardScreenState();
}

class _GreetingCardScreenState extends State<GreetingCardScreen> {
  static const _maxMessage = 240;
  static const _maxName = 40;

  late Greeting _greeting = widget.greeting;
  final _message = TextEditingController();
  final _name = TextEditingController();
  final _first = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The chosen greeting may be the last of the row: bring it into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_first.currentContext case final chip? when chip.mounted) {
        Scrollable.of(chip).position.ensureVisible(
          chip.findRenderObject()!,
          alignment: 0.5,
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_message.text.isEmpty) {
      _message.text = _greeting.messages(context.l10n).first;
    }
  }

  @override
  void dispose() {
    _message.dispose();
    _name.dispose();
    super.dispose();
  }

  void _choose(Greeting greeting) {
    final l10n = context.l10n;
    final untouched =
        _message.text.trim().isEmpty ||
        _greeting.messages(l10n).contains(_message.text);
    setState(() {
      _greeting = greeting;
      if (untouched) _message.text = greeting.messages(l10n).first;
    });
  }

  void _otherMessage() {
    final messages = _greeting.messages(context.l10n);
    final now = messages.indexOf(_message.text);
    setState(() => _message.text = messages[(now + 1) % messages.length]);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final message = _message.text.trim();
    final name = _name.text.trim();
    return CardStudio(
      title: l10n.greetingCards,
      filename: 'rafiqy_${_greeting.name}',
      shapes: const [CardShape.square, CardShape.story],
      backdrop: _greeting.backdrop,
      content: CardContent(
        main: _greeting.headline,
        mainStyle: (size) => AppThemes.duaTextStyle(
          AppThemeTokens.darkGold,
          size * 1.25,
        ).copyWith(fontWeight: FontWeight.w700, height: 1.8),
        body: message.isEmpty ? null : message,
        bodyLang: context.appLang,
        title: name.isEmpty ? null : name,
      ),
      controls: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              for (final greeting in Greeting.values)
                ChoiceChip(
                  key: greeting == widget.greeting ? _first : null,
                  label: Text(greeting.label(l10n)),
                  selected: greeting == _greeting,
                  showCheckmark: false,
                  selectedColor: tokens.primary,
                  backgroundColor: tokens.surface,
                  side: BorderSide(color: tokens.border),
                  labelStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: greeting == _greeting
                        ? tokens.onPrimary
                        : tokens.textPrimary,
                  ),
                  onSelected: (_) => _choose(greeting),
                ),
            ],
          ),
        ),
        // The label of the field stands on its upper edge.
        const SizedBox(height: 18),
        TextField(
          controller: _message,
          minLines: 1,
          maxLines: 4,
          maxLength: _maxMessage,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          decoration: _field(tokens, l10n.greetingMessage),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: tokens.goldStrong),
            onPressed: _otherMessage,
            icon: const Icon(RafikIcons.refresh, size: 18),
            label: Text(l10n.greetingOther),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _name,
          maxLength: _maxName,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: _field(tokens, l10n.greetingFrom),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  InputDecoration _field(AppThemeTokens tokens, String label) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      labelText: label,
      counterText: '',
      filled: true,
      fillColor: tokens.surface,
      labelStyle: TextStyle(color: tokens.textSecondary),
      floatingLabelStyle: TextStyle(color: tokens.goldStrong),
      enabledBorder: border(tokens.border),
      focusedBorder: border(tokens.goldStrong),
    );
  }
}

/// The way to the greeting cards, opened on the one for today.
class GreetingCardsRow extends StatelessWidget {
  final AppController controller;

  const GreetingCardsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.border),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GreetingCardScreen.forToday(controller),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              StarPlate(
                child: Icon(
                  RafikIcons.greetingCard,
                  color: tokens.onPrimarySurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.greetingCards,
                      style: AppThemes.heading(tokens.textPrimary, 16),
                    ),
                    Text(
                      l10n.greetingCardsHint,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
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
