import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/sky_strings.dart';
import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_layout.dart';
import '../../../core/theme/sky_typography.dart';
import '../../../widgets/object_chip.dart';
import '../../../widgets/page_scroll_view.dart';
import '../model/device_location.dart';
import '../viewmodel/simulator_viewmodel.dart';
import 'widgets/sim_controls.dart';
import 'widgets/stage_view.dart';

/// Simulator tab. Reads [SimulatorViewModel] and forwards gestures; all
/// pointing logic lives in the view model.
class SimulatorView extends StatefulWidget {
  const SimulatorView({super.key});

  @override
  State<SimulatorView> createState() => _SimulatorViewState();
}

class _SimulatorViewState extends State<SimulatorView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _previous = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final double delta =
        (elapsed - _previous).inMicroseconds / Duration.microsecondsPerSecond;
    _previous = elapsed;
    if (delta <= 0) {
      return;
    }
    context.read<SimulatorViewModel>().advance(delta);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  /// Carries out the action the view model picked for a failed location
  /// attempt: the system settings screen, or another try.
  Future<void> _runLocationAction(SimulatorViewModel viewModel) async {
    switch (viewModel.locationAction) {
      case LocationAction.openAppSettings:
        await DeviceLocation.openAppSettings();
      case LocationAction.openLocationSettings:
        await DeviceLocation.openLocationSettings();
      case LocationAction.retry:
      case null:
        await viewModel.useMyLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SimulatorViewModel viewModel = context.watch<SimulatorViewModel>();
    final SkyColors sky = context.sky;

    return PageScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          StageView(
            azimuth: viewModel.azimuth,
            altitude: viewModel.altitude,
            targetShortName: viewModel.targetShortName,
            targetLabel: viewModel.target?.name.toUpperCase() ??
                SkyStrings.targetNone,
            connected: viewModel.connected,
            slewing: viewModel.slewing,
            onConnect: viewModel.toggleConnection,
            onGo: viewModel.go,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 14),
            child: Text(
              SkyStrings.simulatorHint,
              style: SkyTypography.sans(
                fontSize: SkyLayout.hintFontSize,
                height: SkyTypography.bodyHeight,
                color: sky.mute,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: SkyLayout.controlBarMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (int i = 0; i < viewModel.objects.length; i++)
                      ObjectChip(
                        name: viewModel.objects[i].name,
                        altitudeLabel: viewModel.objectAltitudes[i] > 0
                            ? '${viewModel.objectAltitudes[i].round()}°'
                            : SkyStrings.belowHorizonShort,
                        selected: i == viewModel.selectedIndex,
                        enabled: viewModel.objectAltitudes[i] > 0,
                        onTap: () => viewModel.selectObject(i),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SimControls(
                  connected: viewModel.connected,
                  canGo: viewModel.canGo,
                  keepTracking: viewModel.keepTracking,
                  clockSpeed: viewModel.clockSpeed,
                  latitude: viewModel.latitude,
                  longitude: viewModel.longitude,
                  onToggleConnection: viewModel.toggleConnection,
                  onGo: viewModel.go,
                  onKeepTrackingChanged: viewModel.setKeepTracking,
                  onClockSpeedChanged: viewModel.setClockSpeed,
                  onLatitudeChanged: viewModel.setLatitude,
                  onLongitudeChanged: viewModel.setLongitude,
                  onUseMyLocation: viewModel.useMyLocation,
                  locationAction: viewModel.locationAction,
                  onLocationAction: () => _runLocationAction(viewModel),
                ),
                const SizedBox(height: 8),
                // `.status` on the site: one line of plain text, left aligned,
                // 14px and mute, with a 20px floor so the page does not jump
                // when the message changes. No frame around it.
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 20),
                  child: Text(
                    viewModel.status,
                    style: SkyTypography.sans(
                      fontSize: SkyLayout.statusFontSize,
                      height: SkyTypography.bodyHeight,
                      color: viewModel.statusOk ? sky.ok : sky.mute,
                      fontWeight:
                          viewModel.statusOk ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: SkyLayout.noteMaxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      // `.note` on the site: a 330px block centred on the
                      // page, with the text itself reading from the left.
                      child: Text(
                        SkyStrings.simulatorNote,
                        style: SkyTypography.sans(
                          fontSize: SkyLayout.noteFontSize,
                          height: SkyTypography.bodyHeight,
                          color: sky.mute,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
