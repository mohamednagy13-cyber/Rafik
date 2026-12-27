import SwiftUI

/// The emerald and gold of the Android widgets.
enum WidgetStyle {
  static let gold = Color(red: 0.910, green: 0.776, blue: 0.416)
  static let paleGold = Color(red: 0.957, green: 0.855, blue: 0.573)
  static let deepGold = Color(red: 0.776, green: 0.584, blue: 0.192)
  static let ink = Color(red: 0.027, green: 0.141, blue: 0.110)
  static let mist = Color(red: 0.722, green: 0.831, blue: 0.788)
  static let cream = Color(red: 0.984, green: 0.969, blue: 0.933)

  static let background = LinearGradient(
    colors: [
      Color(red: 0.043, green: 0.231, blue: 0.180),
      Color(red: 0.027, green: 0.153, blue: 0.118),
      Color(red: 0.055, green: 0.267, blue: 0.208),
    ],
    startPoint: .topLeading, endPoint: .bottomTrailing)

  static let highlight = LinearGradient(
    colors: [paleGold, deepGold], startPoint: .top, endPoint: .bottom)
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
