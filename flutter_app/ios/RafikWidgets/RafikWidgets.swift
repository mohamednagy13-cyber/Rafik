import AppIntents
import SwiftUI
import WidgetKit

@main
struct RafikWidgets: WidgetBundle {
  var body: some Widget {
    PrayerWidget()
    AdhkarWidget()
  }
}

struct MomentEntry: TimelineEntry {
  let date: Date
}

/// Redraws at each moment when what the widget shows changes, for two days.
struct MomentProvider: TimelineProvider {
  /// The adhkar also change at the end of the time after a prayer.
  var includesAfterPrayer = false

  func placeholder(in context: Context) -> MomentEntry { MomentEntry(date: Date()) }

  func getSnapshot(in context: Context, completion: @escaping (MomentEntry) -> Void) {
    completion(MomentEntry(date: Date()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<MomentEntry>) -> Void) {
    let now = Date()
    let config = PrayerConfig.current
    var moments = PrayerTimeEngine.upcoming(config, now: now, days: 2).map(\.date)
    if includesAfterPrayer {
      let sinceLastPrayer = now.addingTimeInterval(-PrayerTimeEngine.afterPrayerWindow)
      moments += PrayerTimeEngine.upcoming(config, now: sinceLastPrayer, days: 2)
        .map { $0.date.addingTimeInterval(PrayerTimeEngine.afterPrayerWindow) }
    } else {
      // The date changes at midnight in the chosen city.
      moments += (1...2).map { offset in
        let day = PrayerTimeEngine.day(config, offset: offset, now: now)
        return day.dates[0].addingTimeInterval(Double(-day.minutes[0]) * 60)
      }
    }
    let entries = ([now] + moments.filter { $0 > now }.sorted()).map(MomentEntry.init)
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

struct PrayerWidget: Widget {
  var body: some WidgetConfiguration {
    let text = NativeText.current
    return StaticConfiguration(kind: "prayer", provider: MomentProvider()) { entry in
      let snapshot = PrayerSnapshot(config: .current, text: .current, now: entry.date)
      PrayerWidgetView(snapshot: snapshot)
        .containerBackground(for: .widget) { PrayerPhoto(prayer: snapshot.nextIndex) }
        .widgetURL(URL(string: "rafik://tab?name=qibla"))
    }
    .configurationDisplayName(Text(verbatim: text("prayer_widget_label")))
    .description(Text(verbatim: text("prayer_widget_description")))
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
  }
}

private struct PrayerWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let snapshot: PrayerSnapshot

  var body: some View {
    switch family {
    case .systemSmall: NextPrayerView(snapshot: snapshot)
    case .accessoryRectangular: LockScreenPrayerView(snapshot: snapshot)
    case .accessoryInline: Text(verbatim: "\(snapshot.next.name) \(snapshot.next.time)")
    default: PrayerDayView(snapshot: snapshot)
    }
  }
}

struct AdhkarWidget: Widget {
  var body: some WidgetConfiguration {
    let text = NativeText.current
    return StaticConfiguration(
      kind: "adhkar", provider: MomentProvider(includesAfterPrayer: true)
    ) { entry in
      AdhkarWidgetView(date: entry.date)
        .containerBackground(for: .widget) { WidgetStyle.background }
    }
    .configurationDisplayName(Text(verbatim: text("adhkar_widget_label")))
    .description(Text(verbatim: text("widget_play_all")))
    .supportedFamilies([.systemMedium, .systemLarge])
  }
}

private struct AdhkarWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let date: Date

  var body: some View {
    let state = AdhkarWidgetState.current(.current, now: date)
    let size = SharedStore.defaults.double(forKey: AdhkarWidgetState.fontSizeKey)
    let snapshot = AdhkarSnapshot(
      state: state, text: .current, appFontSize: size == 0 ? 26 : size)
    AdhkarView(snapshot: snapshot, isLarge: family == .systemLarge) { mode, pill in
      Button(intent: ChooseAdhkarIntent(mode: mode)) { pill }.buttonStyle(.plain)
    } stepButton: { step, label in
      Button(intent: StepAdhkarIntent(step: step)) { label }
        .buttonStyle(.plain)
        .accessibilityLabel(
          Text(verbatim: snapshot.text(step < 0 ? "widget_previous" : "widget_next")))
    }
  }
}

struct ChooseAdhkarIntent: AppIntent {
  static let title: LocalizedStringResource = "Choose adhkar"
  static let isDiscoverable = false

  @Parameter(title: "Time of day") var mode: String

  init() {}
  init(mode: AdhkarMode) { self.mode = mode.rawValue }

  func perform() async throws -> some IntentResult {
    AdhkarWidgetState(
      mode: AdhkarMode(rawValue: mode) ?? .morning, modeWasChosen: true, index: 0,
      changedAt: Date()
    ).save()
    return .result()
  }
}

struct StepAdhkarIntent: AppIntent {
  static let title: LocalizedStringResource = "Next or previous dua"
  static let isDiscoverable = false

  @Parameter(title: "Step") var step: Int

  init() {}
  init(step: Int) { self.step = step }

  func perform() async throws -> some IntentResult {
    let now = Date()
    var state = AdhkarWidgetState.current(.current, now: now)
    let count = max(1, AdhkarLibrary.entries(for: state.mode).count)
    state.index = (state.index + step + count) % count
    state.changedAt = now
    state.save()
    return .result()
  }
}
