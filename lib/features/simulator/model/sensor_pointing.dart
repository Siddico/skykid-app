import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'astronomy.dart';
import 'magnetic_declination.dart';
import 'pointing.dart';

/// Turns the phone's accelerometer and magnetometer into one pointing reading.
///
/// The two sensor streams arrive at their own rates, so the newest of each is
/// kept and a reading is published at most [samplesPerSecond] times a second.
/// Nothing here throws: a phone without these sensors, or a stream that errors,
/// leaves [unavailable] true and the simulator untouched.
class SensorPointing extends ChangeNotifier {
  SensorPointing({
    this.samplesPerSecond = 15,
    this.locationFallback,
    this.accelerometerStream,
    this.magnetometerStream,
  });

  /// How often a new reading is published, whatever the sensors deliver.
  final double samplesPerSecond;

  /// Last known device position, asked for once when the simulator is still on
  /// its default 45/0 position, so the declination is still right.
  final Future<GeoPoint?> Function()? locationFallback;

  /// Sensor sources, in the device frame. Left null on a phone, where they come
  /// from `sensors_plus`; tests hand in their own streams.
  final Stream<List<double>>? accelerometerStream;
  final Stream<List<double>>? magnetometerStream;

  /// Test hook: a known reading for screenshots and widget tests, so the card
  /// can be shown filled in without a phone. Production leaves both null.
  @visibleForTesting
  static Stream<List<double>>? debugAccelerometer;
  @visibleForTesting
  static Stream<List<double>>? debugMagnetometer;

  static const double _defaultLatitude = 45;
  static const double _defaultLongitude = 0;
  static const Duration _firstReadingTimeout = Duration(seconds: 4);

  StreamSubscription<List<double>>? _accelerometer;
  StreamSubscription<List<double>>? _magnetometer;
  Timer? _firstReadingTimer;
  Timer? _declinationTimer;

  List<double>? _acceleration;
  List<double>? _magneticField;
  GeoPoint? _location;
  GeoPoint? _fallbackLocation;
  bool _fallbackAsked = false;
  double? _declination;
  DateTime? _declinationAt;
  Pointing? _pointing;
  bool _unavailable = false;
  bool _started = false;
  DateTime _lastPublish = DateTime.fromMillisecondsSinceEpoch(0);

  /// The newest reading, or null before the first one (and whenever the
  /// sensors stop making sense).
  Pointing? get pointing => _pointing;

  /// True when this device cannot provide a reading at all.
  bool get unavailable => _unavailable;

  /// Magnetic declination in degrees, east positive, for the current position.
  double get declination => _declination ?? 0;

  /// Points the declination at the simulator position. Cheap to call from
  /// build: it only recalculates when the position actually moves.
  void setLocation(double latitude, double longitude) {
    final GeoPoint next = GeoPoint(latitude: latitude, longitude: longitude);
    final GeoPoint? current = _location;
    if (current != null &&
        current.latitude == next.latitude &&
        current.longitude == next.longitude) {
      return;
    }
    _location = next;
    _declination = null;
    if (_pointing != null) {
      _publish(force: true);
    }
  }

  /// Starts listening. Safe to call twice; does nothing the second time.
  void start() {
    if (_started) return;
    _started = true;
    _resolveFallbackLocation();
    try {
      final Stream<List<double>> acceleration =
          accelerometerStream ?? debugAccelerometer ?? _deviceAccelerometer();
      final Stream<List<double>> magneticField =
          magnetometerStream ?? debugMagnetometer ?? _deviceMagnetometer();
      _accelerometer = acceleration.listen(
        (List<double> reading) {
          _acceleration = reading;
          _onSample();
        },
        onError: (Object _) => _markUnavailable(),
        cancelOnError: false,
      );
      _magnetometer = magneticField.listen(
        (List<double> reading) {
          _magneticField = reading;
          _onSample();
        },
        onError: (Object _) => _markUnavailable(),
        cancelOnError: false,
      );
    } catch (_) {
      _markUnavailable();
      return;
    }
    _firstReadingTimer = Timer(_firstReadingTimeout, () {
      if (_pointing == null) {
        _markUnavailable();
      }
    });
  }

  static Stream<List<double>> _deviceAccelerometer() =>
      accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
          .map((AccelerometerEvent e) => <double>[e.x, e.y, e.z]);

  static Stream<List<double>> _deviceMagnetometer() =>
      magnetometerEventStream(samplingPeriod: SensorInterval.gameInterval)
          .map((MagnetometerEvent e) => <double>[e.x, e.y, e.z]);

  void _resolveFallbackLocation() {
    final GeoPoint? current = _location;
    final bool onDefault = current == null ||
        (current.latitude == _defaultLatitude &&
            current.longitude == _defaultLongitude);
    final Future<GeoPoint?> Function()? fallback = locationFallback;
    if (!onDefault || fallback == null || _fallbackAsked) return;
    _fallbackAsked = true;
    fallback().then((GeoPoint? point) {
      if (point == null) return;
      _fallbackLocation = point;
      _declination = null;
      if (_pointing != null) {
        _publish(force: true);
      }
    }).catchError((Object _) => null);
  }

  GeoPoint get _declinationPoint {
    final GeoPoint? location = _location;
    if (location != null &&
        !(location.latitude == _defaultLatitude &&
            location.longitude == _defaultLongitude)) {
      return location;
    }
    return _fallbackLocation ??
        location ??
        const GeoPoint(latitude: _defaultLatitude, longitude: _defaultLongitude);
  }

  double _currentDeclination(DateTime now) {
    final DateTime? at = _declinationAt;
    final double? cached = _declination;
    if (cached != null && at != null && now.difference(at).inHours < 1) {
      return cached;
    }
    final GeoPoint point = _declinationPoint;
    final double value = MagneticDeclination.at(
      latitude: point.latitude,
      longitude: point.longitude,
      when: now,
    );
    _declination = value;
    _declinationAt = now;
    return value;
  }

  void _onSample() {
    if (_unavailable) return;
    final List<double>? acceleration = _acceleration;
    final List<double>? magneticField = _magneticField;
    if (acceleration == null || magneticField == null) return;
    final DateTime now = DateTime.now();
    final int intervalMicros = (1000000 / samplesPerSecond).round();
    if (now.difference(_lastPublish).inMicroseconds < intervalMicros) return;
    _publish(now: now);
  }

  void _publish({bool force = false, DateTime? now}) {
    final List<double>? acceleration = _acceleration;
    final List<double>? magneticField = _magneticField;
    if (acceleration == null || magneticField == null) return;
    final DateTime stamp = now ?? DateTime.now();
    final Pointing? next = PointingSolver.from(
      accelerometer: acceleration,
      magnetometer: magneticField,
      declination: _currentDeclination(stamp),
    );
    _lastPublish = stamp;
    if (next == null) {
      if (_pointing != null) {
        _pointing = null;
        notifyListeners();
      }
      return;
    }
    if (!force &&
        _pointing != null &&
        (_pointing!.azimuth - next.azimuth).abs() < 0.05 &&
        (_pointing!.altitude - next.altitude).abs() < 0.05) {
      return;
    }
    _pointing = next;
    notifyListeners();
  }

  void _markUnavailable() {
    if (_unavailable) return;
    _unavailable = true;
    _firstReadingTimer?.cancel();
    _firstReadingTimer = null;
    _declinationTimer?.cancel();
    _declinationTimer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _accelerometer?.cancel();
    _magnetometer?.cancel();
    _firstReadingTimer?.cancel();
    _declinationTimer?.cancel();
    super.dispose();
  }
}
