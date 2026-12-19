import 'dart:math' as math;

/// Where the phone is aimed: altitude above the horizon and azimuth from true
/// north, both in degrees.
class Pointing {
  const Pointing({required this.altitude, required this.azimuth});

  /// Degrees above the horizon, -90 (straight down) to 90 (straight up).
  final double altitude;

  /// Degrees clockwise from true north, 0 to 360.
  final double azimuth;
}

/// Turns raw accelerometer and magnetometer readings into a pointing direction.
///
/// No Flutter or plugin imports, so the maths stays unit testable.
abstract final class PointingSolver {
  static const double _rad = math.pi / 180;
  static const double _deg = 180 / math.pi;

  /// [accelerometer] in m/s^2 and [magnetometer] in uT, both in the device
  /// frame (x right, y up, z out of the screen). [declination] is the local
  /// magnetic declination in degrees, east positive; it rotates the result from
  /// magnetic north to true north.
  ///
  /// Returns null when either reading is missing or degenerate, so callers can
  /// fall back to the plain simulator instead of showing a wrong bearing.
  static Pointing? from({
    required List<double> accelerometer,
    required List<double> magnetometer,
    double declination = 0,
  }) {
    if (accelerometer.length < 3 || magnetometer.length < 3) {
      return null;
    }
    final double ax = accelerometer[0];
    final double ay = accelerometer[1];
    final double az = accelerometer[2];
    final double mx = magnetometer[0];
    final double my = magnetometer[1];
    final double mz = magnetometer[2];
    if (!ax.isFinite || !ay.isFinite || !az.isFinite) return null;
    if (!mx.isFinite || !my.isFinite || !mz.isFinite) return null;

    final double aNorm = math.sqrt(ax * ax + ay * ay + az * az);
    if (aNorm < 1e-3) return null;

    // East is the cross product of the magnetic field and gravity.
    double hx = my * az - mz * ay;
    double hy = mz * ax - mx * az;
    double hz = mx * ay - my * ax;
    final double hNorm = math.sqrt(hx * hx + hy * hy + hz * hz);
    if (hNorm < 1e-3) return null;

    final double upX = ax / aNorm;
    final double upY = ay / aNorm;
    final double upZ = az / aNorm;
    hx /= hNorm;
    hy /= hNorm;
    hz /= hNorm;

    // North completes the right-handed world frame; only its device-frame z
    // component is needed for the aim vector below.
    final double northZ = upX * hy - upY * hx;

    // The phone is aimed along the axis coming out of its back, which is -Z in
    // the device frame.
    final double east = -hz;
    final double north = -northZ;
    final double up = -upZ;

    final double altitude = math.asin(up.clamp(-1.0, 1.0)) * _deg;
    double azimuth = math.atan2(east, north) * _deg + declination;
    azimuth %= 360;
    if (azimuth < 0) azimuth += 360;
    return Pointing(altitude: altitude, azimuth: azimuth);
  }

  /// Great-circle distance in degrees between two sky directions.
  static double separation(Pointing a, double altitude, double azimuth) {
    final double a1 = a.altitude * _rad;
    final double a2 = altitude * _rad;
    final double dAz = (a.azimuth - azimuth) * _rad;
    final double cosSep = math.sin(a1) * math.sin(a2) +
        math.cos(a1) * math.cos(a2) * math.cos(dAz);
    return math.acos(cosSep.clamp(-1.0, 1.0)) * _deg;
  }
}
