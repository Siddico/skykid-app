import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/features/splash/view/splash_gate.dart';
import 'package:skykid_app/features/simulator/view/simulator_view.dart';
import 'package:skykid_app/features/splash/view/thuraya_splash.dart';

/// The splash is the brand film, played as delivered. These tests hold it to
/// the delivered file: its asset, its length, and the colour it is matted on.
void main() {
  test('the splash is the delivered film, played as delivered', () {
    expect(SplashTimeline.asset, 'assets/video/splash.mp4');
    expect(SplashTimeline.duration, const Duration(seconds: 3));
    // The film's own background, and the first app screen's, are this colour.
    expect(SplashTimeline.backdrop.toARGB32(), 0xFF17161B);
  });

  testWidgets('the app opens through the splash and reaches the app', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      SkykidApp(clockStart: DateTime.utc(2026, 12, 18, 20)),
    );
    expect(find.byType(ThurayaSplash), findsOneWidget);

    // The test platform has no video player, so the splash hands over rather
    // than holding the app on a black screen.
    await tester.pump(const Duration(milliseconds: 400));
    // The hand-off is a 300 ms cross-fade of the film's last frame.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byType(ThurayaSplash), findsNothing);
    expect(find.byType(SimulatorView), findsOneWidget);
  });

  testWidgets('the splash fits a phone, a tablet and a desktop window', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(320, 568),
      const Size(390, 844),
      const Size(834, 1112),
      const Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: ThurayaSplash(key: ValueKey<Size>(size))),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull, reason: 'at $size');
    }
  });

  testWidgets('with motion turned off the splash does not hold the app', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    await tester.pumpWidget(
      SkykidApp(clockStart: DateTime.utc(2026, 12, 18, 20)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byType(ThurayaSplash), findsNothing);
  });

  testWidgets('the splash can be skipped entirely', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SplashGate(enabled: false, child: Text('content')),
      ),
    );
    await tester.pump();
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(ThurayaSplash), findsNothing);
  });
}
