import 'compass_backend_mobile.dart'
    if (dart.library.js_interop) 'compass_backend_web.dart';

/// Cross-platform live magnetic compass heading stream (degrees clockwise from North: 0..360).
abstract class CompassBackend {
  Stream<double> get headingStream;
  Future<bool> start();
  void stop();
}

CompassBackend createCompassBackend() => createPlatformCompassBackend();
