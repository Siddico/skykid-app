import 'package:geolocator/geolocator.dart';

import 'astronomy.dart';

/// Reads the device position for the "Use my location" chip.
///
/// Returns null when the platform has no usable fix or the user declined.
abstract final class DeviceLocation {
  static Future<GeoPoint?> resolve() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    try {
      final Position position = await Geolocator.getCurrentPosition();
      return GeoPoint(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on Exception {
      return null;
    }
  }
}
