import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../services/android_widget_reminder_service.dart';
import '../services/card_exporter.dart';

enum ShareImageResult { shared, saved, failed }

/// The RepaintBoundary under [boundary] as a PNG, or null when it is not on
/// screen. Without a [pixelRatio] it is as sharp as every phone can draw.
Future<Uint8List?> boundaryPng(GlobalKey boundary, {double? pixelRatio}) async {
  final box =
      boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (box == null) return null;
  // A long ayah with its meaning makes a tall card: stay within the 4096
  // pixels a side that every phone can draw.
  final image = await box.toImage(
    pixelRatio: pixelRatio ?? (4096 / box.size.longestSide).clamp(1.0, 3.0),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data?.buffer.asUint8List();
}

/// Makes a PNG of [boundary]. On iPhone and on Android 10 and later it goes to
/// the share chooser; elsewhere it is saved (or downloaded, on the web) as
/// [filename].
Future<ShareImageResult> shareBoundaryImage(
  GlobalKey boundary,
  String filename,
) async {
  final bytes = await boundaryPng(boundary);
  if (bytes == null) return ShareImageResult.failed;
  if (await AndroidWidgetReminderService.shareImage(bytes, filename)) {
    return ShareImageResult.shared;
  }
  return await exportPngBytes(bytes, filename) != null
      ? ShareImageResult.saved
      : ShareImageResult.failed;
}
