import Flutter
import UIKit
import UniformTypeIdentifiers

/// Saves and opens backup files with the iPhone's own file picker, and shares
/// text and images.
final class FileExchange: NSObject, UIDocumentPickerDelegate {
  private static let maxTextFileBytes = 5 * 1024 * 1024
  private var pending: FlutterResult?
  private var isSaving = false

  private var topController: UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow)
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  private func temporaryFile(_ name: String, _ data: Data) throws -> URL {
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent((name as NSString).lastPathComponent)
    try data.write(to: url, options: .atomic)
    return url
  }

  func share(_ items: [Any], subject: String = "") -> Bool {
    guard let top = topController else { return false }
    let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if !subject.isEmpty { sheet.setValue(subject, forKey: "subject") }
    // An iPad shows it as a bubble that needs a place to point to.
    sheet.popoverPresentationController?.sourceView = top.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: top.view.bounds.midX, y: top.view.bounds.maxY - 40, width: 1, height: 1)
    top.present(sheet, animated: true)
    return true
  }

  func shareImage(_ png: Data, filename: String) -> Bool {
    guard let url = try? temporaryFile(filename, png) else { return false }
    return share([url])
  }

  /// true once written, false when the user cancels.
  func save(_ text: String, filename: String, result: @escaping FlutterResult) {
    do {
      let url = try temporaryFile(filename, Data(text.utf8))
      present(
        UIDocumentPickerViewController(forExporting: [url], asCopy: true),
        saving: true, result)
    } catch {
      result(FlutterError(code: "file_failed", message: error.localizedDescription, details: nil))
    }
  }

  /// The text of the chosen file, or nil when the user cancels.
  func open(result: @escaping FlutterResult) {
    // Any file: many apps hand out a .json file as plain data, and it would be
    // greyed out.
    present(
      UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true),
      saving: false, result)
  }

  private func present(
    _ picker: UIDocumentPickerViewController, saving: Bool, _ result: @escaping FlutterResult
  ) {
    guard pending == nil else {
      result(FlutterError(code: "busy", message: "A file is already being chosen", details: nil))
      return
    }
    guard let top = topController else {
      result(FlutterError(code: "no_picker", message: nil, details: nil))
      return
    }
    pending = result
    isSaving = saving
    picker.delegate = self
    top.present(picker, animated: true)
  }

  private func finish(_ value: Any?) {
    pending?(value)
    pending = nil
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(isSaving ? false : nil)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    if isSaving {
      finish(true)
      return
    }
    guard let url = urls.first else {
      finish(nil)
      return
    }
    do {
      let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
      guard size <= Self.maxTextFileBytes else { throw CocoaError(.fileReadTooLarge) }
      finish(try String(contentsOf: url, encoding: .utf8))
    } catch {
      finish(
        FlutterError(code: "file_failed", message: error.localizedDescription, details: nil))
    }
  }
}
