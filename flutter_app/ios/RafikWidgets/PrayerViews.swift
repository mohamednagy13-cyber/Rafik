import SwiftUI

/// Everything the prayer widgets show at one moment.
struct PrayerSnapshot {
  let text: NativeText
  let hijri: String
  let gregorianAndCity: String
  let city: String
  /// Name, time and moment of the five prayers.
  let prayers: [(name: String, time: String, date: Date)]
  let nextIndex: Int
  let nextDate: Date

  var next: (name: String, time: String, date: Date) { prayers[nextIndex] }

  init(config: PrayerConfig, text: NativeText, now: Date) {
    self.text = text
    let today = PrayerTimeEngine.day(config, now: now)
    // Around midnight the prayers can still belong to yesterday.
    let active = PrayerTimeEngine.activeDay(config, now: now)
    city = config.shortCity
    hijri = text(
      "prayer_hijri_date", today.hijri.day,
      text.item("hijri_months", today.hijri.month - 1), today.hijri.year)
    gregorianAndCity =
      "\(today.day) \(text.item("gregorian_months", today.month - 1)) \(today.year) · \(city)"
    prayers = (0..<5).map {
      (text.item("prayer_names", $0), text.time(minutes: active.minutes[$0]), active.dates[$0])
    }
    // After Isha, the next one is tomorrow's Fajr.
    nextIndex = active.dates.firstIndex { $0 > now } ?? 0
    nextDate =
      PrayerTimeEngine.upcoming(config, now: now, days: 2).first?.date ?? active.dates[nextIndex]
  }
}

/// The whole day, for the medium size.
struct PrayerDayView: View {
  let snapshot: PrayerSnapshot

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: 1) {
          Text(snapshot.hijri)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(WidgetStyle.gold)
          Text(snapshot.gregorianAndCity)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(WidgetStyle.mist)
        }
        Spacer(minLength: 6)
        VStack(alignment: .trailing, spacing: 1) {
          Text(snapshot.text("prayer_next", snapshot.next.name))
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(WidgetStyle.cream)
          Text(snapshot.nextDate, style: .timer)
            .font(.system(size: 12, weight: .semibold).monospacedDigit())
            .multilineTextAlignment(.trailing)
            .foregroundStyle(WidgetStyle.gold)
            .frame(maxWidth: 70, alignment: .trailing)
        }
      }
      .lineLimit(1)
      .minimumScaleFactor(0.7)

      HStack(spacing: 5) {
        ForEach(0..<5, id: \.self) { i in
          let isNext = i == snapshot.nextIndex
          VStack(spacing: 4) {
            Text(snapshot.prayers[i].name)
              .font(.system(size: 11, weight: .bold))
              .foregroundStyle(isNext ? WidgetStyle.ink : WidgetStyle.mist)
            Text(snapshot.prayers[i].time)
              .font(.system(size: 12.5, weight: .bold).monospacedDigit())
              .foregroundStyle(isNext ? WidgetStyle.ink : .white)
          }
          .lineLimit(1)
          .minimumScaleFactor(0.6)
          .padding(.horizontal, 3)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .cell(active: isNext)
          .accessibilityElement(children: .combine)
        }
      }
    }
    .language(snapshot.text)
  }
}

/// Only the next prayer, for the small size.
struct NextPrayerView: View {
  let snapshot: PrayerSnapshot

  var body: some View {
    VStack(alignment: .leading, spacing: 3) {
      Text(snapshot.hijri)
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(WidgetStyle.gold)
      Spacer(minLength: 0)
      Text(snapshot.next.name)
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(WidgetStyle.cream)
      Text(snapshot.next.time)
        .font(.system(size: 20, weight: .bold).monospacedDigit())
        .foregroundStyle(WidgetStyle.paleGold)
      Text(snapshot.nextDate, style: .timer)
        .font(.system(size: 13, weight: .semibold).monospacedDigit())
        .foregroundStyle(WidgetStyle.mist)
      Spacer(minLength: 0)
      Text(snapshot.city)
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(WidgetStyle.mist)
    }
    .lineLimit(1)
    .minimumScaleFactor(0.6)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .language(snapshot.text)
  }
}

/// The next prayer on the lock screen, where iOS picks the colors.
struct LockScreenPrayerView: View {
  let snapshot: PrayerSnapshot

  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(snapshot.text("prayer_next", snapshot.next.name)).font(.headline)
      Text(snapshot.next.time).font(.system(.title3).bold().monospacedDigit())
      Text(snapshot.nextDate, style: .timer).font(.caption.monospacedDigit())
    }
    .lineLimit(1)
    .minimumScaleFactor(0.7)
    .frame(maxWidth: .infinity, alignment: .leading)
    .language(snapshot.text)
  }
}
