import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/sky_strings.dart';
import 'core/theme/sky_colors.dart';
import 'core/theme/sky_theme.dart';
import 'data/models/skykid_content.dart';
import 'data/repositories/skykid_repository.dart';
import 'features/build_guide/viewmodel/build_guide_viewmodel.dart';
import 'features/firmware/viewmodel/firmware_viewmodel.dart';
import 'features/shell/view/home_shell.dart';
import 'features/splash/view/splash_gate.dart';
import 'features/shell/viewmodel/app_viewmodel.dart';
import 'features/simulator/model/device_location.dart';
import 'features/simulator/viewmodel/simulator_viewmodel.dart';
import 'features/team/viewmodel/team_viewmodel.dart';

/// Root widget. Owns the repository and the appearance state.
class SkykidApp extends StatelessWidget {
  const SkykidApp({
    super.key,
    this.repository = const SkykidRepository(),
    this.clockStart,
    this.frozenClock = false,
    this.themeMode = ThemeMode.light,
    this.showSplash = true,
  });

  final SkykidRepository repository;

  /// Fixes the simulator clock; used by tests so goldens are deterministic.
  final DateTime? clockStart;

  /// Holds the simulated sky at [clockStart] while the mount still slews.
  /// Golden tests use it to compare a settled pointing state with the site
  /// captured at the same instant.
  final bool frozenClock;

  /// The appearance the app opens in. The site has no appearance toggle, so
  /// the app opens light; tests pass [ThemeMode.dark] to cover the dark theme.
  final ThemeMode themeMode;

  /// Plays the animated splash on top of the app before handing over. Widget
  /// and golden tests pass false so they start on the content.
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppViewModel>(
      create: (_) => AppViewModel(initialTheme: themeMode),
      child: Consumer<AppViewModel>(
        builder: (BuildContext context, AppViewModel app, Widget? child) {
          return MaterialApp(
            title: SkyStrings.appTitle,
            // The content is English only: keep the layout LTR even when the
            // phone is set to Arabic, and keep the system text scale.
            locale: const Locale('en'),
            debugShowCheckedModeBanner: false,
            theme: SkyTheme.light(),
            darkTheme: SkyTheme.dark(),
            themeMode: app.themeMode,
            home: SplashGate(
              enabled: showSplash,
              child: _ContentGate(
                repository: repository,
                clockStart: clockStart,
                frozenClock: frozenClock,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Loads the bundled content once, then provides every view model.
class _ContentGate extends StatefulWidget {
  const _ContentGate({
    required this.repository,
    this.clockStart,
    this.frozenClock = false,
  });

  final SkykidRepository repository;
  final DateTime? clockStart;
  final bool frozenClock;

  @override
  State<_ContentGate> createState() => _ContentGateState();
}

class _ContentGateState extends State<_ContentGate> {
  late final Future<SkykidContent> _content = widget.repository.loadContent();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SkykidContent>(
      future: _content,
      builder: (BuildContext context, AsyncSnapshot<SkykidContent> snapshot) {
        final SkykidContent? content = snapshot.data;
        if (content == null) {
          return ColoredBox(
            color: context.sky.bg,
            child: const SizedBox.expand(),
          );
        }
        return MultiProvider(
          providers: <SingleChildWidget>[
            Provider<SkykidContent>.value(value: content),
            ChangeNotifierProvider<SimulatorViewModel>(
              create: (_) => SimulatorViewModel(
                objects: content.skyObjects,
                locationResolver: DeviceLocation.resolve,
                clockStart: widget.clockStart,
                frozenClock: widget.frozenClock,
              ),
            ),
            ChangeNotifierProvider<BuildGuideViewModel>(
              create: (_) => BuildGuideViewModel(roles: content.roles),
            ),
            ChangeNotifierProvider<FirmwareViewModel>(
              create: (_) => FirmwareViewModel(code: content.firmware.code),
            ),
            ChangeNotifierProvider<TeamViewModel>(
              create: (_) => TeamViewModel(members: content.teamMembers),
            ),
          ],
          child: const HomeShell(),
        );
      },
    );
  }
}
