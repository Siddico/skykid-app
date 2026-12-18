import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';

/// The interactive stage of the simulator.
///
/// The original page renders one SVG whose viewBox is 1400x614 and whose
/// artwork is a hand-drawn raster sketch with three animated overlays: the
/// tube image rotates about (274, 228), the azimuth dot travels on an ellipse
/// around (278, 330) and the phone overlays sit at fixed coordinates. Every
/// coordinate, size and transform below is copied from that SVG, so the
/// drawing matches the site pixel for pixel.
class StageView extends StatelessWidget {
  const StageView({
    super.key,
    required this.azimuth,
    required this.altitude,
    required this.targetShortName,
    required this.targetLabel,
    required this.connected,
    required this.slewing,
    required this.onConnect,
    required this.onGo,
  });

  static const double _width = SkyLayout.stageWidth;
  static const double _height = SkyLayout.stageHeight;
  static const double _tubePivotX = 274;
  static const double _tubePivotY = 228;
  static const double _tubeRestAngle = 46;
  static const double _dotCenterX = 278;
  static const double _dotCenterY = 330;
  static const double _dotRadiusX = 46;
  static const double _dotRadiusY = 8;
  static const double _bluetoothX = 885;
  static const double _bluetoothY = 362;
  static const double _goX = 1045;
  static const double _goY = 298;

  /// `OBJ[0].n.split(' ')[0].toUpperCase()`: the one patch the artwork bakes in.
  static const String _bakedInPatchTarget = 'SATURN';

  final double azimuth;
  final double altitude;
  final String targetShortName;
  final String targetLabel;
  final bool connected;
  final bool slewing;
  final VoidCallback onConnect;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final double radians = azimuth * math.pi / 180;
    final double dotX = _dotCenterX + _dotRadiusX * math.sin(radians);
    final double dotY = _dotCenterY - _dotRadiusY * math.cos(radians);
    final double tubeAngle = (_tubeRestAngle - altitude) * math.pi / 180;

    // `.stagebox` is border-box: the 1px frame sits inside the column and the
    // drawing fills the content box, so the SVG gets the full column width.
    return Semantics(
      container: true,
      label: SkyStrings.stageLabel,
      child: Container(
      decoration: BoxDecoration(
        border: Border.all(color: sky.line),
        borderRadius: BorderRadius.circular(SkyLayout.stageRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SkyLayout.stageRadius - 1),
        child: ColoredBox(
          color: sky.stage,
          child: AspectRatio(
            aspectRatio: _width / _height,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: _width,
                height: _height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned.fill(
                      child: Image.asset(
                        'assets/stage/bg.jpeg',
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    Positioned.fill(
                      child: Transform(
                        transform: Matrix4.identity()
                          ..translateByDouble(_tubePivotX, _tubePivotY, 0, 1)
                          ..rotateZ(tubeAngle)
                          ..translateByDouble(-_tubePivotX, -_tubePivotY, 0, 1),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Positioned(
                              left: 165,
                              top: 125,
                              width: 215,
                              height: 200,
                              child: Image.asset(
                                'assets/stage/tube.png',
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 250,
                      top: 205,
                      width: 102,
                      height: 135,
                      child: Image.asset(
                        'assets/stage/base.png',
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    _logo(),
                    _azimuthDot(sky, dotX, dotY),
                    _bluetooth(sky),
                    _goButton(sky),
                    _readouts(sky),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _logo() {
    return Positioned(
      left: 1012,
      top: 233,
      child: Container(
        width: 62,
        height: 22,
        alignment: Alignment.centerLeft,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFFF7F7F7),
              Color(0xFFF5F5F5),
              Color(0xFFEBEBEB),
              Color(0xFFE2E2E2),
            ],
            stops: <double>[0, 0.62, 0.85, 1],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 3),
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: SkyStrings.skykidLogoLight,
                  style: const TextStyle(color: Color(0xFF8C8C8C)),
                ),
                TextSpan(
                  text: SkyStrings.skykidLogoDark,
                  style: const TextStyle(color: Color(0xFF111111)),
                ),
              ],
            ),
            style: SkyTypography.hand(fontSize: 23, height: 1),
            maxLines: 1,
          ),
        ),
      ),
    );
  }

  Widget _azimuthDot(SkyColors sky, double dotX, double dotY) {
    return Positioned(
      left: dotX - 5,
      top: dotY - 5,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: sky.ind,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
      ),
    );
  }

  Widget _bluetooth(SkyColors sky) {
    return Positioned(
      left: _bluetoothX - 24,
      top: _bluetoothY - 24,
      child: Semantics(
        button: true,
        label: SkyStrings.bluetoothToggle,
        child: GestureDetector(
        onTap: onConnect,
        behavior: HitTestBehavior.opaque,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: sky.ind.withValues(alpha: connected ? 0.55 : 0),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _goButton(SkyColors sky) {
    // The base sketch already has the "GO ON SATURN" patch drawn into it, so
    // the site hides the live patch for Saturn and shows it for everything
    // else; drawing it on Saturn would print the name twice.
    final bool showPatch =
        targetShortName.isNotEmpty && targetShortName != _bakedInPatchTarget;
    final double patchFontSize = showPatch
        ? math.min(14, 70 / targetShortName.length)
        : 13;
    return Positioned(
      left: _goX - 30,
      top: _goY - 30,
      child: Semantics(
        button: true,
        label: SkyStrings.goToSelected,
        child: GestureDetector(
        onTap: onGo,
        behavior: HitTestBehavior.opaque,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (showPatch)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF6F6F6),
                      shape: BoxShape.circle,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          SkyStrings.goOn,
                          style: SkyTypography.hand(
                            fontSize: 11,
                            color: const Color(0xFF999999),
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          targetShortName,
                          style: SkyTypography.hand(
                            fontSize: patchFontSize,
                            color: const Color(0xFF111111),
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: slewing ? sky.ind : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _readouts(SkyColors sky) {
    final TextStyle style = SkyTypography.hand(
      fontSize: 20,
      height: 1.3,
      color: sky.ind,
    );
    return Positioned(
      left: 28,
      top: 99,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('${SkyStrings.readoutAzimuth} ${azimuth.toStringAsFixed(1)}°', style: style),
          Text('${SkyStrings.readoutAltitude} ${altitude.toStringAsFixed(1)}°', style: style),
          Text('${SkyStrings.readoutTarget} $targetLabel', style: style),
        ],
      ),
    );
  }
}
