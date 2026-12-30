import SwiftUI
import XCTest

/// The shared code and the widget views are built into this target as well, so
/// nothing is imported from the app.
final class PrayerTimeTests: XCTestCase {
  private struct Row: Decodable {
    let city: String
    let date: [Int]
    let lat: Double
    let lng: Double
    let utcOffset: Double
    let method: String
    let madhab: String
    let hijri: [Int]
    let minutes: [Int]
  }

  func testMatchesTheAppToTheMinute() throws {
    let url = try XCTUnwrap(
      BundleMarker.bundle.url(forResource: "prayer_times", withExtension: "json"))
    let rows = try JSONDecoder().decode([Row].self, from: Data(contentsOf: url))
    XCTAssertGreaterThan(rows.count, 100)
    for row in rows {
      var config = PrayerConfig()
      (config.lat, config.lng, config.utcOffset) = (row.lat, row.lng, row.utcOffset)
      (config.method, config.madhab) = (row.method, row.madhab)
      let noon = date(row.date[0], row.date[1], row.date[2], 12, offset: row.utcOffset)
      let day = PrayerTimeEngine.day(config, now: noon)
      let name = "\(row.city) \(row.date) \(row.madhab)"
      XCTAssertEqual([day.year, day.month, day.day], row.date, name)
      XCTAssertEqual([day.hijri.year, day.hijri.month, day.hijri.day], row.hijri, name)
      XCTAssertEqual(day.minutes, row.minutes, name)
    }
  }

  func testTheUsersMinutesAreAdded() {
    let now = date(2026, 12, 27, 12)
    var config = PrayerConfig()
    let before = PrayerTimeEngine.day(config, now: now)
    config.adjustments = [2, 0, -3, 0, 5]
    let after = PrayerTimeEngine.day(config, now: now)
    XCTAssertEqual(zip(after.minutes, before.minutes).map { $0 - $1 }, [2, 0, -3, 0, 5])
  }

  func testAdhkarFollowThePrayers() {
    let config = PrayerConfig()
    let day = PrayerTimeEngine.day(config, now: date(2026, 12, 27, 12))
    func mode(_ prayer: Int, _ minutes: Double) -> AdhkarMode {
      PrayerTimeEngine.adhkarMode(config, now: day.dates[prayer].addingTimeInterval(minutes * 60))
    }
    XCTAssertEqual(mode(0, -5), .evening)
    XCTAssertEqual(mode(0, 5), .afterPrayer)
    XCTAssertEqual(mode(0, 30), .morning)
    XCTAssertEqual(mode(2, 60), .afterPrayer)
    XCTAssertEqual(mode(4, 30), .evening)
  }
}

final class NotificationPlanTests: XCTestCase {
  private let now = date(2026, 12, 27, 12)
  private let text = NativeText(code: "en")

  private func plan(
    _ azan: AzanConfig, _ adhkar: AdhkarReminderConfig = .init(), _ khatma: KhatmaConfig? = nil
  ) -> [PlannedNotification] {
    NotificationPlan.build(
      now: now, prayer: .init(), azan: azan, adhkar: adhkar, khatma: khatma, text: text,
      calendar: makkah)
  }

  private func moment(_ alert: PlannedNotification) -> Date {
    if case .at(let date) = alert.moment { return date }
    return .distantPast
  }

  func testNothingIsPlannedUntilTheUserAsks() {
    XCTAssertTrue(plan(.init()).isEmpty)
  }

  func testAzanForManyDaysWithinTheLimitOfIOS() {
    var adhkar = AdhkarReminderConfig()
    adhkar.morning.enabled = true
    adhkar.evening.enabled = true
    adhkar.friday = true
    let khatma = KhatmaConfig(enabled: true, dayNumber: 3, targetPlace: "x", savedAt: now)
    let all = plan(AzanConfig(enabled: true, preMinutes: 10), adhkar, khatma)
    XCTAssertEqual(all.count, NotificationPlan.slots)
    XCTAssertLessThan(all.count, NotificationPlan.limit)

    let azan = all.filter { $0.sound != nil }
    XCTAssertGreaterThanOrEqual(azan.count, 25, "at least five days")
    XCTAssertEqual(azan.map(moment), azan.map(moment).sorted())
    XCTAssertTrue(azan.allSatisfy { moment($0) > now && $0.sound == "azan_makkah.caf" })
    XCTAssertEqual(azan[0].title, "Time for \(next) Prayer")

    let warning = all.last
    XCTAssertEqual(warning?.title, "Open Rafiqy to keep the azan going")
    XCTAssertLessThan(moment(all[all.count - 1]), moment(azan[azan.count - 1]))
  }

  private var next: String {
    let index = PrayerTimeEngine.upcoming(.init(), now: now, days: 1)[0].prayer
    return text.item("prayer_names", index)
  }

  func testOnlyTheChosenPrayers() {
    let azan = AzanConfig(enabled: true, prayers: [true, false, false, false, false])
    let alerts = plan(azan).filter { $0.sound != nil }
    XCTAssertFalse(alerts.isEmpty)
    XCTAssertTrue(alerts.allSatisfy { $0.title.contains("Fajr") })
  }

  func testKhatmaSkipsTodayOnceItIsDone() {
    let khatma = KhatmaConfig(
      enabled: true, dayNumber: 29, totalDays: 30, targetPlace: "Al-Mulk 67:1", savedAt: now)
    let open = plan(.init(), .init(), khatma)
    XCTAssertEqual(open.count, 2, "it ends on day 30")
    XCTAssertTrue(open[0].body.contains("Al-Mulk"))
    XCTAssertTrue(open[1].title.contains("30"))
    XCTAssertFalse(open[1].body.contains("Al-Mulk"))

    var done = khatma
    done.todayDone = true
    XCTAssertEqual(plan(.init(), .init(), done).count, 1)
  }

  func testFastingRemindersComeTheEveningBefore() {
    let fasting = FastingConfig(
      hour: 20, minute: 30,
      fasts: [
        "2026-12-27 weekly", "2026-12-28 weekly", "2026-12-31 weekly", "2027-01-01 white",
        "2027-05-15 arafah", "2027-05-16 unknown",
      ])
    func build(_ azan: AzanConfig, _ fasting: FastingConfig) -> [PlannedNotification] {
      NotificationPlan.build(
        now: now, prayer: .init(), azan: azan, adhkar: .init(), khatma: nil, fasting: fasting,
        text: text, calendar: makkah)
    }
    let alerts = build(.init(), fasting)
    XCTAssertEqual(
      alerts.map(\.title),
      [
        "Tomorrow is Monday, a recommended fast", "Tomorrow is Thursday, a recommended fast",
        "Tomorrow is one of the white days", "Tomorrow is the Day of Arafah",
      ])
    XCTAssertEqual(moment(alerts[0]), date(2026, 12, 27, 20).addingTimeInterval(30 * 60))
    XCTAssertEqual(moment(alerts[2]), date(2026, 12, 31, 20).addingTimeInterval(30 * 60))
    XCTAssertTrue(alerts[3].body.contains("Hajj"))
    XCTAssertTrue(alerts.allSatisfy { $0.link == "hijri" })

    let many = FastingConfig(fasts: (0..<100).map { "2027-02-\($0 % 28 + 1) white" })
    XCTAssertEqual(build(.init(), many).count, NotificationPlan.slots)
    let both = build(AzanConfig(enabled: true), many)
    XCTAssertEqual(both.count, NotificationPlan.slots)
    XCTAssertEqual(both.filter { $0.link == "hijri" }.count, 4)
  }

  func testTheAppHasEveryAzanSound() {
    for voice in ["makkah", "madinah", "alafasy", "abdulbasit", "rifat"] {
      XCTAssertNotNil(Bundle.main.url(forResource: "azan_\(voice)", withExtension: "caf"), voice)
      XCTAssertFalse(text("muadhin_\(voice)").isEmpty)
    }
  }
}

final class WidgetTests: XCTestCase {
  func testAdhkarAreReadFromTheAppsOwnFile() {
    for mode in AdhkarMode.allCases {
      XCTAssertGreaterThan(AdhkarLibrary.entries(for: mode).count, 3)
    }
    let first = AdhkarLibrary.entries(for: .morning)[0].title
    XCTAssertEqual(AdhkarLibrary.title(first, language: "ar"), first)
    XCTAssertTrue(AdhkarLibrary.title(first, language: "en").hasPrefix("1. "))
    let english = AdhkarLibrary.title(first, language: "en")
    for code in NativeText.languages where code != "ar" {
      let title = AdhkarLibrary.title(first, language: code)
      XCTAssertTrue(title.hasPrefix("1. "), code)
      if code != "en" { XCTAssertNotEqual(title, english, code) }
    }
  }

  func testAChoiceLastsUntilTheNextPrayer() {
    let config = PrayerConfig()
    let day = PrayerTimeEngine.day(config, now: date(2026, 12, 27, 12))
    let morning = day.dates[0].addingTimeInterval(3600)
    AdhkarWidgetState(mode: .evening, modeWasChosen: true, index: 4, changedAt: morning).save()
    let soon = AdhkarWidgetState.current(config, now: morning.addingTimeInterval(600))
    XCTAssertEqual(soon.mode, .evening)
    XCTAssertEqual(soon.index, 4)
    let later = AdhkarWidgetState.current(config, now: day.dates[1].addingTimeInterval(60))
    XCTAssertEqual(later.mode, .afterPrayer)
    XCTAssertEqual(later.index, 0)
  }

  /// Draws the widgets to /tmp/rafik-widgets on the Mac, to look at them.
  @MainActor func testWidgetsCanBeDrawn() throws {
    let folder = URL(fileURLWithPath: "/tmp/rafik-widgets")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let medium = CGSize(width: 338, height: 158)
    var config = PrayerConfig()
    for code in NativeText.languages {
      let text = NativeText(code: code)
      config.cityLabel = text("default_city")
      let prayers = PrayerSnapshot(config: config, text: text, now: Date())
      let photo = PrayerPhoto(prayer: prayers.nextIndex)
      try draw(PrayerDayView(snapshot: prayers), medium, folder, "prayer-medium-\(code)", on: photo)
      try draw(
        NextPrayerView(snapshot: prayers), CGSize(width: 158, height: 158), folder,
        "prayer-small-\(code)", on: photo)
      for (name, size) in [("medium", medium), ("large", CGSize(width: 338, height: 354))] {
        let state = AdhkarWidgetState(
          mode: .morning, modeWasChosen: true, index: 4, changedAt: Date())
        let adhkar = AdhkarSnapshot(state: state, text: text, appFontSize: 26)
        let view = AdhkarView(snapshot: adhkar, isLarge: name == "large") { _, pill in
          pill
        } stepButton: { _, label in
          label
        }
        try draw(view, size, folder, "adhkar-\(name)-\(code)")
      }
    }
  }

  @MainActor private func draw(
    _ view: some View, _ size: CGSize, _ folder: URL, _ name: String,
    on ground: some View = WidgetStyle.background
  ) throws {
    let renderer = ImageRenderer(
      content: view.padding(16).frame(width: size.width, height: size.height)
        .background(ground)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous)))
    renderer.scale = 2
    let png = try XCTUnwrap(renderer.uiImage?.pngData())
    try png.write(to: folder.appendingPathComponent("\(name).png"))
  }
}

private let makkah: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(secondsFromGMT: 3 * 3600)!
  return calendar
}()

private func date(
  _ year: Int, _ month: Int, _ day: Int, _ hour: Int, offset: Double = 3
) -> Date {
  var calendar = makkah
  calendar.timeZone = TimeZone(secondsFromGMT: Int(offset * 3600))!
  return calendar.date(
    from: DateComponents(year: year, month: month, day: day, hour: hour))!
}
