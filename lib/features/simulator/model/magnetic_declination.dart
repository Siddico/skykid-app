import 'dart:math' as math;

/// The World Magnetic Model: the angle between magnetic north and true north.
///
/// A phone's magnetometer reads the direction of magnetic north. In Egypt that
/// sits about four to five degrees east of true north, which is far too much
/// for a telescope that has to point at a star, so the heading is corrected
/// before it is compared with the sky.
///
/// This is WMM2025 carried to degree 12 with the published coefficients and
/// their annual drift. `test/declination_test.dart` holds it to the reference
/// implementation of the same model.
abstract final class MagneticDeclination {
  static const double _deg = math.pi / 180;

  /// The epoch the coefficients belong to.
  static const double _epoch = 2025.0;

  /// n, m, g, h, annual drift of g, annual drift of h — WMM2025, in nT.
  static const List<List<double>> _coefficients = <List<double>>[
  <double>[1, 0, -29351.8, 0.0, 12.0, 0.0],
  <double>[1, 1, -1410.8, 4545.4, 9.7, -21.5],
  <double>[2, 0, -2556.6, 0.0, -11.6, 0.0],
  <double>[2, 1, 2951.1, -3133.6, -5.2, -27.7],
  <double>[2, 2, 1649.3, -815.1, -8.0, -12.1],
  <double>[3, 0, 1361.0, 0.0, -1.3, 0.0],
  <double>[3, 1, -2404.1, -56.6, -4.2, 4.0],
  <double>[3, 2, 1243.8, 237.5, 0.4, -0.3],
  <double>[3, 3, 453.6, -549.5, -15.6, -4.1],
  <double>[4, 0, 895.0, 0.0, -1.6, 0.0],
  <double>[4, 1, 799.5, 278.6, -2.4, -1.1],
  <double>[4, 2, 55.7, -133.9, -6.0, 4.1],
  <double>[4, 3, -281.1, 212.0, 5.6, 1.6],
  <double>[4, 4, 12.1, -375.6, -7.0, -4.4],
  <double>[5, 0, -233.2, 0.0, 0.6, 0.0],
  <double>[5, 1, 368.9, 45.4, 1.4, -0.5],
  <double>[5, 2, 187.2, 220.2, 0.0, 2.2],
  <double>[5, 3, -138.7, -122.9, 0.6, 0.4],
  <double>[5, 4, -142.0, 43.0, 2.2, 1.7],
  <double>[5, 5, 20.9, 106.1, 0.9, 1.9],
  <double>[6, 0, 64.4, 0.0, -0.2, 0.0],
  <double>[6, 1, 63.8, -18.4, -0.4, 0.3],
  <double>[6, 2, 76.9, 16.8, 0.9, -1.6],
  <double>[6, 3, -115.7, 48.8, 1.2, -0.4],
  <double>[6, 4, -40.9, -59.8, -0.9, 0.9],
  <double>[6, 5, 14.9, 10.9, 0.3, 0.7],
  <double>[6, 6, -60.7, 72.7, 0.9, 0.9],
  <double>[7, 0, 79.5, 0.0, -0.0, 0.0],
  <double>[7, 1, -77.0, -48.9, -0.1, 0.6],
  <double>[7, 2, -8.8, -14.4, -0.1, 0.5],
  <double>[7, 3, 59.3, -1.0, 0.5, -0.8],
  <double>[7, 4, 15.8, 23.4, -0.1, 0.0],
  <double>[7, 5, 2.5, -7.4, -0.8, -1.0],
  <double>[7, 6, -11.1, -25.1, -0.8, 0.6],
  <double>[7, 7, 14.2, -2.3, 0.8, -0.2],
  <double>[8, 0, 23.2, 0.0, -0.1, 0.0],
  <double>[8, 1, 10.8, 7.1, 0.2, -0.2],
  <double>[8, 2, -17.5, -12.6, 0.0, 0.5],
  <double>[8, 3, 2.0, 11.4, 0.5, -0.4],
  <double>[8, 4, -21.7, -9.7, -0.1, 0.4],
  <double>[8, 5, 16.9, 12.7, 0.3, -0.5],
  <double>[8, 6, 15.0, 0.7, 0.2, -0.6],
  <double>[8, 7, -16.8, -5.2, -0.0, 0.3],
  <double>[8, 8, 0.9, 3.9, 0.2, 0.2],
  <double>[9, 0, 4.6, 0.0, -0.0, 0.0],
  <double>[9, 1, 7.8, -24.8, -0.1, -0.3],
  <double>[9, 2, 3.0, 12.2, 0.1, 0.3],
  <double>[9, 3, -0.2, 8.3, 0.3, -0.3],
  <double>[9, 4, -2.5, -3.3, -0.3, 0.3],
  <double>[9, 5, -13.1, -5.2, 0.0, 0.2],
  <double>[9, 6, 2.4, 7.2, 0.3, -0.1],
  <double>[9, 7, 8.6, -0.6, -0.1, -0.2],
  <double>[9, 8, -8.7, 0.8, 0.1, 0.4],
  <double>[9, 9, -12.9, 10.0, -0.1, 0.1],
  <double>[10, 0, -1.3, 0.0, 0.1, 0.0],
  <double>[10, 1, -6.4, 3.3, 0.0, 0.0],
  <double>[10, 2, 0.2, 0.0, 0.1, -0.0],
  <double>[10, 3, 2.0, 2.4, 0.1, -0.2],
  <double>[10, 4, -1.0, 5.3, -0.0, 0.1],
  <double>[10, 5, -0.6, -9.1, -0.3, -0.1],
  <double>[10, 6, -0.9, 0.4, 0.0, 0.1],
  <double>[10, 7, 1.5, -4.2, -0.1, 0.0],
  <double>[10, 8, 0.9, -3.8, -0.1, -0.1],
  <double>[10, 9, -2.7, 0.9, -0.0, 0.2],
  <double>[10, 10, -3.9, -9.1, -0.0, -0.0],
  <double>[11, 0, 2.9, 0.0, 0.0, 0.0],
  <double>[11, 1, -1.5, 0.0, -0.0, -0.0],
  <double>[11, 2, -2.5, 2.9, 0.0, 0.1],
  <double>[11, 3, 2.4, -0.6, 0.0, -0.0],
  <double>[11, 4, -0.6, 0.2, 0.0, 0.1],
  <double>[11, 5, -0.1, 0.5, -0.1, -0.0],
  <double>[11, 6, -0.6, -0.3, 0.0, -0.0],
  <double>[11, 7, -0.1, -1.2, -0.0, 0.1],
  <double>[11, 8, 1.1, -1.7, -0.1, -0.0],
  <double>[11, 9, -1.0, -2.9, -0.1, 0.0],
  <double>[11, 10, -0.2, -1.8, -0.1, 0.0],
  <double>[11, 11, 2.6, -2.3, -0.1, 0.0],
  <double>[12, 0, -2.0, 0.0, 0.0, 0.0],
  <double>[12, 1, -0.2, -1.3, 0.0, -0.0],
  <double>[12, 2, 0.3, 0.7, -0.0, 0.0],
  <double>[12, 3, 1.2, 1.0, -0.0, -0.1],
  <double>[12, 4, -1.3, -1.4, -0.0, 0.1],
  <double>[12, 5, 0.6, -0.0, -0.0, -0.0],
  <double>[12, 6, 0.6, 0.6, 0.1, -0.0],
  <double>[12, 7, 0.5, -0.1, -0.0, -0.0],
  <double>[12, 8, -0.1, 0.8, 0.0, 0.0],
  <double>[12, 9, -0.4, 0.1, 0.0, -0.0],
  <double>[12, 10, -0.2, -1.0, -0.1, -0.0],
  <double>[12, 11, -1.3, 0.1, -0.0, 0.0],
  <double>[12, 12, -0.7, 0.2, -0.1, -0.1],
  ];

  /// The declination at [latitude]/[longitude], east positive, in degrees.
  static double at({
    required double latitude,
    required double longitude,
    required DateTime when,
    double altitudeKm = 0,
  }) {
    const double a = 6378.137;
    const double b = 6356.7523142;
    const double re = 6371.2;
    final double a2 = a * a;
    final double b2 = b * b;
    final double c2 = a2 - b2;
    final double a4 = a2 * a2;
    final double b4 = b2 * b2;
    final double c4 = a4 - b4;

    final double rlat = latitude * _deg;
    final double rlon = longitude * _deg;
    final double srlat = math.sin(rlat);
    final double crlat = math.cos(rlat);
    final double srlat2 = srlat * srlat;
    final double crlat2 = crlat * crlat;
    final double q = math.sqrt(a2 - c2 * srlat2);
    final double q1 = altitudeKm * q;
    final double q2 = math.pow((q1 + a2) / (q1 + b2), 2).toDouble();
    final double ct = srlat / math.sqrt(q2 * crlat2 + srlat2);
    final double st = math.sqrt(1 - ct * ct);
    final double r2 =
        altitudeKm * altitudeKm + 2 * q1 + (a4 - c4 * srlat2) / (q * q);
    final double r = math.sqrt(r2);
    final double d = math.sqrt(a2 * crlat2 + b2 * srlat2);
    final double ca = (altitudeKm + d) / r;
    final double sa = c2 * crlat * srlat / (r * d);

    final double dt = _decimalYear(when) - _epoch;

    // Schmidt quasi-normalised Legendre functions and their theta derivative.
    final List<List<double>> p = List<List<double>>.generate(
      13,
      (_) => List<double>.filled(13, 0),
    );
    final List<List<double>> dp = List<List<double>>.generate(
      13,
      (_) => List<double>.filled(13, 0),
    );
    p[0][0] = 1;
    for (int n = 1; n <= 12; n++) {
      for (int m = 0; m <= n; m++) {
        if (n == m) {
          p[n][m] = st * p[n - 1][m - 1];
          dp[n][m] = st * dp[n - 1][m - 1] + ct * p[n - 1][m - 1];
        } else if (n == 1) {
          p[n][m] = ct * p[n - 1][m];
          dp[n][m] = ct * dp[n - 1][m] - st * p[n - 1][m];
        } else {
          final double k = ((n - 1) * (n - 1) - m * m) / ((2 * n - 1) * (2 * n - 3));
          p[n][m] = ct * p[n - 1][m] - k * p[n - 2][m];
          dp[n][m] = ct * dp[n - 1][m] - st * p[n - 1][m] - k * dp[n - 2][m];
        }
      }
    }

    double br = 0;
    double bt = 0;
    double bp = 0;
    for (final List<double> c in _coefficients) {
      final int n = c[0].toInt();
      final int m = c[1].toInt();
      final double g = c[2] + c[4] * dt;
      final double h = c[3] + c[5] * dt;
      final double norm = _snorm[n][m];
      final double pn = p[n][m] * norm;
      final double dpn = dp[n][m] * norm;
      final double cosm = math.cos(m * rlon);
      final double sinm = math.sin(m * rlon);
      final double scale = math.pow(re / r, n + 2).toDouble();
      br += (g * cosm + h * sinm) * scale * (n + 1) * pn;
      bt -= (g * cosm + h * sinm) * scale * dpn;
      bp += m * (g * sinm - h * cosm) * scale * pn;
    }
    // The east component carries a 1 / sin(colatitude) factor.
    if (st > 1e-10) {
      bp /= st;
    }

    final double bx = -bt * ca - br * sa;
    final double by = bp;
    return math.atan2(by, bx) / _deg;
  }

  /// Schmidt normalisation factors for the degree-12 expansion, computed the
  /// way the WMM reference implementation builds them.
  static final List<List<double>> _snorm = _buildSnorm();

  static List<List<double>> _buildSnorm() {
    final List<List<double>> s =
        List<List<double>>.generate(13, (_) => List<double>.filled(13, 0));
    s[0][0] = 1;
    for (int n = 1; n <= 12; n++) {
      s[n][0] = s[n - 1][0] * (2 * n - 1) / n;
      int j = 2;
      for (int m = 1; m <= n; m++) {
        s[n][m] = s[n][m - 1] * math.sqrt(((n - m + 1) * j) / (n + m));
        j = 1;
      }
    }
    return s;
  }

  static double _decimalYear(DateTime when) {
    final DateTime utc = when.toUtc();
    final int days = DateTime.utc(utc.year, 12, 31).difference(DateTime.utc(utc.year)).inDays + 1;
    final int dayOfYear = utc.difference(DateTime.utc(utc.year)).inDays;
    return utc.year + dayOfYear / days;
  }
}
