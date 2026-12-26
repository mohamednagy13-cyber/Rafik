import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads the file, and reads it back through the browser's file chooser.
class BackupFiles {
  static bool get isSupported => true;

  static Future<bool> save(String text, String filename) async {
    final blob = web.Blob(
      <JSAny>[text.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = filename
      ..style.display = 'none';
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
    Future<void>.delayed(
      const Duration(seconds: 2),
      () => web.URL.revokeObjectURL(url),
    );
    return true;
  }

  static Future<String?> open() async {
    final picked = Completer<web.File?>();
    void finish(web.File? file) {
      if (!picked.isCompleted) picked.complete(file);
    }

    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = '.json,application/json'
      ..style.display = 'none';
    input.onchange = ((web.Event _) => finish(input.files?.item(0))).toJS;
    input.oncancel = ((web.Event _) => finish(null)).toJS;
    web.document.body?.appendChild(input);
    input.click();
    final file = await picked.future;
    input.remove();
    if (file == null) return null;
    // Far more than any backup; not worth loading a film to find out.
    if (file.size > 5 * 1024 * 1024) return '';
    return (await file.text().toDart).toDart;
  }
}
