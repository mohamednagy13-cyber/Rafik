import SwiftUI

struct AdhkarSnapshot {
  let text: NativeText
  let mode: AdhkarMode
  let index: Int
  let count: Int
  let title: String
  let dua: String
  let repeats: Int
  let duaSize: CGFloat

  init(state: AdhkarWidgetState, text: NativeText, appFontSize: Double) {
    let entries = AdhkarLibrary.entries(for: state.mode)
    self.text = text
    mode = state.mode
    count = entries.count
    index = entries.isEmpty ? 0 : ((state.index % count) + count) % count
    let entry = entries.isEmpty ? nil : entries[index]
    title = entry.map { AdhkarLibrary.title($0.title, language: text.code) } ?? ""
    dua = entry?.text ?? ""
    repeats = entry?.repeats ?? 1
    // The app's 18 to 34 become 11.5 to 21.5 here, as on Android.
    duaSize = 11.5 + min(1, max(0, (appFontSize - 18) / 16)) * 10
  }

  func link(play: Bool) -> URL {
    URL(string: "rafik://adhkar?mode=\(mode.rawValue)&index=\(index)&play=\(play ? 1 : 0)")!
  }
}

/// One dua, with the three times of day above it and the controls below.
/// The buttons come from outside, because the tests draw this without them.
struct AdhkarView<ModeButton: View, StepButton: View>: View {
  let snapshot: AdhkarSnapshot
  let isLarge: Bool
  @ViewBuilder let modeButton: (AdhkarMode, AdhkarPill) -> ModeButton
  @ViewBuilder let stepButton: (Int, AdhkarStep) -> StepButton

  private static var pillKeys: [AdhkarMode: String] {
    [
      .morning: "widget_pill_morning", .afterPrayer: "widget_pill_after_prayer",
      .evening: "widget_pill_evening",
    ]
  }

  var body: some View {
    VStack(spacing: isLarge ? 10 : 6) {
      HStack(spacing: 5) {
        ForEach(AdhkarMode.allCases, id: \.self) { mode in
          modeButton(
            mode,
            AdhkarPill(
              label: snapshot.text(Self.pillKeys[mode]!), isActive: mode == snapshot.mode))
        }
      }

      Link(destination: snapshot.link(play: false)) {
        VStack(spacing: 3) {
          Text(snapshot.dua)
            .font(.custom("Amiri-Regular", size: snapshot.duaSize + (isLarge ? 4 : 0)))
            .foregroundStyle(WidgetStyle.cream)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .environment(\.layoutDirection, .rightToLeft)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
          Text(snapshot.title)
            .font(.system(size: 10.5, weight: .bold))
            .foregroundStyle(WidgetStyle.gold)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .cell(active: false, radius: 13)
      }

      HStack(spacing: 8) {
        stepButton(-1, AdhkarStep(symbol: "chevron.left"))
        Link(destination: snapshot.link(play: true)) {
          Text(snapshot.text("widget_play_all"))
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(WidgetStyle.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 28)
            .cell(active: true, radius: 14)
        }
        Text(counter)
          .font(.system(size: 11, weight: .bold).monospacedDigit())
          .foregroundStyle(WidgetStyle.mist)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          .frame(maxWidth: isLarge ? 130 : 96)
        stepButton(1, AdhkarStep(symbol: "chevron.right"))
      }
      // Back on the left and next on the right in every language, as in the app.
      .environment(\.layoutDirection, .leftToRight)
    }
    .language(snapshot.text)
  }

  private var counter: String {
    let place = "\(snapshot.index + 1)/\(snapshot.count)"
    return snapshot.repeats > 1
      ? "\(place) · ×\(snapshot.repeats)" : place
  }
}

struct AdhkarPill: View {
  let label: String
  let isActive: Bool

  var body: some View {
    Text(label)
      .font(.system(size: 10.5, weight: .bold))
      .foregroundStyle(isActive ? WidgetStyle.ink : WidgetStyle.mist)
      .lineLimit(1)
      .minimumScaleFactor(0.6)
      .padding(.horizontal, 4)
      .frame(maxWidth: .infinity, minHeight: 24)
      .cell(active: isActive, radius: 12)
  }
}

struct AdhkarStep: View {
  let symbol: String

  var body: some View {
    Image(systemName: symbol)
      .font(.system(size: 13, weight: .bold))
      .foregroundStyle(WidgetStyle.gold)
      .frame(width: 40, height: 28)
      .cell(active: false, radius: 14)
  }
}
