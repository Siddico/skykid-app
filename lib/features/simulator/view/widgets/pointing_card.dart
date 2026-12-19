import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../model/pointing.dart';
import '../../model/sensor_pointing.dart';

/// One catalog object as the card needs it: where it is in the sky right now.
class PointingTarget {
  const PointingTarget({
    required this.name,
    required this.altitude,
    required this.azimuth,
  });

  final String name;
  final double altitude;
  final double azimuth;
}

/// The card under the status line that says where the phone is aimed and which
/// object it is closest to.
///
/// It never guesses: before the first reading, and on a phone without these
/// sensors, it says so in one muted line instead of showing a bearing.
class PointingCard extends StatelessWidget {
  const PointingCard({
    super.key,
    required this.sensors,
    required this.targets,
    this.matchWithin = 5,
  });

  final SensorPointing sensors;
  final List<PointingTarget> targets;

  /// How close, in degrees, the phone has to be aimed for an object to count.
  final double matchWithin;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return ListenableBuilder(
      listenable: sensors,
      builder: (BuildContext context, Widget? _) {
        final Pointing? pointing = sensors.pointing;
        final Widget content;
        if (sensors.unavailable) {
          content = _line(sky, SkyStrings.sensorsUnavailable);
        } else if (pointing == null) {
          content = _line(sky, SkyStrings.sensorsWaiting);
        } else {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(SkyStrings.pointingLabel, style: _muted(sky)),
                  const SizedBox(width: 8),
                  Text(
                    SkyStrings.pointingReadout(
                      pointing.azimuth.round(),
                      pointing.altitude.round(),
                    ),
                    style: SkyTypography.sans(
                      fontSize: SkyLayout.statusFontSize,
                      height: SkyTypography.bodyHeight,
                      color: sky.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(_closest(pointing), style: _muted(sky)),
            ],
          );
        }
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: sky.paper,
            borderRadius: BorderRadius.circular(SkyLayout.cardRadius),
            border: Border.all(color: sky.line),
          ),
          child: content,
        );
      },
    );
  }

  Text _line(SkyColors sky, String text) => Text(text, style: _muted(sky));

  TextStyle _muted(SkyColors sky) => SkyTypography.sans(
        fontSize: SkyLayout.noteFontSize,
        height: SkyTypography.bodyHeight,
        color: sky.mute,
      );

  String _closest(Pointing pointing) {
    PointingTarget? best;
    double bestSeparation = double.infinity;
    for (final PointingTarget target in targets) {
      final double separation = PointingSolver.separation(
        pointing,
        target.altitude,
        target.azimuth,
      );
      if (separation < bestSeparation) {
        bestSeparation = separation;
        best = target;
      }
    }
    if (best == null || bestSeparation > matchWithin) {
      return SkyStrings.pointingNoObject;
    }
    return SkyStrings.pointingClosest(best.name, bestSeparation.round());
  }
}
