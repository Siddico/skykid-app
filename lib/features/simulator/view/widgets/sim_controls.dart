import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../../../widgets/compact_dropdown.dart';
import '../../../../widgets/compact_number_field.dart';
import '../../../../widgets/sky_checkbox.dart';
import '../../../../widgets/sky_chip.dart';
import '../../viewmodel/simulator_viewmodel.dart';

/// The `.ctl` row: connect, go, tracking toggle, clock speed and coordinates.
class SimControls extends StatelessWidget {
  const SimControls({
    super.key,
    required this.connected,
    required this.canGo,
    required this.keepTracking,
    required this.clockSpeed,
    required this.latitude,
    required this.longitude,
    required this.onToggleConnection,
    required this.onGo,
    required this.onKeepTrackingChanged,
    required this.onClockSpeedChanged,
    required this.onLatitudeChanged,
    required this.onLongitudeChanged,
    required this.onUseMyLocation,
    required this.onLocationAction,
    this.locationAction,
  });

  static const List<double> clockSpeeds = <double>[1, 60, 600];

  final bool connected;
  final bool canGo;
  final bool keepTracking;
  final double clockSpeed;
  final double latitude;
  final double longitude;
  final VoidCallback onToggleConnection;
  final VoidCallback onGo;
  final ValueChanged<bool> onKeepTrackingChanged;
  final ValueChanged<double> onClockSpeedChanged;
  final ValueChanged<double> onLatitudeChanged;
  final ValueChanged<double> onLongitudeChanged;
  final VoidCallback onUseMyLocation;

  /// The next step after a location attempt failed, when there is one.
  final LocationAction? locationAction;
  final VoidCallback onLocationAction;

  static String _actionLabel(LocationAction action) {
    switch (action) {
      case LocationAction.openAppSettings:
        return SkyStrings.openAppSettings;
      case LocationAction.openLocationSettings:
        return SkyStrings.openLocationSettings;
      case LocationAction.retry:
        return SkyStrings.tryAgain;
    }
  }

  String _clockLabel(double speed) {
    switch (speed) {
      case 60:
        return SkyStrings.clock60;
      case 600:
        return SkyStrings.clock600;
      default:
        return SkyStrings.clockRealTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final TextStyle labelStyle = SkyTypography.sans(
      fontSize: 12,
      color: sky.mute,
    );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        SkyChip(
          label: connected ? SkyStrings.connected : SkyStrings.connect,
          active: connected,
          onTap: onToggleConnection,
        ),
        SkyChip(label: SkyStrings.go, enabled: canGo, onTap: onGo),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SkyCheckbox(value: keepTracking, onChanged: onKeepTrackingChanged),
            const SizedBox(width: 4),
            Text(SkyStrings.keepTracking, style: labelStyle),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(SkyStrings.clock, style: labelStyle),
            const SizedBox(width: 4),
            CompactDropdown<double>(
              value: clockSpeed,
              options: clockSpeeds,
              labelOf: _clockLabel,
              onChanged: onClockSpeedChanged,
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(SkyStrings.latitude, style: labelStyle),
            const SizedBox(width: 4),
            CompactNumberField(
              value: latitude,
              onSubmitted: onLatitudeChanged,
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(SkyStrings.longitude, style: labelStyle),
            const SizedBox(width: 4),
            CompactNumberField(
              value: longitude,
              onSubmitted: onLongitudeChanged,
            ),
          ],
        ),
        SkyChip(label: SkyStrings.useMyLocation, onTap: onUseMyLocation),
        // The way out of a failed attempt sits beside the message it belongs
        // to, filled in so it reads as the thing to tap.
        if (locationAction != null)
          SkyChip(
            label: _actionLabel(locationAction!),
            active: true,
            onTap: onLocationAction,
          ),
      ],
    );
  }
}
