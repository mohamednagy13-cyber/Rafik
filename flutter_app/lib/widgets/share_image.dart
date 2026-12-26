import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../services/android_widget_reminder_service.dart';
import '../services/card_exporter.dart';

enum ShareImageResult { shared, saved, failed }

/// Turns the RepaintBoundary under [boundary] into a PNG. On Android 10 and
/// later it goes to the gallery and the share chooser; elsewhere it is saved
/// (or downloaded, on the web) as [filename].
Future<ShareImageResult> shareBoundaryImage(
  GlobalKey boundary,
  String filename,
) async {
  final box =
      boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (box == null) return ShareImageResult.failed;
  // A long ayah with its meaning makes a tall card: stay within the 4096
  // pixels a side that every phone can draw.
  final ratio = (4096 / box.size.longestSide).clamp(1.0, 3.0);
  final image = await box.toImage(pixelRatio: ratio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) return ShareImageResult.failed;
  final bytes = data.buffer.asUint8List();
  if (await AndroidWidgetReminderService.shareImage(bytes, filename)) {
    return ShareImageResult.shared;
  }
  return await exportPngBytes(bytes, filename) != null
      ? ShareImageResult.saved
      : ShareImageResult.failed;
}
