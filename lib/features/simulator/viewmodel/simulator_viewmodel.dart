import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/sky_strings.dart';
import '../../../data/models/sky_object.dart';
import '../model/astronomy.dart';
import '../model/device_location.dart';

/// Reads the device position, or says why it could not.
typedef LocationResolver = Future<LocationOutcome> Function();

/// The one action that moves a failed location attempt forward.
enum LocationAction { retry, openAppSettings, openLocationSettings }

/// Owns every piece of simulator state and the pointing loop.
///
/// The view only feeds it frame deltas and renders what it exposes.
class SimulatorViewModel extends ChangeNotifier {
  SimulatorViewModel({
    required this.objects,
    this.locationResolver,
    DateTime? clockStart,
    this.frozenClock = false,
  }) : _simMilliseconds =
            (clockStart ?? DateTime.now()).millisecondsSinceEpoch.toDouble() {
    _objectAltitudes = _measureAltitudes();
    _status = SkyStrings.statusConnect;
  }

  /// `.chip` slew rate used by the original `frame()` loop: 8°/s.
  static const double slewRateDegreesPerSecond = 8;
  static const double _settleThreshold = 0.05;
  static const double _maxFrameSeconds = 0.1;
  static const double _listRefreshSeconds = 1;

  final List<SkyObject> objects;
  final LocationResolver? locationResolver;

  /// Keeps the simulated sky fixed at its start instant. The site does the
  /// same when its clock speed is zero; tests use it for stable goldens.
  final bool frozenClock;

  double _simMilliseconds;
  double _azimuth = 0;
  double _altitude = 20;
  double _latitude = 45;
  double _longitude = 0;
  double _speed = 1;
  bool _connected = false;
  bool _slewing = false;
  bool _keepTracking = true;
  bool _statusOk = false;
  int _selectedIndex = 0;
  SkyObject? _target;
  AltAz? _frozen;
  double _secondsSinceListRefresh = 0;
  String _status = SkyStrings.statusConnect;
  LocationAction? _locationAction;
  late List<double> _objectAltitudes;

  List<double> get objectAltitudes => _objectAltitudes;
  int get selectedIndex => _selectedIndex;
  SkyObject get selectedObject => objects[_selectedIndex];
  bool get connected => _connected;
  bool get slewing => _slewing;
  bool get keepTracking => _keepTracking;
  double get azimuth => _azimuth;
  double get altitude => _altitude;
  double get latitude => _latitude;
  double get longitude => _longitude;
  double get clockSpeed => _speed;
  String get status => _status;
  bool get statusOk => _statusOk;

  /// Set when the last location attempt failed: the screen shows one chip that
  /// carries out this action, so the message is never a dead end.
  LocationAction? get locationAction => _locationAction;
  SkyObject? get target => _target;
  String get targetShortName => _target?.shortName ?? '';

  bool get canGo =>
      _connected && (_objectAltitudes[_selectedIndex] > 0);

  /// Current simulated time as a Julian day.
  double get julianDay => Astronomy.julianDay(_simMilliseconds);

  double get _julianDay => julianDay;

  /// Advances the clock and the pointing loop by [seconds].
  void advance(double seconds) {
    final double dt = seconds.clamp(0, _maxFrameSeconds);
    if (dt <= 0) {
      return;
    }
    if (!frozenClock) {
      _simMilliseconds += dt * 1000 * _speed;
    }

    final SkyObject? target = _target;
    if (target != null) {
      final AltAz goal = _frozen ??
          Astronomy.altAz(
            object: target,
            jd: _julianDay,
            latitude: _latitude,
            longitude: _longitude,
          );
      if (goal.alt <= 0) {
        _setStatus(SkyStrings.statusHasSet(target.name), ok: false);
        _target = null;
      } else {
        final double deltaAz = ((goal.az - _azimuth + 540) % 360) - 180;
        final double deltaAlt = goal.alt - _altitude;
        final double step = slewRateDegreesPerSecond * dt;
        _azimuth = Astronomy.norm(_azimuth + _approach(deltaAz, step));
        _altitude += _approach(deltaAlt, step);
        if (_slewing &&
            math.sqrt(deltaAz * deltaAz + deltaAlt * deltaAlt) <
                _settleThreshold) {
          _slewing = false;
        }
        if (!_slewing) {
          if (_keepTracking) {
            _setStatus(SkyStrings.statusTracking(target.name), ok: true);
          } else {
            _frozen ??= goal;
            _setStatus(SkyStrings.statusPointed(target.name), ok: true);
          }
        }
      }
    }

    _secondsSinceListRefresh += dt;
    if (_secondsSinceListRefresh > _listRefreshSeconds) {
      _secondsSinceListRefresh = 0;
      _objectAltitudes = _measureAltitudes();
      if (_target == null) {
        _refreshStatus();
      }
    }
    notifyListeners();
  }

  void toggleConnection() {
    _connected = !_connected;
    if (!_connected) {
      _target = null;
    }
    _refreshStatus();
    notifyListeners();
  }

  void selectObject(int index) {
    if (index == _selectedIndex) {
      return;
    }
    _selectedIndex = index;
    _refreshStatus();
    notifyListeners();
  }

  void go() {
    if (!canGo) {
      _refreshStatus();
      notifyListeners();
      return;
    }
    _target = objects[_selectedIndex];
    _frozen = null;
    _slewing = true;
    _setStatus(SkyStrings.statusSlewing(_target!.name), ok: false);
    notifyListeners();
  }

  void setLatitude(double value) {
    _latitude = value;
    _refreshStatus();
    _objectAltitudes = _measureAltitudes();
    notifyListeners();
  }

  void setLongitude(double value) {
    _longitude = value;
    _refreshStatus();
    _objectAltitudes = _measureAltitudes();
    notifyListeners();
  }

  void setClockSpeed(double value) {
    _speed = value;
    notifyListeners();
  }

  void setKeepTracking(bool value) {
    _keepTracking = value;
    if (value) {
      _frozen = null;
    }
    notifyListeners();
  }

  Future<void> useMyLocation() async {
    final LocationResolver? resolver = locationResolver;
    if (resolver == null) {
      _setStatus(SkyStrings.statusLocationUnavailable, ok: false);
      _locationAction = null;
      notifyListeners();
      return;
    }
    final LocationOutcome outcome = await resolver();
    switch (outcome) {
      case LocationFix(:final GeoPoint point):
        _latitude = point.latitude;
        _longitude = point.longitude;
        _objectAltitudes = _measureAltitudes();
        _locationAction = null;
        _refreshStatus();
      case LocationUnavailable(:final LocationFailure reason):
        _setStatus(_locationMessage(reason), ok: false);
        _locationAction = _locationNextStep(reason);
    }
    notifyListeners();
  }

  static String _locationMessage(LocationFailure reason) {
    switch (reason) {
      case LocationFailure.deniedForever:
        return SkyStrings.statusLocationDeniedForever;
      case LocationFailure.serviceDisabled:
        return SkyStrings.statusLocationServiceOff;
      case LocationFailure.denied:
        return SkyStrings.statusLocationDenied;
      case LocationFailure.noFix:
        return SkyStrings.statusLocationNoFix;
    }
  }

  static LocationAction _locationNextStep(LocationFailure reason) {
    switch (reason) {
      case LocationFailure.deniedForever:
        return LocationAction.openAppSettings;
      case LocationFailure.serviceDisabled:
        return LocationAction.openLocationSettings;
      case LocationFailure.denied:
      case LocationFailure.noFix:
        return LocationAction.retry;
    }
  }

  /// Recomputes the status line the way the site's `upd()` does.
  void _refreshStatus() {
    final SkyObject object = objects[_selectedIndex];
    final bool up = _objectAltitudes[_selectedIndex] > 0;
    if (!_connected) {
      _setStatus(SkyStrings.statusConnect, ok: false);
    } else if (!up) {
      _setStatus(SkyStrings.statusBelowHorizon(object.name), ok: false);
    } else if (_target == null) {
      _setStatus(SkyStrings.statusReady(object.name), ok: false);
    }
  }

  void _setStatus(String message, {required bool ok}) {
    _status = message;
    _statusOk = ok;
  }

  List<double> _measureAltitudes() {
    final double jd = _julianDay;
    return objects
        .map(
          (SkyObject object) => Astronomy.altAz(
            object: object,
            jd: jd,
            latitude: _latitude,
            longitude: _longitude,
          ).alt,
        )
        .toList(growable: false);
  }

  static double _approach(double delta, double step) {
    final double magnitude = delta.abs();
    if (magnitude < step) {
      return delta;
    }
    return delta.isNegative ? -step : step;
  }
}
