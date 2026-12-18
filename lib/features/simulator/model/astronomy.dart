import 'dart:math' as math;

import '../../../data/models/sky_object.dart';

/// Altitude/azimuth pair in degrees.
class AltAz {
  const AltAz({required this.alt, required this.az});

  final double alt;
  final double az;
}

/// A geographic position in degrees.
class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Low-precision orbital elements, ported one-for-one from the simulator that
/// runs on the Skykid site. Accuracy is about one degree.
class _Elements {
  const _Elements({
    required this.n0,
    required this.n1,
    required this.i0,
    required this.i1,
    required this.w0,
    required this.w1,
    required this.a,
    required this.e0,
    required this.e1,
    required this.m0,
    required this.m1,
  });

  final double n0;
  final double n1;
  final double i0;
  final double i1;
  final double w0;
  final double w1;
  final double a;
  final double e0;
  final double e1;
  final double m0;
  final double m1;
}

/// Pure astronomy helpers. No Flutter imports so the maths stays unit testable.
abstract final class Astronomy {
  static const double _deg = math.pi / 180;

  static const Map<String, _Elements> _planets = <String, _Elements>{
    'sun': _Elements(
      n0: 0,
      n1: 0,
      i0: 0,
      i1: 0,
      w0: 282.9404,
      w1: 4.70935e-5,
      a: 1,
      e0: 0.016709,
      e1: -1.151e-9,
      m0: 356.0470,
      m1: 0.9856002585,
    ),
    'ven': _Elements(
      n0: 76.6799,
      n1: 2.4659e-5,
      i0: 3.3946,
      i1: 2.75e-8,
      w0: 54.8910,
      w1: 1.38374e-5,
      a: 0.72333,
      e0: 0.006773,
      e1: -1.302e-9,
      m0: 48.0052,
      m1: 1.6021302244,
    ),
    'mar': _Elements(
      n0: 49.5574,
      n1: 2.11081e-5,
      i0: 1.8497,
      i1: -1.78e-8,
      w0: 286.5016,
      w1: 2.92961e-5,
      a: 1.523688,
      e0: 0.093405,
      e1: 2.516e-9,
      m0: 18.6021,
      m1: 0.5240207766,
    ),
    'jup': _Elements(
      n0: 100.4542,
      n1: 2.76854e-5,
      i0: 1.303,
      i1: -1.557e-7,
      w0: 273.8777,
      w1: 1.64505e-5,
      a: 5.20256,
      e0: 0.048498,
      e1: 4.469e-9,
      m0: 19.895,
      m1: 0.0830853001,
    ),
    'sat': _Elements(
      n0: 113.6634,
      n1: 2.3898e-5,
      i0: 2.4886,
      i1: -1.081e-7,
      w0: 339.3939,
      w1: 2.97661e-5,
      a: 9.55475,
      e0: 0.055546,
      e1: -9.499e-9,
      m0: 316.967,
      m1: 0.0334442282,
    ),
  };

  static double norm(double angle) => (angle % 360 + 360) % 360;

  static double julianDay(double unixMilliseconds) =>
      unixMilliseconds / 86400000 + 2440587.5;

  static List<double> _kepler(_Elements e, double d) {
    final double n = (e.n0 + e.n1 * d) * _deg;
    final double i = (e.i0 + e.i1 * d) * _deg;
    final double w = (e.w0 + e.w1 * d) * _deg;
    final double a = e.a;
    final double ec = e.e0 + e.e1 * d;
    final double m = (e.m0 + e.m1 * d) * _deg;

    double eccentricAnomaly = m + ec * math.sin(m) * (1 + ec * math.cos(m));
    for (int k = 0; k < 6; k++) {
      eccentricAnomaly -= (eccentricAnomaly -
              ec * math.sin(eccentricAnomaly) -
              m) /
          (1 - ec * math.cos(eccentricAnomaly));
    }

    final double xv = a * (math.cos(eccentricAnomaly) - ec);
    final double yv = a * math.sqrt(1 - ec * ec) * math.sin(eccentricAnomaly);
    final double v = math.atan2(yv, xv);
    final double r = math.sqrt(xv * xv + yv * yv);
    final double u = v + w;

    return <double>[
      r * (math.cos(n) * math.cos(u) - math.sin(n) * math.sin(u) * math.cos(i)),
      r * (math.sin(n) * math.cos(u) + math.cos(n) * math.sin(u) * math.cos(i)),
      r * math.sin(u) * math.sin(i),
      r,
      u,
    ];
  }

  /// Right ascension and declination for a planet key, in degrees.
  static ({double ra, double dec}) planetRaDec(String key, double jd) {
    final double d = jd - 2451543.5;
    final List<double> sun = _kepler(_planets['sun']!, d);
    final double sx = sun[3] * math.cos(sun[4]);
    final double sy = sun[3] * math.sin(sun[4]);

    final List<double> p = _kepler(_planets[key]!, d);
    final double x = p[0] + sx;
    final double y = p[1] + sy;
    final double z = p[2];
    final double ecl = (23.4393 - 3.563e-7 * d) * _deg;
    final double ye = y * math.cos(ecl) - z * math.sin(ecl);
    final double ze = y * math.sin(ecl) + z * math.cos(ecl);

    return (
      ra: norm(math.atan2(ye, x) / _deg),
      dec: math.atan2(ze, math.sqrt(x * x + ye * ye)) / _deg,
    );
  }

  static ({double ra, double dec}) equatorialOf(SkyObject object, double jd) {
    final String? planet = object.planet;
    if (planet != null) {
      return planetRaDec(planet, jd);
    }
    return (ra: object.ra ?? 0, dec: object.dec ?? 0);
  }

  /// Horizon coordinates for [object] seen from [latitude]/[longitude].
  static AltAz altAz({
    required SkyObject object,
    required double jd,
    required double latitude,
    required double longitude,
  }) {
    final ({double ra, double dec}) coords = equatorialOf(object, jd);
    final double lst =
        norm(280.46061837 + 360.98564736629 * (jd - 2451545) + longitude);
    final double ha = (lst - coords.ra) * _deg;
    final double d = coords.dec * _deg;
    final double p = latitude * _deg;

    final double alt = math.asin(
          math.sin(d) * math.sin(p) + math.cos(d) * math.cos(p) * math.cos(ha),
        ) /
        _deg;
    final double az = norm(
      math.atan2(
                math.sin(ha),
                math.cos(ha) * math.sin(p) - math.tan(d) * math.cos(p),
              ) /
              _deg +
          180,
    );
    return AltAz(alt: alt, az: az);
  }
}
