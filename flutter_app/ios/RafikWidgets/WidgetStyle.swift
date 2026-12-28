import SwiftUI

/// The black cloth and gold of the app and of the Android widgets.
enum WidgetStyle {
  static let gold = Color(red: 0.890, green: 0.749, blue: 0.486)
  static let paleGold = Color(red: 0.961, green: 0.878, blue: 0.682)
  static let ink = Color(red: 0.106, green: 0.075, blue: 0.035)
  static let mist = Color(red: 0.788, green: 0.741, blue: 0.651)
  static let cream = Color(red: 0.984, green: 0.953, blue: 0.878)

  static let background = LinearGradient(
    colors: [
      Color(red: 0.227, green: 0.180, blue: 0.106),
      Color(red: 0.110, green: 0.086, blue: 0.063),
      Color(red: 0.063, green: 0.047, blue: 0.031),
    ],
    startPoint: .topLeading, endPoint: .bottomTrailing)

  static let highlight = LinearGradient(
    colors: [
      Color(red: 0.941, green: 0.831, blue: 0.596), Color(red: 0.796, green: 0.612, blue: 0.314),
    ], startPoint: .topLeading, endPoint: .bottomTrailing)

  static func heading(_ size: CGFloat) -> Font { .custom("ElMessiri-Bold", size: size) }
}

/// The photograph of a prayer's time of day, darkened where text lies on it.
struct PrayerPhoto: View {
  /// 0 for Fajr to 4 for Isha.
  let prayer: Int

  private static let names = ["fajr", "dhuhr", "asr", "maghrib", "isha"]

  var body: some View {
    WidgetStyle.background
      .overlay {
        if let path = BundleMarker.bundle.path(
          forResource: "widget_photo_\(Self.names[prayer])", ofType: "webp"),
          let photo = UIImage(contentsOfFile: path)
        {
          Image(uiImage: photo).resizable().scaledToFill()
        }
      }
      .overlay {
        LinearGradient(
          colors: [.black.opacity(0.72), .black.opacity(0.2), .black.opacity(0.6)],
          startPoint: .top, endPoint: .bottom)
      }
      .clipped()
  }
}

extension View {
  /// A rounded cell, filled with gold when it is the one that matters now.
  func cell(active: Bool, radius: CGFloat = 11) -> some View {
    let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
    return
      background {
        if active {
          shape.fill(WidgetStyle.highlight)
        } else {
          shape.fill(.white.opacity(0.09))
        }
      }
      .overlay { shape.strokeBorder(WidgetStyle.gold.opacity(active ? 0 : 0.22), lineWidth: 0.8) }
  }

  func language(_ text: NativeText) -> some View {
    environment(\.locale, Locale(identifier: "\(text.code)@numbers=latn"))
      .environment(\.layoutDirection, text.isRightToLeft ? .rightToLeft : .leftToRight)
  }
}
