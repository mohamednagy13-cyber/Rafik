import Foundation

struct AdhkarEntry {
  let title: String
  let text: String
  let repeats: Int
}

/// The adhkar from the app's own duas.json, in the order the app shows them.
enum AdhkarLibrary {
  private struct File: Decodable {
    let adhkar: [Raw]
  }

  private struct Raw: Decodable {
    let timeOfDay: String?
    let title: String
    let titleMorning: String?
    let titleEvening: String?
    let dua: String
    let duaMorning: String?
    let duaEvening: String?
    let `repeat`: Int?

    func entry(for mode: AdhkarMode) -> AdhkarEntry {
      let (ownTitle, ownDua): (String?, String?)
      switch mode {
      case .morning: (ownTitle, ownDua) = (titleMorning, duaMorning)
      case .evening: (ownTitle, ownDua) = (titleEvening, duaEvening)
      case .afterPrayer: (ownTitle, ownDua) = (nil, nil)
      }
      return AdhkarEntry(
        title: ownTitle ?? title, text: ownDua ?? dua, repeats: max(1, self.repeat ?? 1)
      )
    }

    func belongs(to mode: AdhkarMode) -> Bool {
      if timeOfDay == mode.rawValue { return true }
      return mode != .afterPrayer && (timeOfDay == nil || timeOfDay == "both")
    }
  }

  private static func data(_ name: String) -> Data? {
    BundleMarker.bundle.url(forResource: name, withExtension: "json")
      .flatMap { try? Data(contentsOf: $0) }
  }

  private static let all: [Raw] =
    data("duas").flatMap { try? JSONDecoder().decode(File.self, from: $0) }?.adhkar ?? []

  private static let titles: [String: Any] =
    data("card_labels")
    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }?["titles"]
    as? [String: Any] ?? [:]

  static func entries(for mode: AdhkarMode) -> [AdhkarEntry] {
    all.filter { $0.belongs(to: mode) }.map { $0.entry(for: mode) }
  }

  /// The title from the app's translations, or in Arabic if there is none.
  static func title(_ arabic: String, language: String) -> String {
    if language == "ar" { return arabic }
    // The other languages are translated from the English title.
    let column = ["en", "ur", "id"].firstIndex(of: language)
    let prefix = arabic.range(of: "^[٠-٩0-9]+\\.\\s*", options: .regularExpression)
    let name = String(arabic[(prefix?.upperBound ?? arabic.startIndex)...])
    guard
      let row = titles[name] as? [String], row.indices.contains(column ?? 0),
      !row[column ?? 0].isEmpty
    else { return arabic }
    var label = row[column ?? 0]
    if column == nil { label = NativeText(code: language).duaTitle(label) }
    guard let prefix else { return label }
    let number = arabic[prefix].compactMap { $0.wholeNumberValue }.map(String.init).joined()
    return "\(number). \(label)"
  }
}

/// What was last chosen on the adhkar widget. It lasts until the next prayer, as
/// on Android.
struct AdhkarWidgetState: Codable {
  var mode: AdhkarMode
  /// False when only the dua was changed: the time of day still picks the mode.
  var modeWasChosen: Bool
  var index: Int
  var changedAt: Date

  private static let key = "adhkar_widget"
  static let fontSizeKey = "adhkar_font_size"

  static func current(_ config: PrayerConfig, now: Date) -> AdhkarWidgetState {
    let mode = PrayerTimeEngine.adhkarMode(config, now: now)
    if let saved = SharedStore.load(AdhkarWidgetState.self, from: key),
      saved.modeWasChosen || saved.mode == mode,
      let next = PrayerTimeEngine.upcoming(config, now: saved.changedAt, days: 2).first,
      now < next.date
    {
      return saved
    }
    return AdhkarWidgetState(mode: mode, modeWasChosen: false, index: 0, changedAt: now)
  }

  func save() { SharedStore.save(self, as: Self.key) }
}
