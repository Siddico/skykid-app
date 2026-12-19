import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/sky_strings.dart';
import '../../../data/models/sky_object.dart';
import '../model/astronomy.dart';
import '../model/device_location.dart';

/// Reads the device position, or says why it could not.
typedef LocationResolver = Future<LocationOutcome> Function();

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
    _measureSky();
    _status = SkyStrings.statusConnect;
  }

  /// `.chip` slew rate used by the original `frame()` loop: 8°/s.
  static const double slewRateDegreesPerSecond = 8;

  /// The rate the double-tap show moves at. It is faster than a normal slew so
  /// both axes read in a few seconds; the position it lands on is still the
  /// pointing maths' own answer.
  static const double showcaseRateDegreesPerSecond = 26;

  /// The beat between two legs of the show, so each move is its own move.
  static const double showcasePauseSeconds = 0.45;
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
  bool _showcase = false;
  List<int> _showcaseQueue = const <int>[];
  double _showcasePause = 0;
  late List<double> _objectAltitudes;
  late List<double> _objectAzimuths;

  List<double> get objectAltitudes => _objectAltitudes;

  /// Where each object sits right now, clockwise from true north, in degrees.
  List<double> get objectAzimuths => _objectAzimuths;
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
  SkyObject? get target => _target;
  String get targetShortName => _target?.shortName ?? '';

  bool get canGo =>
      _connected && (_objectAltitudes[_selectedIndex] > 0);

  /// True while the double-tap show is panning the mount.
  bool get showcaseRunning => _showcase;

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
        final double step =
            (_showcase ? showcaseRateDegreesPerSecond : slewRateDegreesPerSecond) *
                dt;
        _azimuth = Astronomy.norm(_azimuth + _approach(deltaAz, step));
        _altitude += _approach(deltaAlt, step);
        if (_slewing &&
            math.sqrt(deltaAz * deltaAz + deltaAlt * deltaAlt) <
                _settleThreshold) {
          _slewing = false;
        }
        if (!_slewing) {
          // Between two legs of the show the mount rests for a beat, then
          // starts the next one; the last leg leaves it tracking normally.
          final bool moved = _showcase && _advanceShowcase(dt);
          if (!moved && !_slewing) {
            if (_keepTracking) {
              _setStatus(SkyStrings.statusTracking(target.name), ok: true);
            } else {
              _frozen ??= goal;
              _setStatus(SkyStrings.statusPointed(target.name), ok: true);
            }
          }
        }
      }
    }

    _secondsSinceListRefresh += dt;
    if (_secondsSinceListRefresh > _listRefreshSeconds) {
      _secondsSinceListRefresh = 0;
      _measureSky();
      if (_target == null) {
        _refreshStatus();
      }
    }
    notifyListeners();
  }

  void toggleConnection() {
    _stopShowcase();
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
    _stopShowcase();
    _selectedIndex = index;
    _refreshStatus();
    notifyListeners();
  }

  void go() {
    _stopShowcase();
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
    _measureSky();
    notifyListeners();
  }

  void setLongitude(double value) {
    _longitude = value;
    _refreshStatus();
    _measureSky();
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

  /// Pans the mount through both axes: the selected object first, then the
  /// next two that are above the horizon.
  ///
  /// This is the double-tap show. It runs the same pointing loop as Go — the
  /// same target maths, the same settle threshold — and only moves faster, so
  /// the end position is the position the maths gives.
  void startShowcase() {
    if (!_connected) {
      _connected = true;
    }
    final List<int> up = <int>[
      for (int i = 0; i < objects.length; i++)
        if (_objectAltitudes[i] > 0) i,
    ];
    if (up.isEmpty) {
      return;
    }
    final List<int> ordered = <int>[
      if (up.contains(_selectedIndex)) _selectedIndex,
      ...up.where((int i) => i != _selectedIndex),
    ];
    _showcase = true;
    _showcasePause = 0;
    _showcaseQueue = ordered.take(3).toList(growable: false);
    _beginShowcaseLeg();
    notifyListeners();
  }

  /// Returns true when it started the next leg.
  bool _advanceShowcase(double dt) {
    _showcasePause += dt;
    if (_showcasePause < showcasePauseSeconds) {
      return false;
    }
    _showcasePause = 0;
    if (_showcaseQueue.isEmpty) {
      _showcase = false;
      return false;
    }
    _beginShowcaseLeg();
    return true;
  }

  void _beginShowcaseLeg() {
    final int index = _showcaseQueue.first;
    _showcaseQueue = _showcaseQueue.skip(1).toList(growable: false);
    _target = objects[index];
    _frozen = null;
    _slewing = true;
    _setStatus(SkyStrings.statusSlewing(_target!.name), ok: false);
  }

  void _stopShowcase() {
    _showcase = false;
    _showcaseQueue = const <int>[];
    _showcasePause = 0;
  }

  /// Reads the device position.
  ///
  /// Returns null when the coordinates were filled in, and the reason when
  /// there is no position, so the screen can put the reason and its one action
  /// in front of the user instead of leaving the pointing status line to say
  /// something the user cannot act on.
  Future<LocationFailure?> useMyLocation() async {
    final LocationResolver? resolver = locationResolver;
    if (resolver == null) {
      return LocationFailure.unsupported;
    }
    final LocationOutcome outcome = await resolver();
    switch (outcome) {
      case LocationFix(:final GeoPoint point):
        _latitude = point.latitude;
        _longitude = point.longitude;
        _measureSky();
        _refreshStatus();
        notifyListeners();
        return null;
      case LocationUnavailable(:final LocationFailure reason):
        return reason;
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

  /// One pass over the catalog fills both the altitude and the azimuth lists.
  void _measureSky() {
    final double jd = _julianDay;
    final List<double> altitudes = <double>[];
    final List<double> azimuths = <double>[];
    for (final SkyObject object in objects) {
      final AltAz position = Astronomy.altAz(
        object: object,
        jd: jd,
        latitude: _latitude,
        longitude: _longitude,
      );
      altitudes.add(position.alt);
      azimuths.add(position.az);
    }
    _objectAltitudes = List<double>.unmodifiable(altitudes);
    _objectAzimuths = List<double>.unmodifiable(azimuths);
  }

  static double _approach(double delta, double step) {
    final double magnitude = delta.abs();
    if (magnitude < step) {
      return delta;
    }
    return delta.isNegative ? -step : step;
  }
}
