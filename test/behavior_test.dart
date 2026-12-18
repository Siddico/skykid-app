import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/features/shell/view/widgets/sky_tab_bar.dart';
import 'package:skykid_app/data/models/skykid_content.dart';
import 'package:skykid_app/data/repositories/skykid_repository.dart';
import 'package:skykid_app/features/shell/view/home_shell.dart';
import 'package:skykid_app/features/shell/viewmodel/app_viewmodel.dart';
import 'package:skykid_app/features/simulator/view/simulator_view.dart';
import 'package:skykid_app/features/simulator/viewmodel/simulator_viewmodel.dart';

/// Serves the content that `setUpAll` read once, so the tests do not depend on
/// asset-loading timing.
class _PreloadedRepository extends SkykidRepository {
  const _PreloadedRepository(this.content);

  final SkykidContent content;

  @override
  Future<SkykidContent> loadContent() async => content;
}

/// The simulator runs off a frame ticker, so `pumpAndSettle` never returns;
/// every helper below pumps a fixed number of frames instead.
Future<void> pumpApp(WidgetTester tester, SkykidContent content) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 932);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SkykidApp(
      showSplash: false,
      repository: _PreloadedRepository(content),
      clockStart: DateTime.utc(2026, 12, 18, 20),
    ),
  );
  addTearDown(() async {
    // Dispose the ticker with the tree so no transient callback outlives it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
  for (int i = 0; i < 10 && find.byType(HomeShell).evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(find.byType(HomeShell), findsOneWidget);
}

SimulatorViewModel simulator(WidgetTester tester) =>
    Provider.of<SimulatorViewModel>(
      tester.element(find.byType(SimulatorView)),
      listen: false,
    );

AppViewModel shell(WidgetTester tester) => Provider.of<AppViewModel>(
  tester.element(find.byType(HomeShell)),
  listen: false,
);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pump(const Duration(milliseconds: 20));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SkykidContent content;

  setUpAll(() async {
    // Without the bundled families the test falls back to Ahem, whose fixed
    // 1em advance wraps the chips into a different page height.
    const Map<String, List<String>> families = <String, List<String>>{
      'PatrickHand': <String>['google_fonts/PatrickHand-Regular.ttf'],
      'IBMPlexSans': <String>[
        'google_fonts/IBMPlexSans-Regular.ttf',
        'google_fonts/IBMPlexSans-SemiBold.ttf',
      ],
      'IBMPlexMono': <String>['google_fonts/IBMPlexMono-Regular.ttf'],
      'MaterialIcons': <String>['fonts/MaterialIcons-Regular.otf'],
    };
    for (final MapEntry<String, List<String>> entry in families.entries) {
      final FontLoader loader = FontLoader(entry.key);
      for (final String path in entry.value) {
        loader.addFont(rootBundle.load(path));
      }
      await loader.load();
    }
    content = await const SkykidRepository().loadContent();
  });

  testWidgets('Connect chip toggles the connection', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, content);
    final SimulatorViewModel vm = simulator(tester);

    expect(vm.connected, isFalse);
    expect(find.text('Connected'), findsNothing);

    await tapText(tester, 'Connect');

    expect(vm.connected, isTrue);
    expect(find.text('Connected'), findsOneWidget);

    await tapText(tester, 'Connected');

    expect(vm.connected, isFalse);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('Picking a target selects it and enables Go', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, content);
    final SimulatorViewModel vm = simulator(tester);

    await tapText(tester, 'Connect');
    expect(vm.canGo, isTrue, reason: 'the default target is above the horizon');

    await tapText(tester, 'Vega');
    expect(vm.selectedObject.name, 'Vega');
    expect(vm.canGo, isTrue);

    // An object under the horizon is greyed out and cannot be selected.
    await tapText(tester, 'Jupiter');
    expect(vm.selectedObject.name, 'Vega');
  });

  testWidgets('Go slews the mount and then tracks the target', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, content);
    final SimulatorViewModel vm = simulator(tester);

    await tapText(tester, 'Connect');
    await tapText(tester, 'Saturn');
    final double startAzimuth = vm.azimuth;
    final double startAltitude = vm.altitude;

    await tapText(tester, 'Go');

    expect(vm.slewing, isTrue);
    expect(vm.target?.name, 'Saturn');
    expect(vm.status, contains('Slewing to Saturn'));

    for (int i = 0; i < 600 && vm.slewing; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(vm.slewing, isFalse);
    expect(vm.status, 'Tracking Saturn');
    expect(vm.statusOk, isTrue);
    expect(vm.azimuth, isNot(closeTo(startAzimuth, 0.001)));
    expect(vm.altitude, isNot(closeTo(startAltitude, 0.001)));
  });

  testWidgets('Clock speed scales the simulated time', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, content);
    final SimulatorViewModel vm = simulator(tester);

    double sample() {
      final double start = vm.julianDay;
      return start;
    }

    Future<double> elapsed() async {
      final double start = sample();
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return vm.julianDay - start;
    }

    final double realTime = await elapsed();
    expect(realTime, greaterThan(0));

    await tester.tap(find.text('real time'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('×600').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(vm.clockSpeed, 600);
    final double fast = await elapsed();
    expect(fast / realTime, greaterThan(100));
  });

  testWidgets('Every tab opens its own screen', (WidgetTester tester) async {
    await pumpApp(tester, content);
    const List<String> labels = <String>[
      'Simulator',
      'Build guide',
      'Firmware',
      'Team',
    ];

    for (int index = 0; index < labels.length; index++) {
      await tester.tap(find.widgetWithText(SkyTab, labels[index]));
      await tester.pump(const Duration(milliseconds: 400));
      expect(shell(tester).selectedTab, index);
      // Only the selected section is built, the way the site hides the others.
      for (int other = 0; other < labels.length; other++) {
        final Finder tab = find.widgetWithText(SkyTab, labels[other]);
        expect(
          tester.widget<SkyTab>(tab).selected,
          other == index,
          reason: 'only ${labels[index]} is selected',
        );
      }
    }
  });

  testWidgets('The app opens light whatever the system appearance is', (
    WidgetTester tester,
  ) async {
    // The site has no appearance toggle and reads light on this phone, so the
    // app always opens light; it does not follow the system appearance.
    await pumpApp(tester, content);
    expect(find.byIcon(Icons.dark_mode_outlined), findsNothing);
    expect(
      Theme.of(tester.element(find.byType(HomeShell))).brightness,
      Brightness.light,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      Theme.of(tester.element(find.byType(HomeShell))).brightness,
      Brightness.light,
      reason:
          'a phone in dark mode still opens the app in the site light theme',
    );
  });

  testWidgets('Back returns to the first tab before leaving the app', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, content);

    await tester.tap(find.widgetWithText(SkyTab, 'Firmware'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(shell(tester).selectedTab, 2);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));

    expect(shell(tester).selectedTab, 0);
    final PopScope<dynamic> popScope = tester.widget<PopScope<dynamic>>(
      find.byWidgetPredicate((Widget widget) => widget is PopScope),
    );
    expect(popScope.canPop, isTrue, reason: 'at the root back may exit');
  });
}
