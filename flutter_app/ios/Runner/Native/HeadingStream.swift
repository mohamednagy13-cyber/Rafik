import CoreLocation
import Flutter

/// Compass heading in degrees clockwise from north, for the Qibla and the ways
/// back. iOS corrects it for the phone's own magnetism and tilt, which the raw
/// sensor readings used on Android are not.
final class HeadingStream: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  override init() {
    super.init()
    manager.delegate = self
    manager.headingFilter = 1
  }

  func onListen(
    withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "no_compass", message: nil, details: nil)
    }
    sink = events
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopUpdatingHeading()
    sink = nil
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading heading: CLHeading) {
    // Negative accuracy: not usable yet. True north needs the location.
    guard heading.headingAccuracy >= 0 else { return }
    sink?(heading.trueHeading >= 0 ? heading.trueHeading : heading.magneticHeading)
  }

  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
    true
  }
}
