import Foundation

struct AzanConfig: Codable {
  var enabled = false
  var prayers = [true, true, true, true, true]
  /// Minutes before each prayer to remind, or 0 for no reminder.
  var preMinutes = 0
  var muadhin = "makkah"
}

struct AdhkarReminderConfig: Codable {
  struct Time: Codable {
    var enabled = false
    var hour: Int
    var minute: Int
  }
  var morning = Time(hour: 6, minute: 0)
  var evening = Time(hour: 17, minute: 0)
  var friday = false
}

struct KhatmaConfig: Codable {
  var enabled = false
  var hour = 20
  var minute = 0
  /// The day of the khatma on `savedAt`, which the texts below belong to.
  var dayNumber = 1
  var totalDays = 30
  var targetPlace = ""
  var remaining = ""
  var todayDone = false
  var savedAt = Date()
}

struct FastingConfig: Codable {
  var hour = 20
  var minute = 0
  /// Lines such as "2027-02-08 weekly", in order: the day of the fast and its
  /// kind. The app works them out more than a year ahead.
  var fasts: [String] = []
}

struct PlannedNotification {
  enum Moment {
    case at(Date)
    /// Hour, minute and perhaps weekday, on the phone's own clock.
    case every(DateComponents)
  }

  let title: String
  let body: String
  let moment: Moment
  /// The part of the app that a tap opens.
  let link: String
  var sound: String?
  var isUrgent = false
}

/// iOS keeps at most 64 alerts waiting for an app and does not let it run at
/// prayer time to set the next one, so the coming days are set in advance and
/// set again whenever the app opens or is refreshed in the background.
enum NotificationPlan {
  static let limit = 64
  /// Left free for the two "test" buttons.
  static let slots = limit - 2
  private static let khatmaDays = 7
  /// Fasting reminders that go before the azan. More are set if there is room.
  private static let sureFasts = 4

  static func azanLink(_ date: Date) -> String { "azan@\(Int(date.timeIntervalSince1970))" }

  static func build(
    now: Date,
    prayer: PrayerConfig,
    azan: AzanConfig,
    adhkar: AdhkarReminderConfig,
    khatma: KhatmaConfig?,
    fasting: FastingConfig = .init(),
    text: NativeText,
    calendar: Calendar = .current
  ) -> [PlannedNotification] {
    var plan = adhkarReminders(adhkar, text)
    if let khatma { plan += khatmaReminders(khatma, now: now, text, calendar) }
    let fasts = fastingReminders(fasting, now: now, text, calendar)
    plan += fasts.prefix(sureFasts)
    plan += prayerAlerts(
      now: now, prayer: prayer, azan: azan, text: text, room: slots - plan.count
    )
    plan += fasts.dropFirst(sureFasts).prefix(slots - plan.count)
    return plan
  }

  private static func adhkarReminders(
    _ config: AdhkarReminderConfig, _ text: NativeText
  ) -> [PlannedNotification] {
    var out: [PlannedNotification] = []
    if config.morning.enabled {
      out.append(
        PlannedNotification(
          title: text("morning_title"), body: text("reminder_morning_body"),
          moment: .every(
            DateComponents(hour: config.morning.hour, minute: config.morning.minute)),
          link: "adhkar_morning"))
    }
    if config.evening.enabled {
      out.append(
        PlannedNotification(
          title: text("evening_title"), body: text("reminder_evening_body"),
          moment: .every(
            DateComponents(hour: config.evening.hour, minute: config.evening.minute)),
          link: "adhkar_evening"))
    }
    if config.friday {
      out.append(
        PlannedNotification(
          title: text("reminder_friday_title"), body: text("reminder_friday_body"),
          moment: .every(DateComponents(hour: 10, minute: 0, weekday: 6)),
          link: "duas"))
    }
    return out
  }

  private static func khatmaReminders(
    _ config: KhatmaConfig, now: Date, _ text: NativeText, _ calendar: Calendar
  ) -> [PlannedNotification] {
    guard config.enabled else { return [] }
    let savedDay = calendar.startOfDay(for: config.savedAt)
    let today = calendar.startOfDay(for: now)
    return (0..<khatmaDays).compactMap { offset in
      guard
        let day = calendar.date(byAdding: .day, value: offset, to: today),
        let date = calendar.date(
          bySettingHour: config.hour, minute: config.minute, second: 0, of: day),
        date > now.addingTimeInterval(5)
      else { return nil }
      let sinceSaved = calendar.dateComponents([.day], from: savedDay, to: day).day ?? 0
      let number = config.dayNumber + sinceSaved
      if number > config.totalDays || (sinceSaved == 0 && config.todayDone) { return nil }
      // Today's target is known; later ones depend on what is read until then.
      let body: String
      if sinceSaved > 0 || config.targetPlace.isEmpty {
        body = text("khatma_notif_body_generic")
      } else if config.remaining.isEmpty {
        body = text("khatma_notif_body_target", config.targetPlace)
      } else {
        body = text("khatma_notif_body_full", config.targetPlace, config.remaining)
      }
      return PlannedNotification(
        title: text("khatma_notif_title", number, config.totalDays), body: body,
        moment: .at(date), link: "quran")
    }
  }

  /// On the evening before each fast.
  private static func fastingReminders(
    _ config: FastingConfig, now: Date, _ text: NativeText, _ calendar: Calendar
  ) -> [PlannedNotification] {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = calendar.timeZone
    return config.fasts.compactMap { line in
      let parts = line.split(whereSeparator: { $0 == "-" || $0 == " " })
      guard
        parts.count == 4,
        let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
        let date = gregorian.date(
          from: DateComponents(
            year: year, month: month, day: day - 1, hour: config.hour, minute: config.minute)),
        date > now.addingTimeInterval(5)
      else { return nil }
      var kind = String(parts[3])
      if kind == "weekly" {
        // The evening before Monday is a Sunday, which is weekday 1.
        kind = gregorian.component(.weekday, from: date) == 1 ? "monday" : "thursday"
      }
      let title = text("fasting_title_\(kind)")
      if title.isEmpty { return nil }
      return PlannedNotification(
        title: title, body: text(kind == "arafah" ? "fasting_body_arafah" : "fasting_body"),
        moment: .at(date), link: "hijri")
    }
  }

  private static func prayerAlerts(
    now: Date, prayer: PrayerConfig, azan: AzanConfig, text: NativeText, room: Int
  ) -> [PlannedNotification] {
    guard azan.enabled || azan.preMinutes > 0 else { return [] }
    var alerts: [(date: Date, alert: PlannedNotification)] = []
    let soon = now.addingTimeInterval(10)
    for (index, date) in PrayerTimeEngine.upcoming(prayer, now: soon, days: room)
    where azan.prayers.indices.contains(index) && azan.prayers[index] {
      let name = text.item("prayer_names", index)
      let early = date.addingTimeInterval(Double(-azan.preMinutes) * 60)
      if azan.preMinutes > 0, early > soon {
        alerts.append(
          (
            early,
            PlannedNotification(
              title: text("pre_prayer_notif_title", name),
              body: text("pre_prayer_notif_body", azan.preMinutes, name),
              moment: .at(early), link: "qibla", isUrgent: true)
          ))
      }
      if azan.enabled {
        alerts.append(
          (
            date,
            PlannedNotification(
              title: text("azan_notif_title", name),
              body: text("azan_notif_body", text("muadhin_\(azan.muadhin)")),
              moment: .at(date), link: azanLink(date),
              sound: "azan_\(azan.muadhin).caf", isUrgent: true)
          ))
      }
    }
    // One place is for the warning that the alerts are about to run out.
    let kept = alerts.sorted { $0.date < $1.date }.prefix(max(0, room - 1))
    guard let last = kept.last else { return [] }
    let warning = PlannedNotification(
      title: text("azan_ending_title"), body: text("azan_ending_body"),
      moment: .at(last.date.addingTimeInterval(-86400)), link: "today")
    return kept.map(\.alert) + [warning]
  }
}
