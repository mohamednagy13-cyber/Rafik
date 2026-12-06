import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

Future<String?> exportPngBytes(Uint8List bytes, String filename) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final outDir = Directory('${dir.path}/shared_cards');
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    final file = File('${outDir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  } catch (_) {
    return null;
  }
}
