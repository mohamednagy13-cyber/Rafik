import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_card.dart';
import '../services/card_exporter.dart';
import '../theme/app_themes.dart';

class ShareCardSheet extends StatefulWidget {
  final DuaCard card;
  final TranslationLang translationLang;

  const ShareCardSheet({
    super.key,
    required this.card,
    this.translationLang = TranslationLang.off,
  });

  @override
  State<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<ShareCardSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _exportCardImage() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final filename = 'rafik_dua_$ts.png';
      final result = await exportPngBytes(bytes, filename);

      if (!mounted) return;
      HapticFeedback.mediumImpact();
      final msg = result != null
          ? (kIsWeb
              ? context.l10n.duaCardDownloaded
              : context.l10n.duaCardSaved(filename))
          : (context.l10n.couldNotSaveImage);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _copyFormatted() {
    final trans = widget.card.translationFor(widget.translationLang);
    final transBlock =
        (trans != null && trans.isNotEmpty) ? '\n\n$trans' : '';
    final source = widget.card.sourceLine(context.l10n);
    final sourceBlock = source != null ? '\n\n$source' : '';
    final text =
        '${CardLabels.title(widget.card.title, context.appLang)}\n(${CardLabels.badge(widget.card.badge, context.appLang)})\n\n${widget.card.dua}$transBlock$sourceBlock\n\n— ${context.l10n.shareBrand}';
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.formattedDuaCopiedForSharing,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: tokens.borderStrong, width: 1.4)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.share_rounded, color: tokens.goldStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.shareDuaCard,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: tokens.goldStrong,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.close,
                    icon: Icon(Icons.close_rounded, color: tokens.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Branded Printable Calligraphy Card
              RepaintBoundary(
                key: _boundaryKey,
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFF0E2925),
                        Color(0xFF0F1418),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFD7AE76),
                      width: 1.6,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 28,
                              height: 28,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              context.l10n.shareBrand,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFEBD0A4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        CardLabels.title(widget.card.title, context.appLang),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD7AE76),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CardLabels.badge(widget.card.badge, context.appLang),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFA3BCBF),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Color(0x47D7AE76), height: 1),
                      const SizedBox(height: 16),
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          widget.card.dua,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            height: 2.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (widget.translationLang != TranslationLang.off &&
                          (widget.card
                                  .translationFor(widget.translationLang)
                                  ?.isNotEmpty ??
                              false)) ...[
                        const SizedBox(height: 12),
                        Directionality(
                          textDirection: widget.translationLang.direction,
                          child: Text(
                            widget.card
                                .translationFor(widget.translationLang)!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.55,
                              color: Color(0xFFD6E3E5),
                            ),
                          ),
                        ),
                      ],
                      if (widget.card.sourceLine(context.l10n) != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          widget.card.sourceLine(context.l10n)!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFA3BCBF),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Text(
                        'umrah-duas-companion.web.app',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0x99F6E3A1),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.gold,
                        foregroundColor: tokens.onGold,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isExporting ? null : _exportCardImage,
                      icon: _isExporting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: tokens.onGold,
                              ),
                            )
                          : const Icon(Icons.image_outlined),
                      label: Text(
                        context.l10n.saveImagePng,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.goldStrong,
                        side: BorderSide(color: tokens.borderStrong),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _copyFormatted,
                      icon: const Icon(Icons.content_copy_rounded),
                      label: Text(
                        context.l10n.copyText,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
