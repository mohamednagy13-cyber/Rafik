import Foundation

/// Text for notifications and widgets in the language chosen inside the app,
/// whatever the phone's own language is. native_text.json is generated from the
/// Android strings by tool/export_ios_text.py.
struct NativeText {
  let code: String
  private let entries: [String: Any]

  private static let languageKey = "language"
  private static let file: (languages: [String], text: [String: [String: Any]]) = {
    guard
      let url = BundleMarker.bundle.url(forResource: "native_text", withExtension: "json"),
      let data = try? Data(contentsOf: url),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return ([], [:]) }
    return (
      json["languages"] as? [String] ?? [],
      json["text"] as? [String: [String: Any]] ?? [:]
    )
  }()

  static var languages: [String] { file.languages }

  /// Arabic until the app says otherwise, which is also the app's default.
  static var current: NativeText {
    NativeText(code: SharedStore.defaults.string(forKey: languageKey) ?? "ar")
  }

  static func saveLanguage(_ code: String) {
    guard languages.contains(code) else { return }
    SharedStore.defaults.set(code, forKey: languageKey)
  }

  init(code: String) {
    self.code = code
    entries = Self.file.text[code] ?? [:]
  }

  var isRightToLeft: Bool {
    NSLocale.characterDirection(forLanguage: code) == .rightToLeft
  }

  func callAsFunction(_ key: String, _ values: CustomStringConvertible...) -> String {
    var text = entries[key] as? String ?? ""
    for (i, value) in values.enumerated() {
      text = text.replacingOccurrences(of: "{\(i + 1)}", with: value.description)
    }
    return text
  }

  /// A dua's English title in this language, or unchanged without a translation.
  func duaTitle(_ english: String) -> String {
    (entries["dua_titles"] as? [String: String])?[english] ?? english
  }

  func item(_ key: String, _ index: Int) -> String {
    let list = entries[key] as? [String] ?? []
    return list.indices.contains(index) ? list[index] : ""
  }

  func time(minutes: Int) -> String {
    let wrapped = ((minutes % 1440) + 1440) % 1440
    let hour = wrapped / 60
    let minute = wrapped % 60
    let suffix = self(hour >= 12 ? "time_pm" : "time_am")
    return "\(hour % 12 == 0 ? 12 : hour % 12):\(minute < 10 ? "0" : "")\(minute) \(suffix)"
  }
}
