import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PathMetric, Tangent;

import 'package:material_ui/material_ui.dart';

import '../../../core/brand/thuraya_mark.dart';
import '../../../core/sky_strings.dart';
import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_typography.dart';

/// When each beat of the splash lands, as a fraction of [SplashTimeline.duration].
///
/// The pen draws the mount first, then the tube; the stars of the Pleiades
/// light up as the last strokes land, and the name wipes in underneath while
/// the camera is still creeping forward.
abstract final class SplashTimeline {
  /// How long the splash takes before it asks to be dismissed.
  static const Duration duration = Duration(milliseconds: 3000);

  /// The dust fades up as the camera starts its slow push in.
  static const double dustStart = 0.00;
  static const double dustEnd = 0.22;
  static const double zoomAmount = 0.12;

  /// The pen closes the badge's two rings first, in one quick circle each.
  static const double outerRingStart = 0.03;
  static const double outerRingEnd = 0.16;
  static const double innerRingStart = 0.05;
  static const double innerRingEnd = 0.19;

  /// The pen draws the mount: legs, feet, base, neck.
  static const double mountStart = 0.15;
  static const double mountEnd = 0.33;

  /// Then the tube, last, so it reads as being set on the mount.
  static const double tubeStart = 0.32;
  static const double tubeEnd = 0.46;

  /// The seven stars pop in once the drawing is down.
  static const double starsStart = 0.44;
  static const double starStagger = 0.035;
  static const double starFade = 0.11;

  /// "Thuraya" wipes in, and the rule under it draws itself.
  static const double nameStart = 0.56;
  static const double nameEnd = 0.75;
  static const double ruleStart = 0.62;
  static const double ruleEnd = 0.82;
}

/// The opening screen: a glowing pen draws the mark out of the dark, the
/// Pleiades light up, and the name wipes in under it.
///
/// It is a widget, not an image, so the same animation plays at every screen
/// size and nothing is blurred by scaling a bitmap.
class ThurayaSplash extends StatefulWidget {
  const ThurayaSplash({super.key, this.onFinished});

  /// Called once the animation has played through.
  final VoidCallback? onFinished;

  @override
  State<ThurayaSplash> createState() => _ThurayaSplashState();
}

class _ThurayaSplashState extends State<ThurayaSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashTimeline.duration,
  );
  bool _reducedMotionChecked = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onFinished?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reducedMotionChecked) {
      return;
    }
    _reducedMotionChecked = true;
    // With "remove animations" turned on, show the finished screen and move on.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const SkyColors sky = SkyColors.dark;
    return Semantics(
      label: SkyStrings.brandName,
      child: AbsorbPointer(
        child: Material(
          color: sky.bg,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double shortSide = math.min(
                constraints.maxWidth,
                constraints.maxHeight,
              );
              final double markSize = (shortSide * 0.62).clamp(104.0, 360.0);
              final double nameSize = (markSize * 0.19).clamp(20.0, 42.0);
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: markSize,
                        height: markSize,
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (BuildContext context, Widget? child) {
                              final double p = _controller.value;
                              return Transform.scale(
                                scale: 1 + SplashTimeline.zoomAmount * p,
                                child: CustomPaint(painter: _PenPainter(p)),
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: markSize * 0.11),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (BuildContext context, Widget? child) {
                          return _Wordmark(
                            progress: _controller.value,
                            fontSize: nameSize,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// "Thuraya" wiped in from the left, with a rule drawing itself underneath.
class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.progress, required this.fontSize});

  final double progress;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final double name = _segment(
      progress,
      SplashTimeline.nameStart,
      SplashTimeline.nameEnd,
      Curves.easeInOutCubic,
    );
    final double rule = _segment(
      progress,
      SplashTimeline.ruleStart,
      SplashTimeline.ruleEnd,
      Curves.easeInOutCubic,
    );
    final TextStyle style = SkyTypography.sans(
      fontSize: fontSize,
      height: 1.05,
      fontWeight: FontWeight.w600,
      color: SkyColors.dark.ink,
    ).copyWith(letterSpacing: 0.6);
    // Measured once so the rule under the word is exactly as wide as the word,
    // whatever the platform's font metrics turn out to be.
    final TextPainter painter = TextPainter(
      text: TextSpan(text: SkyStrings.brandName, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRect(
          clipper: _WipeClipper(name),
          child: SizedBox(
            width: width,
            child: Text(
              SkyStrings.brandName,
              maxLines: 1,
              softWrap: false,
              style: style,
            ),
          ),
        ),
        SizedBox(height: fontSize * 0.24),
        SizedBox(
          width: width * rule.clamp(0.0, 1.0),
          height: math.max(2, fontSize * 0.055),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: SkyColors.dark.ind,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}

/// Reveals its child from the left as [fraction] goes 0 → 1.
class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(_WipeClipper oldClipper) => oldClipper.fraction != fraction;
}

/// One stroke of the drawing, and when the pen travels along it.
class _Stroke {
  const _Stroke(this.path, this.start, this.end, {this.width = 2.0});

  final Path path;
  final double start;
  final double end;

  /// Weight of the ink line on the badge grid.
  final double width;
}

/// Draws the mark as line art with a glowing pen, plus the dust around it.
class _PenPainter extends CustomPainter {
  _PenPainter(this.progress);

  final double progress;

  static final List<_Stroke> _strokes = _buildStrokes();

  /// A fixed scatter of dust, so the sky is never empty and never different.
  static final List<(double, double, double, double)> _dust = _buildDust();

  /// Middle of the seven stars; the splash opens the cluster out from here.
  static final Offset _starCentre =
      ThurayaMark.stars
          .map(((double, double, double) s) => Offset(s.$1, s.$2))
          .reduce((Offset a, Offset b) => a + b) /
      ThurayaMark.stars.length.toDouble();

  static List<(double, double, double, double)> _buildDust() {
    final math.Random random = math.Random(7);
    return List<(double, double, double, double)>.generate(44, (int i) {
      return (
        random.nextDouble() * ThurayaMark.badgeGrid,
        random.nextDouble() * ThurayaMark.badgeGrid,
        0.18 + random.nextDouble() * 0.42,
        0.10 + random.nextDouble() * 0.35,
      );
    });
  }

  static Path _rotated(Path path, double angle) {
    final Matrix4 matrix = Matrix4.identity()
      ..translateByDouble(ThurayaMark.pivot.dx, ThurayaMark.pivot.dy, 0, 1)
      ..rotateZ(angle)
      ..translateByDouble(-ThurayaMark.pivot.dx, -ThurayaMark.pivot.dy, 0, 1);
    return path.transform(matrix.storage);
  }

  static Path _line(double x1, double y1, double x2, double y2) => Path()
    ..moveTo(x1, y1)
    ..lineTo(x2, y2);

  static List<_Stroke> _buildStrokes() {
    final Float64List badge = ThurayaMark.badgeTransform;
    Path place(Path path) => path.transform(badge);

    // The pen closes the badge first, then works up from the ground: legs,
    // feet, base, neck, and the tube last so it reads as set on the mount.
    return <_Stroke>[
      _Stroke(
        ThurayaMark.outerRing,
        SplashTimeline.outerRingStart,
        SplashTimeline.outerRingEnd,
        width: 2.2,
      ),
      _Stroke(
        ThurayaMark.innerRing,
        SplashTimeline.innerRingStart,
        SplashTimeline.innerRingEnd,
        width: 2.2,
      ),
      _Stroke(place(_line(42.5, 62.6, 25.0, 87.8)), 0.19, 0.25, width: 1.6),
      _Stroke(place(_line(48.5, 62.6, 66.0, 87.8)), 0.22, 0.28, width: 1.6),
      _Stroke(place(_line(45.5, 63.0, 45.5, 83.4)), 0.25, 0.30, width: 1.5),
      _Stroke(place(_line(21.4, 88.4, 28.6, 88.4)), 0.28, 0.30, width: 1.6),
      _Stroke(place(_line(62.4, 88.4, 69.6, 88.4)), 0.29, 0.31, width: 1.6),
      _Stroke(place(Path()..addRRect(ThurayaMark.base)), 0.30, 0.35, width: 1.5),
      _Stroke(place(ThurayaMark.columnPath), 0.33, 0.38, width: 1.5),
      _Stroke(
        place(
          _rotated(
            Path()..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset(
                    ThurayaMark.pivot.dx + ThurayaMark.tubeCenterAlong,
                    ThurayaMark.pivot.dy,
                  ),
                  width: ThurayaMark.tubeLength,
                  height: ThurayaMark.tubeWidth,
                ),
                const Radius.circular(ThurayaMark.tubeWidth / 2),
              ),
            ),
            ThurayaMark.tilt,
          ),
        ),
        0.34,
        0.46,
        width: 1.6,
      ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / ThurayaMark.badgeGrid;
    canvas.save();
    canvas.translate(
      size.width / 2 - scale * ThurayaMark.badgeCentre.dx,
      size.height / 2 - scale * ThurayaMark.badgeCentre.dy,
    );
    canvas.scale(scale);

    _paintDust(canvas);
    _paintHalo(canvas);
    _paintStrokes(canvas);
    _paintStars(canvas);

    canvas.restore();
  }

  void _paintDust(Canvas canvas) {
    final double fade = _segment(
      progress,
      SplashTimeline.dustStart,
      SplashTimeline.dustEnd,
      Curves.easeOut,
    );
    if (fade <= 0) {
      return;
    }
    for (int i = 0; i < _dust.length; i++) {
      final (double x, double y, double r, double a) = _dust[i];
      final double drift = (progress - SplashTimeline.dustStart) * 3.0;
      final double twinkle = 0.75 + 0.25 * math.sin(progress * 7 + i * 1.7);
      canvas.drawCircle(
        Offset(x, y - drift * (0.4 + (i % 5) * 0.15)),
        r,
        Paint()
          ..color = SkyColors.dark.ink.withValues(
            alpha: a * fade * twinkle * 0.55,
          ),
      );
    }
  }

  /// The soft light the pen leaves behind the mark.
  void _paintHalo(Canvas canvas) {
    final double glow = _segment(progress, 0.10, 0.78, Curves.easeOut);
    if (glow <= 0) {
      return;
    }
    final Offset centre = ThurayaMark.badgeCentre + const Offset(0, 4);
    for (final (double radius, double alpha) in <(double, double)>[
      (88, 0.10),
      (58, 0.16),
    ]) {
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              SkyColors.dark.ind.withValues(alpha: alpha * glow),
              SkyColors.dark.ind.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }
  }

  void _paintStrokes(Canvas canvas) {
    final Paint glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = SkyColors.dark.ind.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4);
    final Paint ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = SkyColors.dark.ink;

    for (final _Stroke stroke in _strokes) {
      final double t = _segment(
        progress,
        stroke.start,
        stroke.end,
        Curves.easeInOutSine,
      );
      if (t <= 0) {
        continue;
      }
      final Path drawn = _partial(stroke.path, t);
      canvas.drawPath(drawn, glow..strokeWidth = stroke.width * 2.7);
      canvas.drawPath(drawn, ink..strokeWidth = stroke.width);
      if (t < 1) {
        _paintPenTip(canvas, stroke.path, t);
      }
    }
  }

  void _paintPenTip(Canvas canvas, Path path, double t) {
    for (final PathMetric metric in path.computeMetrics()) {
      final Tangent? tangent = metric.getTangentForOffset(metric.length * t);
      final Offset? point = tangent?.position;
      if (point == null) {
        continue;
      }
      canvas.drawCircle(
        point,
        3.4,
        Paint()..color = SkyColors.dark.ind.withValues(alpha: 0.35),
      );
      canvas.drawCircle(point, 1.5, Paint()..color = SkyColors.dark.ink);
    }
  }

  void _paintStars(Canvas canvas) {
    for (int i = 0; i < ThurayaMark.stars.length; i++) {
      final double start =
          SplashTimeline.starsStart + i * SplashTimeline.starStagger;
      final double appear = _segment(
        progress,
        start,
        start + SplashTimeline.starFade,
        Curves.easeOutBack,
      );
      if (appear <= 0) {
        continue;
      }
      final double flash =
          1 - _segment(progress, start, start + 0.10, Curves.easeOut);
      // Same constellation as the mark, opened out a little so seven outlined
      // stars stay seven stars instead of one bright cluster.
      final (double x, double y, double r) = ThurayaMark.stars[i];
      final Offset badgeCentre = ThurayaMark.toBadge(_starCentre);
      final Offset centre =
          badgeCentre +
          (ThurayaMark.toBadge(Offset(x, y)) - badgeCentre) * 1.38;
      final double radius =
          (r * 2.1 * ThurayaMark.badgeScale) *
          (appear.clamp(0.0, 1.3) + flash * 0.7);
      final Path star = _starPath(centre, radius);
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = SkyColors.dark.ind.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15
          ..strokeJoin = StrokeJoin.round
          ..color = SkyColors.dark.ink.withValues(
            alpha: appear.clamp(0.0, 1.0),
          ),
      );
    }
  }

  /// A five-pointed star, drawn the way the reference does.
  static Path _starPath(Offset centre, double outer) {
    final double inner = outer * 0.42;
    final Path path = Path();
    for (int i = 0; i < 10; i++) {
      final double radius = i.isEven ? outer : inner;
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final Offset point = Offset(
        centre.dx + radius * math.cos(angle),
        centre.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  static Path _partial(Path path, double t) {
    if (t >= 1) {
      return path;
    }
    final Path out = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * t), Offset.zero);
    }
    return out;
  }

  @override
  bool shouldRepaint(_PenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Progress of [value] through the window [start]..[end], curved.
double _segment(double value, double start, double end, Curve curve) {
  if (end <= start) {
    return value >= end ? 1 : 0;
  }
  return curve.transform(((value - start) / (end - start)).clamp(0.0, 1.0));
}
