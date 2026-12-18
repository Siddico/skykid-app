import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/core/sky_strings.dart';
import 'package:skykid_app/features/splash/view/splash_gate.dart';
import 'package:skykid_app/features/splash/view/thuraya_splash.dart';

/// The splash is the first thing anyone sees, so it gets its own behavioural
/// tests: it has to play, it has to end, and it has to hand over.
void main() {
  testWidgets('the splash plays, then hands over to the app', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      SkykidApp(clockStart: DateTime.utc(2026, 12, 18, 20)),
    );

    expect(find.byType(ThurayaSplash), findsOneWidget);
    expect(find.text(SkyStrings.brandName), findsOneWidget);

    // Halfway through it is still on screen.
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byType(ThurayaSplash), findsOneWidget);

    // The animation runs out, then the splash fades away.
    await tester.pump(SplashTimeline.duration);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byType(ThurayaSplash), findsNothing);
    expect(find.text('Simulator'), findsOneWidget);
  });

  testWidgets('the hand-off fades rather than cutting', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      SkykidApp(clockStart: DateTime.utc(2026, 12, 18, 20)),
    );
    await tester.pump(SplashTimeline.duration);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 150));

    final Finder fade = find.byType(FadeTransition);
    expect(fade, findsWidgets);
    final double opacity = tester
        .widgetList<FadeTransition>(fade)
        .map((FadeTransition t) => t.opacity.value)
        .reduce((double a, double b) => a < b ? a : b);
    expect(opacity, lessThan(1.0));
    expect(opacity, greaterThan(0.0));
  });

  test('the splash finishes inside the two to two and a half second brief', () {
    expect(SplashTimeline.duration.inMilliseconds, greaterThanOrEqualTo(2000));
    expect(SplashTimeline.duration.inMilliseconds, lessThanOrEqualTo(2500));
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
      await tester.pump(const Duration(milliseconds: 1200));
      expect(tester.takeException(), isNull, reason: 'at $size');
    }
  });

  testWidgets('with motion turned off the splash does not animate', (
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
    // One frame is enough: the splash opens on its last frame and asks to be
    // dismissed straight away.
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
