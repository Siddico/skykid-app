import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'astronomy.dart';

/// Why a location read did not produce a position.
enum LocationFailure {
  /// Location is switched off for the whole device.
  serviceDisabled,

  /// The user declined the permission request; asking again is allowed.
  denied,

  /// The permission is off for good: only the app settings can turn it on.
  deniedForever,

  /// The permission is granted but no fix arrived in time.
  noFix,

  /// This build has no location source at all.
  unsupported,
}

/// The result of one attempt to read the device position.
sealed class LocationOutcome {
  const LocationOutcome();
}

/// A usable position.
final class LocationFix extends LocationOutcome {
  const LocationFix(this.point);

  final GeoPoint point;
}

/// No position, and the reason, so the UI can offer the next step.
final class LocationUnavailable extends LocationOutcome {
  const LocationUnavailable(this.reason);

  final LocationFailure reason;
}

/// Reads the device position for the "Use my location" chip.
///
/// The last position the device already stored comes first: it is instant and
/// needs no wait for a fix. Only when there is none does it ask for a fresh
/// position, and with a short time limit so the button always answers. Every
/// failure carries its reason instead of a bare null, so the screen can offer
/// the one action that gets the user out of it.
abstract final class DeviceLocation {
  /// How long a fresh fix may take before the chip gives up.
  static const Duration fixTimeout = Duration(seconds: 8);

  static Future<LocationOutcome> resolve() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationUnavailable(LocationFailure.serviceDisabled);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationUnavailable(LocationFailure.deniedForever);
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      return const LocationUnavailable(LocationFailure.denied);
    }

    final Position? lastKnown = await _lastKnownPosition();
    if (lastKnown != null) {
      return LocationFix(_point(lastKnown));
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: fixTimeout,
        ),
      );
      return LocationFix(_point(position));
    } on TimeoutException {
      return const LocationUnavailable(LocationFailure.noFix);
    } on LocationServiceDisabledException {
      return const LocationUnavailable(LocationFailure.serviceDisabled);
    } on PermissionDeniedException {
      return const LocationUnavailable(LocationFailure.deniedForever);
    } catch (_) {
      return const LocationUnavailable(LocationFailure.noFix);
    }
  }

  /// Opens the system screen where this app's permissions are listed.
  static Future<bool> openAppSettings() => _guarded(Geolocator.openAppSettings);

  /// Opens the system screen where location is switched on or off.
  static Future<bool> openLocationSettings() =>
      _guarded(Geolocator.openLocationSettings);

  /// A platform without these screens reports false instead of failing the
  /// tap: there is nothing else the user could do from here.
  static Future<bool> _guarded(Future<bool> Function() open) async {
    try {
      return await open();
    } catch (_) {
      return false;
    }
  }

  /// The last position the device recorded, if any. Never asks for a fix and
  /// never touches permissions, so it is safe to call on first paint.
  static Future<GeoPoint?> lastKnown() async {
    final Position? position = await _lastKnownPosition();
    return position == null ? null : _point(position);
  }

  static Future<Position?> _lastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }

  static GeoPoint _point(Position position) =>
      GeoPoint(latitude: position.latitude, longitude: position.longitude);
}
