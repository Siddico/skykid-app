import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../../../widgets/sky_chip.dart';
import '../../model/device_location.dart';

/// The card that answers a location attempt which produced no position.
///
/// It is drawn in the app's own card material — the paper fill, the 1px line,
/// the 16px corner and the site's typefaces — so it belongs to the screen it
/// opens over, and it always carries the one action that moves the user on.
/// Cancel closes it and leaves the screen exactly as it was.
class LocationDialog extends StatelessWidget {
  const LocationDialog({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// The copy and the action for one failure reason.
  factory LocationDialog.forFailure(
    LocationFailure failure, {
    VoidCallback? onAction,
  }) {
    switch (failure) {
      case LocationFailure.deniedForever:
        return LocationDialog(
          title: SkyStrings.locationDeniedForeverTitle,
          message: SkyStrings.locationDeniedForeverBody,
          actionLabel: SkyStrings.openAppSettings,
          onAction: onAction,
        );
      case LocationFailure.serviceDisabled:
        return LocationDialog(
          title: SkyStrings.locationServiceOffTitle,
          message: SkyStrings.locationServiceOffBody,
          actionLabel: SkyStrings.openLocationSettings,
          onAction: onAction,
        );
      case LocationFailure.denied:
        return LocationDialog(
          title: SkyStrings.locationDeniedTitle,
          message: SkyStrings.locationDeniedBody,
          actionLabel: SkyStrings.tryAgain,
          onAction: onAction,
        );
      case LocationFailure.noFix:
        return LocationDialog(
          title: SkyStrings.locationNoFixTitle,
          message: SkyStrings.locationNoFixBody,
          actionLabel: SkyStrings.tryAgain,
          onAction: onAction,
        );
      case LocationFailure.unsupported:
        return const LocationDialog(
          title: SkyStrings.locationUnsupportedTitle,
          message: SkyStrings.locationUnsupportedBody,
        );
    }
  }

  final String title;
  final String message;

  /// The primary action, when this failure has one.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
        decoration: BoxDecoration(
          color: sky.paper,
          borderRadius: BorderRadius.circular(SkyLayout.cardRadius),
          border: Border.all(color: sky.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: SkyTypography.hand(
                fontSize: 24,
                height: 1.15,
                color: sky.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: SkyTypography.sans(
                fontSize: 15,
                height: SkyTypography.bodyHeight,
                color: sky.mute,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                SkyChip(
                  label: actionLabel == null
                      ? SkyStrings.close
                      : SkyStrings.cancel,
                  onTap: () => Navigator.of(context).pop(false),
                ),
                if (actionLabel != null) ...<Widget>[
                  const SizedBox(width: 8),
                  SkyChip(
                    label: actionLabel!,
                    active: true,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
