import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/brand/thuraya_mark.dart';
import '../../../core/sky_strings.dart';
import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_typography.dart';

/// When each beat of the splash lands, as a fraction of [ThurayaSplash.duration].
///
/// The beats overlap on purpose: the stars are still arriving as the tripod
/// starts to rise, and the tube settles while the name comes up, so the whole
/// thing reads as one movement instead of four steps.
abstract final class SplashTimeline {
  /// How long the splash takes before it asks to be dismissed.
  static const Duration duration = Duration(milliseconds: 2200);

  /// The stars of the Pleiades fade in one after another.
  static const double starsStart = 0.00;
  static const double starStagger = 0.022;
  static const double starFade = 0.16;

  /// The tripod rises into place from below the frame.
  static const double mountStart = 0.14;
  static const double mountEnd = 0.58;

  /// The tube swings down from above and settles on the mount.
  static const double tubeStart = 0.26;
  static const double tubeEnd = 0.74;

  /// "Thuraya" rises into place, then "ثريا" follows under it.
  static const double nameStart = 0.56;
  static const double nameEnd = 0.84;
  static const double arabicStart = 0.64;
  static const double arabicEnd = 0.92;

  /// How far the tube swings in, and how far above its rest it starts.
  static const double tubeSwingIn = -38 * math.pi / 180;
  static const double tubeDropIn = -24;
  static const double mountRiseIn = 18;
}

/// The opening screen: the mark builds itself out of the dark, then the name.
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
              final double markSize = (shortSide * 0.54).clamp(120.0, 300.0);
              return Center(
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
                            return CustomPaint(
                              painter: _SplashMarkPainter(_controller.value),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: markSize * 0.10),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (BuildContext context, Widget? child) {
                        return _NameBlock(progress: _controller.value);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// "Thuraya" over "ثريا", each rising into place a beat apart.
class _NameBlock extends StatelessWidget {
  const _NameBlock({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final double name = _segment(
      progress,
      SplashTimeline.nameStart,
      SplashTimeline.nameEnd,
      Curves.easeOutCubic,
    );
    final double arabic = _segment(
      progress,
      SplashTimeline.arabicStart,
      SplashTimeline.arabicEnd,
      Curves.easeOutCubic,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Opacity(
          opacity: name,
          child: Transform.translate(
            offset: Offset(0, (1 - name) * 14),
            child: Text(
              SkyStrings.brandName,
              style: SkyTypography.sans(
                fontSize: 36,
                height: 1.05,
                fontWeight: FontWeight.w600,
                color: SkyColors.dark.ink,
              ).copyWith(letterSpacing: 0.6),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Opacity(
          opacity: arabic,
          child: Transform.translate(
            offset: Offset(0, (1 - arabic) * 10),
            child: Text(
              SkyStrings.brandNameArabic,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: SkyTypography.arabicFamily,
                fontSize: 21,
                height: 1.3,
                letterSpacing: 0,
                color: SkyColors.dark.ind,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Paints the mark beat by beat: stars, then the mount, then the tube.
class _SplashMarkPainter extends CustomPainter {
  const _SplashMarkPainter(this.progress);

  final double progress;

  /// A fixed scatter of faint background stars, so the sky is never empty.
  static const List<(double, double, double)> _faint =
      <(double, double, double)>[
        (8, 18, 0.5),
        (16, 40, 0.45),
        (6, 62, 0.4),
        (24, 8, 0.45),
        (30, 74, 0.4),
        (44, 14, 0.35),
        (52, 4, 0.4),
        (60, 40, 0.35),
        (72, 6, 0.4),
        (84, 38, 0.4),
        (90, 56, 0.35),
        (64, 62, 0.35),
        (36, 46, 0.3),
        (12, 84, 0.35),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / ThurayaMark.grid;
    canvas.save();
    canvas.translate(
      size.width / 2 - scale * ThurayaMark.inkCenter.dx,
      size.height / 2 - scale * ThurayaMark.inkCenter.dy,
    );
    canvas.scale(scale);

    _paintStars(canvas);
    _paintMount(canvas);
    // The gap and the glow are ordered so the glow washes over the gap too;
    // otherwise the gap reads as a hard dark ring around the tube.
    _paintTubeGap(canvas);
    _paintGlow(canvas);
    _paintTube(canvas);

    canvas.restore();
  }

  void _paintGlow(Canvas canvas) {
    final double glow = _segment(progress, 0.10, 0.72, Curves.easeOut);
    if (glow <= 0) {
      return;
    }
    final Offset centre = Offset(
      ThurayaMark.inkCenter.dx,
      ThurayaMark.inkCenter.dy + 6,
    );
    for (final (double radius, double alpha) in <(double, double)>[
      (68, 0.09),
      (46, 0.14),
    ]) {
      final Rect rect = Rect.fromCircle(center: centre, radius: radius);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              SkyColors.dark.ind.withValues(alpha: alpha * glow),
              SkyColors.dark.ind.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
  }

  void _paintStars(Canvas canvas) {
    final double faintIn = _segment(
      progress,
      SplashTimeline.starsStart,
      0.26,
      Curves.easeOut,
    );
    for (final (double x, double y, double r) in _faint) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = SkyColors.dark.ink.withValues(alpha: 0.45 * faintIn),
      );
    }

    // The twinkle eases off so the last frame is a clean, steady sky.
    final double twinkleAmount =
        0.14 * (1 - _segment(progress, 0.55, 0.88, Curves.easeOut));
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
      final double twinkle =
          1 -
          twinkleAmount +
          twinkleAmount * math.cos(2 * math.pi * (progress * 1.6 + i * 0.17));
      ThurayaMark.paintStar(
        canvas,
        i,
        i == 3 ? SkyColors.dark.ink : SkyColors.dark.ind,
        scale: appear.clamp(0.0, 1.2),
        opacity: appear.clamp(0.0, 1.0) * twinkle.clamp(0.0, 1.0),
      );
    }
  }

  void _paintMount(Canvas canvas) {
    final double rise = _segment(
      progress,
      SplashTimeline.mountStart,
      SplashTimeline.mountEnd,
      Curves.easeOutCubic,
    );
    if (rise <= 0) {
      return;
    }
    canvas.save();
    canvas.translate(0, (1 - rise) * SplashTimeline.mountRiseIn);
    ThurayaMark.paintMount(canvas, SkyColors.dark.ink, opacity: rise);
    canvas.restore();
  }

  void _paintTubeGap(Canvas canvas) {
    final double settle = _segment(
      progress,
      SplashTimeline.tubeStart,
      SplashTimeline.tubeEnd,
      Curves.easeOutBack,
    );
    if (settle <= 0) {
      return;
    }
    final double fade = _segment(
      progress,
      SplashTimeline.tubeStart,
      SplashTimeline.tubeStart + 0.14,
      Curves.easeOut,
    );
    ThurayaMark.paintTubeGap(
      canvas,
      SkyColors.dark.bg,
      angle: (1 - settle) * SplashTimeline.tubeSwingIn,
      shift: Offset(0, (1 - settle) * SplashTimeline.tubeDropIn),
      opacity: fade,
    );
  }

  void _paintTube(Canvas canvas) {
    final double settle = _segment(
      progress,
      SplashTimeline.tubeStart,
      SplashTimeline.tubeEnd,
      Curves.easeOutBack,
    );
    if (settle <= 0) {
      return;
    }
    final double fade = _segment(
      progress,
      SplashTimeline.tubeStart,
      SplashTimeline.tubeStart + 0.14,
      Curves.easeOut,
    );
    ThurayaMark.paintTube(
      canvas,
      SkyColors.dark.ink,
      angle: (1 - settle) * SplashTimeline.tubeSwingIn,
      shift: Offset(0, (1 - settle) * SplashTimeline.tubeDropIn),
      opacity: fade,
    );
  }

  @override
  bool shouldRepaint(_SplashMarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Progress of [value] through the window [start]..[end], curved.
double _segment(double value, double start, double end, Curve curve) {
  if (end <= start) {
    return value >= end ? 1 : 0;
  }
  return curve.transform(((value - start) / (end - start)).clamp(0.0, 1.0));
}
