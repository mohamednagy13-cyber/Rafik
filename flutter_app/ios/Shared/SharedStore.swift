import Foundation

/// Settings that the app writes and the widgets read.
enum SharedStore {
  static let appGroup = "group.com.umrahduas.umrahDuas"
  static let defaults = UserDefaults(suiteName: appGroup) ?? .standard

  static func save<T: Encodable>(_ value: T, as key: String) {
    defaults.set(try? JSONEncoder().encode(value), forKey: key)
  }

  static func load<T: Decodable>(_ type: T.Type, from key: String) -> T? {
    defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(type, from: $0) }
  }
}

/// Finds the bundle that this code is in: the app, the widgets or the tests.
final class BundleMarker {
  static let bundle = Bundle(for: BundleMarker.self)
}
