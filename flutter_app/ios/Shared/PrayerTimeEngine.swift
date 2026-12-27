import Foundation

enum AdhkarMode: String, Codable, CaseIterable {
  case morning, afterPrayer, evening
}

/// Where and how prayer times are calculated, as chosen in the app.
struct PrayerConfig: Codable, Equatable {
  var lat = 21.4225
  var lng = 39.8262
  var utcOffset = 3.0
  var useDeviceTimeZone = false
  var cityLabel = ""
  var method = "ummAlQura"
  var madhab = "shafi"
  /// Minutes the user added to Fajr, Dhuhr, Asr, Maghrib and Isha.
  var adjustments = [0, 0, 0, 0, 0]
  /// Days the user added to the calculated Hijri date.
  var hijriAdjustment = 0

  private static let key = "prayer_config"

  static var current: PrayerConfig { SharedStore.load(PrayerConfig.self, from: key) ?? .init() }

  func save() { SharedStore.save(self, as: Self.key) }

  var shortCity: String {
    let city = cityLabel.isEmpty ? NativeText.current("default_city") : cityLabel
    return city.components(separatedBy: "·")[0].trimmingCharacters(in: .whitespaces)
  }

  func utcOffsetHours(at date: Date) -> Double {
    useDeviceTimeZone ? Double(TimeZone.current.secondsFromGMT(for: date)) / 3600 : utcOffset
  }
}

struct PrayerDay {
  let year: Int
  let month: Int
  let day: Int
  let hijri: (year: Int, month: Int, day: Int)
  /// Minutes from midnight in the city: Fajr, Dhuhr, Asr, Maghrib, Isha.
  let minutes: [Int]
  let dates: [Date]
}

/// Offline prayer times and Hijri dates. The same calculation as
/// PrayerTimeEngine.kt on Android and PrayerCalculator in the app;
/// prayer_times.json in RunnerTests holds them together.
enum PrayerTimeEngine {
  static let afterPrayerWindow: TimeInterval = 25 * 60

  private static let utc: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    return calendar
  }()

  /// The prayers of the city's calendar day that `now` falls on, plus `offset` days.
  static func day(_ config: PrayerConfig, offset: Int = 0, now: Date) -> PrayerDay {
    let tz = config.utcOffsetHours(at: now.addingTimeInterval(Double(offset) * 86400))
    let nowTz = config.utcOffsetHours(at: now)
    let midnight = utc.startOfDay(for: now.addingTimeInterval(nowTz * 3600))
    let start = utc.date(byAdding: .day, value: offset, to: midnight)!
    let parts = utc.dateComponents([.year, .month, .day], from: start)
    let (year, month, day) = (parts.year!, parts.month!, parts.day!)
    let hijri = hijriDate(year, month, day, adjustment: config.hijriAdjustment)
    let calculated = minutes(
      year: year, month: month, day: day, tz: tz, hijriMonth: hijri.month, config: config
    )
    let adjusted = zip(calculated, config.adjustments).map { $0 + $1 }
    return PrayerDay(
      year: year, month: month, day: day, hijri: hijri, minutes: adjusted,
      dates: adjusted.map { start.addingTimeInterval(Double($0) * 60 - tz * 3600) }
    )
  }

  /// The prayer day that this moment belongs to. In northern summers Isha can
  /// fall after midnight and Fajr just before it, so yesterday lasts until its
  /// Isha is over and tomorrow starts at its Fajr.
  static func activeDay(_ config: PrayerConfig, now: Date) -> PrayerDay {
    let yesterday = day(config, offset: -1, now: now)
    if now < yesterday.dates[4].addingTimeInterval(afterPrayerWindow) { return yesterday }
    let tomorrow = day(config, offset: 1, now: now)
    if now >= tomorrow.dates[0] { return tomorrow }
    return day(config, now: now)
  }

  /// Every prayer after `now`, in order.
  static func upcoming(
    _ config: PrayerConfig, now: Date, days: Int
  ) -> [(prayer: Int, date: Date)] {
    (-1...days)
      .flatMap { offset in day(config, offset: offset, now: now).dates.enumerated() }
      .filter { $0.element > now }
      .map { (prayer: $0.offset, date: $0.element) }
      .sorted { $0.date < $1.date }
  }

  static func adhkarMode(_ config: PrayerConfig, now: Date) -> AdhkarMode {
    let times = activeDay(config, now: now).dates
    if times.contains(where: { now >= $0 && now < $0.addingTimeInterval(afterPrayerWindow) }) {
      return .afterPrayer
    }
    if now < times[0] || now >= times[4] { return .evening }
    return now < times[1] ? .morning : .afterPrayer
  }

  static func hijriDate(
    _ y: Int, _ m: Int, _ d: Int, adjustment: Int
  ) -> (year: Int, month: Int, day: Int) {
    let a = (m - 14) / 12
    let jd =
      (1461 * (y + 4800 + a)) / 4 + (367 * (m - 2 - 12 * a)) / 12
      - (3 * ((y + 4900 + a) / 100)) / 4 + d - 32075 + adjustment
    var l = jd - 1948440 + 10632
    let n = (l - 1) / 10631
    l = l - 10631 * n + 354
    let j1 = ((10985 - l) / 5316) * ((50 * l) / 17719)
    let j2 = (l / 5670) * ((43 * l) / 15238)
    let j = j1 + j2
    let l1 = ((30 - j) / 15) * ((17719 * j) / 50)
    let l2 = (j / 16) * ((15238 * j) / 43)
    l = l - l1 - l2 + 29
    let month = (24 * l) / 709
    return (30 * n + j - 30, month, l - (709 * month) / 24)
  }

  // MARK: - Sun

  private static func rad(_ d: Double) -> Double { d * .pi / 180 }
  private static func deg(_ r: Double) -> Double { r * 180 / .pi }

  private static func wrap(_ value: Double, _ size: Double) -> Double {
    let r = value.truncatingRemainder(dividingBy: size)
    return r < 0 ? r + size : r
  }

  private static func julianDate(_ year: Int, _ month: Int, _ day: Int) -> Double {
    let y = Double(month <= 2 ? year - 1 : year)
    let m = Double(month <= 2 ? month + 12 : month)
    let a = floor(y / 100)
    let b = 2 - a + floor(a / 4)
    return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + Double(day) + b - 1524.5
  }

  private static func sun(_ jd: Double) -> (decl: Double, eqt: Double) {
    let d = jd - 2451545
    let g = wrap(357.529 + 0.98560028 * d, 360)
    let q = wrap(280.459 + 0.98564736 * d, 360)
    let l = wrap(q + 1.915 * sin(rad(g)) + 0.020 * sin(rad(2 * g)), 360)
    let e = 23.439 - 0.00000036 * d
    let ra = deg(atan2(cos(rad(e)) * sin(rad(l)), cos(rad(l)))) / 15
    var eqt = q / 15 - wrap(ra, 24)
    if eqt > 12 { eqt -= 24 }
    if eqt < -12 { eqt += 24 }
    return (deg(asin(sin(rad(e)) * sin(rad(l)))), eqt)
  }

  private static func minutes(
    year: Int, month: Int, day: Int, tz: Double, hijriMonth: Int, config: PrayerConfig
  ) -> [Int] {
    let fajrAngle: Double
    switch config.method {
    case "egypt": fajrAngle = 19.5
    case "isna": fajrAngle = 15
    case "kemenag": fajrAngle = 20
    case "mwl", "karachi", "diyanet": fajrAngle = 18
    default: fajrAngle = 18.5
    }
    // None for Umm al-Qura, where Isha is a fixed time after Maghrib.
    let ishaAngle: Double?
    switch config.method {
    case "ummAlQura": ishaAngle = nil
    case "egypt": ishaAngle = 17.5
    case "karachi", "kemenag": ishaAngle = 18
    case "isna": ishaAngle = 15
    default: ishaAngle = 17
    }
    let shadow = config.madhab == "hanafi" ? 2.0 : 1.0
    let lat = config.lat
    let jd = julianDate(year, month, day)

    func noon(_ near: Double) -> Double {
      12 + tz - config.lng / 15 - sun(jd + (near - tz) / 24).eqt
    }
    func hourAngle(_ near: Double, _ altitude: Double) -> Double? {
      let decl = sun(jd + (near - tz) / 24).decl
      let denominator = cos(rad(lat)) * cos(rad(decl))
      if abs(denominator) < 1e-9 { return nil }
      let c = (sin(rad(altitude)) - sin(rad(lat)) * sin(rad(decl))) / denominator
      return c < -1 || c > 1 ? nil : deg(acos(c)) / 15
    }

    var fajr = 5.0, sunrise = 6.0, dhuhr = 12.0, asr = 15.0, maghrib = 18.0, isha = 19.5
    for _ in 0..<2 {
      dhuhr = noon(dhuhr)
      sunrise = noon(sunrise) - (hourAngle(sunrise, -0.8333) ?? 6)
      maghrib = noon(maghrib) + (hourAngle(maghrib, -0.8333) ?? 6)

      let decl = sun(jd + (asr - tz) / 24).decl
      let asrAltitude = deg(atan(1 / (shadow + tan(abs(rad(lat) - rad(decl))))))
      asr = noon(asr) + (hourAngle(asr, asrAltitude) ?? 3.5)

      let night = wrap(sunrise - maghrib, 24)
      if let angle = hourAngle(fajr, -fajrAngle) {
        fajr = noon(fajr) - angle
      } else {
        fajr = sunrise - night * fajrAngle / 60
      }
      if let ishaAngle {
        if let angle = hourAngle(isha, -ishaAngle) {
          isha = noon(isha) + angle
        } else {
          isha = maghrib + night * ishaAngle / 60
        }
      } else {
        isha = maghrib + (hijriMonth == 9 ? 2 : 1.5)
      }
    }
    // Dhuhr and Maghrib are a minute later, to be safely past noon and sunset.
    return [fajr * 60, dhuhr * 60 + 1, asr * 60, maghrib * 60 + 1, isha * 60]
      .map { Int(($0 + 0.5).rounded(.down)) }
  }
}
