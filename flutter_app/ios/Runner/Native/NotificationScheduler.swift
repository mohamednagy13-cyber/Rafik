import BackgroundTasks
import UIKit
import UserNotifications

/// Keeps the phone's waiting alerts in line with the settings in the app.
final class NotificationScheduler {
  static let shared = NotificationScheduler()
  private static let refreshTask = "com.umrahduas.umrahDuas.refresh"
  private static let testId = "rafik-test"
  private static let slotIds = (0..<NotificationPlan.slots).map { "rafik-\($0)" }

  private let center = UNUserNotificationCenter.current()
  private var pending: DispatchWorkItem?

  private init() {}

  /// Call before the app has finished launching.
  func start() {
    BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.refreshTask, using: .main) {
      task in
      self.askForBackgroundRefresh()
      self.reschedule { task.setTaskCompleted(success: true) }
    }
    let notifications = NotificationCenter.default
    notifications.addObserver(
      forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
    ) { _ in self.rescheduleSoon() }
    notifications.addObserver(
      forName: UIApplication.significantTimeChangeNotification, object: nil, queue: .main
    ) { _ in self.rescheduleSoon() }
    notifications.addObserver(
      forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
    ) { _ in self.askForBackgroundRefresh() }
  }

  private func askForBackgroundRefresh() {
    let request = BGAppRefreshTaskRequest(identifier: Self.refreshTask)
    request.earliestBeginDate = Date().addingTimeInterval(12 * 3600)
    try? BGTaskScheduler.shared.submit(request)
  }

  /// The app sends several settings at once when it opens; they become one change.
  func rescheduleSoon() {
    pending?.cancel()
    let work = DispatchWorkItem { self.reschedule {} }
    pending = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
  }

  private func reschedule(done: @escaping () -> Void) {
    let plan = NotificationPlan.build(
      now: Date(),
      prayer: .current,
      azan: SharedStore.load(AzanConfig.self, from: "azan") ?? .init(),
      adhkar: SharedStore.load(AdhkarReminderConfig.self, from: "adhkar_reminders") ?? .init(),
      khatma: SharedStore.load(KhatmaConfig.self, from: "khatma"),
      fasting: SharedStore.load(FastingConfig.self, from: "fasting") ?? .init(),
      text: .current
    )
    center.removePendingNotificationRequests(withIdentifiers: Self.slotIds)
    let group = DispatchGroup()
    for (id, planned) in zip(Self.slotIds, plan) {
      group.enter()
      center.add(request(id, planned)) { _ in group.leave() }
    }
    group.notify(queue: .main, execute: done)
  }

  private func request(_ id: String, _ planned: PlannedNotification) -> UNNotificationRequest {
    let trigger: UNNotificationTrigger
    switch planned.moment {
    case .every(let components):
      trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
    case .at(let date):
      // In UTC, so that the alert keeps its moment if the phone changes time zone.
      var utc = Calendar(identifier: .gregorian)
      utc.timeZone = TimeZone(secondsFromGMT: 0)!
      var components = utc.dateComponents(
        [.year, .month, .day, .hour, .minute, .second], from: date)
      components.calendar = utc
      components.timeZone = utc.timeZone
      trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
    }
    return UNNotificationRequest(identifier: id, content: content(planned), trigger: trigger)
  }

  private func content(_ planned: PlannedNotification) -> UNNotificationContent {
    let content = UNMutableNotificationContent()
    content.title = planned.title
    content.body = planned.body
    content.sound =
      planned.sound.map { UNNotificationSound(named: UNNotificationSoundName($0)) } ?? .default
    content.interruptionLevel = planned.isUrgent ? .timeSensitive : .active
    content.userInfo = ["link": planned.link]
    return content
  }

  // MARK: - Permission and tests

  func askPermission() {
    center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
  }

  func testAzan(muadhin: String) {
    let text = NativeText.current
    test(
      PlannedNotification(
        title: text("azan_test_title"),
        body: text("azan_notif_body", text("muadhin_\(muadhin)")),
        moment: .at(Date()), link: "qibla", sound: "azan_\(muadhin).caf", isUrgent: true),
      after: 5)
  }

  func testReminder() {
    let text = NativeText.current
    test(
      PlannedNotification(
        title: text("reminder_test_title"), body: text("reminder_test_body"),
        moment: .at(Date()), link: "today"),
      after: 1)
  }

  private func test(_ planned: PlannedNotification, after seconds: TimeInterval) {
    center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
      if granted {
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        self.center.add(
          UNNotificationRequest(
            identifier: Self.testId, content: self.content(planned), trigger: trigger))
      } else {
        // iOS asks only once. After a "no", only the Settings app can allow it.
        DispatchQueue.main.async {
          if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
          }
        }
      }
    }
  }

  /// Taking an alert off the screen also stops its sound.
  func stopAzan() {
    center.removePendingNotificationRequests(withIdentifiers: [Self.testId])
    center.getDeliveredNotifications { delivered in
      let ids = delivered.filter { $0.request.content.interruptionLevel == .timeSensitive }
        .map(\.request.identifier)
      self.center.removeDeliveredNotifications(withIdentifiers: ids)
    }
  }
}
