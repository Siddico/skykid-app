import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// The Thuraya mark: the telescope from the project sketch, drawn as clean
/// vectors, aimed at the seven stars of the Pleiades.
///
/// Every coordinate below is authored on the same 96x96 grid as
/// `assets/brand/thuraya_mark.svg`, so the app and the exported artwork are the
/// same drawing. Nothing here is a bitmap: the splash animates the parts of
/// this mark separately, so the mount, the tube and the stars are drawn on
/// their own.
abstract final class ThurayaMark {
  /// Side of the drawing grid.
  static const double grid = 96;

  /// Centre of the drawing's ink, used to centre the mark optically.
  static const Offset inkCenter = Offset(55.8, 49.35);

  /// The axle the tube turns on.
  static const Offset pivot = Offset(41, 52);

  /// The tube's resting angle: 30° above the horizon, pointing up and right.
  static const double tilt = -30 * math.pi / 180;

  static const double tubeLength = 40;
  static const double tubeWidth = 8.8;

  /// How far the tube's back end sits behind the pivot.
  static const double tubeBack = 3;

  /// Distance from the pivot to the middle of the tube.
  static const double tubeCenterAlong = (tubeLength - tubeBack) / 2;

  /// The seven stars, as (x, y, radius) on the grid.
  static const List<(double, double, double)> stars =
      <(double, double, double)>[
        (77.0, 28.5, 1.3),
        (74.5, 21.0, 1.55),
        (77.0, 13.5, 1.35),
        (83.5, 9.5, 1.85),
        (90.0, 12.5, 1.5),
        (91.5, 20.5, 1.4),
        (85.5, 25.0, 1.3),
      ];

  /// Side of the badge grid: the mark inside its two rings, as in the chosen
  /// logo. `assets/brand/thuraya_badge.svg` is the same drawing.
  static const double badgeGrid = 128;

  /// Centre of the badge.
  static const Offset badgeCentre = Offset(64, 64);

  /// How much the telescope shrinks so it sits inside the rings with air.
  static const double badgeScale = 0.70;

  /// The rings, and how heavy each one is on the badge grid.
  static const double innerRingRadius = 50.0;
  static const double innerRingWidth = 3.6;
  static const double outerRingRadius = 62.0;
  static const double outerRingWidth = 2.2;

  /// A ring drawn by hand: a circle with a small, fixed wobble, so it reads as
  /// inked rather than machine-drawn.
  static Path handRing(
    double radius, {
    double wobble = 0.014,
    double phase = 2.1,
    int points = 180,
  }) {
    final Path path = Path();
    for (int i = 0; i <= points; i++) {
      final double a = 2 * math.pi * i / points;
      final double r =
          radius *
          (1 +
              wobble * math.sin(3 * a + phase) +
              wobble * 0.55 * math.cos(5 * a - phase * 1.3));
      final Offset point = badgeCentre + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  /// The two rings, inner first.
  static Path get innerRing => handRing(innerRingRadius, wobble: 0.012, phase: 0.4);
  static Path get outerRing => handRing(outerRingRadius);

  /// Where a point of the plain mark lands on the badge grid.
  static Offset toBadge(Offset point) =>
      badgeCentre + (point - inkCenter) * badgeScale;

  /// The matrix that puts mark-space geometry on the badge grid.
  static Float64List get badgeTransform {
    final Offset origin = toBadge(Offset.zero);
    return Float64List.fromList(<double>[
      badgeScale, 0, 0, 0, //
      0, badgeScale, 0, 0, //
      0, 0, 1, 0, //
      origin.dx, origin.dy, 0, 1, //
    ]);
  }

  /// The tapered neck that carries the tube on the base.
  static Path get columnPath => Path()
    ..moveTo(39.4, 45.4)
    ..lineTo(46.6, 45.4)
    ..lineTo(48.6, 57.4)
    ..lineTo(37.4, 57.4)
    ..close();

  /// The round base the neck stands on.
  static RRect get base =>
      RRect.fromLTRBR(32.5, 56.6, 55.5, 63.0, Radius.circular(3.2));

  /// Draws the tripod and the base, without the tube.
  static void paintMount(Canvas canvas, Color color, {double opacity = 1}) {
    final Color c = color.withValues(alpha: color.a * opacity);
    final Paint stroke = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()
      ..color = c
      ..style = PaintingStyle.fill;

    canvas.drawLine(const Offset(42.5, 62.6), const Offset(25.0, 87.8), stroke);
    canvas.drawLine(const Offset(48.5, 62.6), const Offset(66.0, 87.8), stroke);
    canvas.drawLine(
      const Offset(45.5, 63.0),
      const Offset(45.5, 83.4),
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(const Offset(21.4, 88.4), const Offset(28.6, 88.4), stroke);
    canvas.drawLine(const Offset(62.4, 88.4), const Offset(69.6, 88.4), stroke);

    canvas.drawRRect(base, fill);
    canvas.drawPath(columnPath, fill);
  }

  /// The breathing room that keeps the tube clear of the mount, drawn in the
  /// colour of whatever sits behind the mark.
  static void paintTubeGap(
    Canvas canvas,
    Color knock, {
    double angle = 0,
    Offset shift = Offset.zero,
    double opacity = 1,
  }) {
    _withTubeFrame(canvas, angle, shift, () {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(pivot.dx + tubeCenterAlong, pivot.dy),
            width: tubeLength + 3.0,
            height: tubeWidth + 3.0,
          ),
          Radius.circular((tubeWidth + 3.0) / 2),
        ),
        Paint()
          ..color = knock.withValues(alpha: knock.a * opacity)
          ..style = PaintingStyle.fill,
      );
    });
  }

  /// Draws the tube over the mount.
  ///
  /// [angle] turns the tube about [pivot] on top of its resting [tilt], which
  /// is how the splash settles it and how the stage aims it.
  static void paintTube(
    Canvas canvas,
    Color color, {
    double angle = 0,
    Offset shift = Offset.zero,
    double opacity = 1,
  }) {
    _withTubeFrame(canvas, angle, shift, () {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(pivot.dx + tubeCenterAlong, pivot.dy),
            width: tubeLength,
            height: tubeWidth,
          ),
          const Radius.circular(tubeWidth / 2),
        ),
        Paint()
          ..color = color.withValues(alpha: color.a * opacity)
          ..style = PaintingStyle.fill,
      );
    });
  }

  /// Runs [body] in the tube's own frame: turned about the pivot, shifted, and
  /// back in drawing coordinates.
  static void _withTubeFrame(
    Canvas canvas,
    double angle,
    Offset shift,
    void Function() body,
  ) {
    canvas.save();
    canvas.translate(shift.dx, shift.dy);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(tilt + angle);
    canvas.translate(-pivot.dx, -pivot.dy);
    body();
    canvas.restore();
  }

  /// Draws one of the seven stars at [index], scaled by [scale].
  static void paintStar(
    Canvas canvas,
    int index,
    Color color, {
    double scale = 1,
    double opacity = 1,
  }) {
    final (double x, double y, double r) = stars[index];
    if (scale <= 0 || opacity <= 0) {
      return;
    }
    canvas.drawCircle(
      Offset(x, y),
      r * scale,
      Paint()..color = color.withValues(alpha: color.a * opacity),
    );
  }
}
