import Flutter
import UIKit
import WidgetKit

/// The iPhone side of AndroidWidgetReminderService and BackupFiles in Dart. It
/// answers the same calls as MainActivity.kt on Android.
final class NativeBridge {
  static let shared = NativeBridge()

  private var channel: FlutterMethodChannel?
  private var isListening = false
  private var waitingLink: String?
  private var waitingHandoff: [String: Any]?
  private let files = FileExchange()
  private let heading = HeadingStream()

  private init() {}

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.umrahduas/native_android", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    self.channel = channel
    FlutterEventChannel(name: "com.umrahduas/heading", binaryMessenger: messenger)
      .setStreamHandler(heading)
  }

  // MARK: - Taps on notifications and widgets

  func open(link: String) {
    var tab = link
    if link.hasPrefix("azan@") {
      // The full azan only while it is still the time for it.
      let moment = Double(link.dropFirst("azan@".count)) ?? 0
      let isNow = Date().timeIntervalSince1970 - moment < 10 * 60
      tab = isNow ? "azan" : "qibla"
    }
    if isListening {
      channel?.invokeMethod("onOpenTab", arguments: tab)
    } else {
      waitingLink = tab
    }
  }

  /// rafik://tab?name=today, or rafik://adhkar?mode=morning&index=3&play=1
  func open(url: URL) {
    guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return }
    func value(_ name: String) -> String? {
      parts.queryItems?.first { $0.name == name }?.value
    }
    guard parts.host == "adhkar" else {
      if let tab = value("name") { open(link: tab) }
      return
    }
    let mode = value("mode") ?? AdhkarMode.morning.rawValue
    let handoff: [String: Any] = [
      "wasPlaying": value("play") == "1",
      "isMorning": mode == AdhkarMode.morning.rawValue,
      "mode": mode,
      "index": Int(value("index") ?? "") ?? 0,
      "currentRep": 1,
    ]
    if isListening {
      channel?.invokeMethod("onWidgetHandoff", arguments: handoff)
    } else {
      waitingHandoff = handoff
    }
  }

  // MARK: - Calls from Dart

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    let scheduler = NotificationScheduler.shared
    func bool(_ key: String) -> Bool { args[key] as? Bool ?? false }
    func int(_ key: String, _ fallback: Int) -> Int { args[key] as? Int ?? fallback }
    func string(_ key: String) -> String { args[key] as? String ?? "" }

    switch call.method {
    case "consumePendingOpenTab":
      // Dart asks once it is ready to be told directly.
      isListening = true
      result(waitingLink)
      waitingLink = nil

    case "consumePendingWidgetHandoff":
      result(waitingHandoff)
      waitingHandoff = nil

    case "stopWidgetAutoplay":
      // The iPhone widget plays inside the app, never on its own.
      result(true)

    case "setLanguage":
      NativeText.saveLanguage(string("code"))
      refresh()
      result(true)

    case "openLink":
      guard let url = URL(string: string("uri")), ["tel", "https"].contains(url.scheme) else {
        result(false)
        return
      }
      UIApplication.shared.open(url) { result($0) }

    case "shareText":
      let text = string("text")
      result(!text.isEmpty && files.share([text], subject: string("subject")))

    case "shareImage":
      guard let png = args["png"] as? FlutterStandardTypedData else {
        result(false)
        return
      }
      result(files.shareImage(png.data, filename: args["filename"] as? String ?? "rafiqy.png"))

    case "saveTextFile":
      files.save(
        string("text"), filename: args["filename"] as? String ?? "rafiqy-backup.json",
        result: result)

    case "openTextFile":
      files.open(result: result)

    case "updateHomeWidget":
      WidgetCenter.shared.reloadAllTimelines()
      result(true)

    case "setWidgetFontSize":
      let size = args["fontSize"] as? Double ?? 26
      if SharedStore.defaults.double(forKey: AdhkarWidgetState.fontSizeKey) != size {
        SharedStore.defaults.set(size, forKey: AdhkarWidgetState.fontSizeKey)
        WidgetCenter.shared.reloadAllTimelines()
      }
      result(true)

    case "updatePrayerWidget":
      var config = PrayerConfig()
      config.lat = args["lat"] as? Double ?? config.lat
      config.lng = args["lng"] as? Double ?? config.lng
      config.utcOffset = args["utcOffset"] as? Double ?? config.utcOffset
      config.useDeviceTimeZone = bool("useDeviceTz")
      config.cityLabel = string("cityLabel")
      config.method = args["methodKey"] as? String ?? config.method
      config.madhab = args["madhabKey"] as? String ?? config.madhab
      if let minutes = args["adjustments"] as? [Int], minutes.count == 5 {
        config.adjustments = minutes
      }
      config.hijriAdjustment = int("hijriAdjustment", 0)
      config.save()
      refresh()
      result(true)

    case "scheduleReminders":
      var config = AdhkarReminderConfig()
      config.morning = .init(
        enabled: bool("morningEnabled"), hour: int("morningHour", 6),
        minute: int("morningMinute", 0))
      config.evening = .init(
        enabled: bool("eveningEnabled"), hour: int("eveningHour", 17),
        minute: int("eveningMinute", 0))
      config.friday = bool("fridayEnabled")
      SharedStore.save(config, as: "adhkar_reminders")
      if config.morning.enabled || config.evening.enabled || config.friday {
        scheduler.askPermission()
      }
      scheduler.rescheduleSoon()
      result(true)

    case "scheduleAzanReminders":
      var config = AzanConfig()
      config.enabled = bool("enabled")
      if let prayers = args["prayers"] as? [Bool], prayers.count == 5 {
        config.prayers = prayers
      }
      config.preMinutes = min(60, max(0, int("preMinutes", 0)))
      config.muadhin = args["muadhinId"] as? String ?? config.muadhin
      SharedStore.save(config, as: "azan")
      if config.enabled || config.preMinutes > 0 { scheduler.askPermission() }
      scheduler.rescheduleSoon()
      result(true)

    case "scheduleKhatmaReminder":
      var config = KhatmaConfig()
      config.enabled = bool("active") && bool("enabled")
      config.hour = min(23, max(0, int("hour", 20)))
      config.minute = min(59, max(0, int("minute", 0)))
      config.dayNumber = max(1, int("dayNumber", 1))
      config.totalDays = max(1, int("totalDays", 30))
      config.targetPlace = string("targetPlace")
      config.remaining = string("remainingJuzText")
      config.todayDone = bool("todayDone")
      SharedStore.save(config, as: "khatma")
      if config.enabled { scheduler.askPermission() }
      scheduler.rescheduleSoon()
      result(true)

    case "scheduleFastingReminders":
      var config = FastingConfig()
      config.hour = min(23, max(0, int("hour", 20)))
      config.minute = min(59, max(0, int("minute", 0)))
      config.fasts = args["fasts"] as? [String] ?? []
      SharedStore.save(config, as: "fasting")
      if !config.fasts.isEmpty { scheduler.askPermission() }
      scheduler.rescheduleSoon()
      result(true)

    case "testAzan":
      scheduler.testAzan(muadhin: args["muadhinId"] as? String ?? "makkah")
      result(true)

    case "stopAzan":
      scheduler.stopAzan()
      result(true)

    case "sendTestNotification":
      scheduler.testReminder()
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func refresh() {
    WidgetCenter.shared.reloadAllTimelines()
    NotificationScheduler.shared.rescheduleSoon()
  }
}
