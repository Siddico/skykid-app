@Tags(<String>['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skykid_app/features/splash/view/thuraya_splash.dart';

/// Renders the real splash to PNGs so the brand work can be reviewed as
/// pictures: six key frames for the write-up and a frame sequence for the
/// MP4. Run it with `flutter test test/splash_shots_test.dart`; it is tagged
/// `golden` so CI does not run it.
Future<void> _loadFonts() async {
  const Map<String, List<String>> families = <String, List<String>>{
    'PatrickHand': <String>['google_fonts/PatrickHand-Regular.ttf'],
    'IBMPlexSans': <String>[
      'google_fonts/IBMPlexSans-Regular.ttf',
      'google_fonts/IBMPlexSans-SemiBold.ttf',
    ],
    'IBMPlexMono': <String>['google_fonts/IBMPlexMono-Regular.ttf'],
    'IBMPlexSansArabic': <String>[
      'google_fonts/IBMPlexSansArabic-Regular.ttf',
      'google_fonts/IBMPlexSansArabic-SemiBold.ttf',
    ],
    'MaterialIcons': <String>['fonts/MaterialIcons-Regular.otf'],
  };
  for (final MapEntry<String, List<String>> entry in families.entries) {
    final FontLoader loader = FontLoader(entry.key);
    for (final String path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  const Size phone = Size(390, 844);

  Future<void> capture(
    WidgetTester tester,
    String path, {
    double pixelRatio = 2,
  }) async {
    final RenderRepaintBoundary boundary =
        tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData? bytes =
          await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('splash key frames', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = phone;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(size: phone),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(child: ThurayaSplash()),
        ),
      ),
    );

    const Map<String, Duration> frames = <String, Duration>{
      '01-stars': Duration(milliseconds: 260),
      '02-tripod': Duration(milliseconds: 700),
      '03-tube': Duration(milliseconds: 1100),
      '04-name': Duration(milliseconds: 1450),
      '05-arabic': Duration(milliseconds: 1800),
      '06-settled': Duration(milliseconds: 2200),
    };
    Duration elapsed = Duration.zero;
    for (final MapEntry<String, Duration> frame in frames.entries) {
      final Duration target = frame.value - elapsed;
      await tester.pump(target);
      elapsed = frame.value;
      await capture(tester, 'docs/brand/splash-${frame.key}.png');
    }
  });

  testWidgets('splash frame sequence for the video', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = phone;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(size: phone),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(child: ThurayaSplash()),
        ),
      ),
    );

    const int fps = 30;
    const int totalFrames = 84; // 2.8s: the splash plus its fade out
    const Duration step = Duration(microseconds: 1000000 ~/ fps);
    for (int i = 0; i < totalFrames; i++) {
      await tester.pump(step);
      await capture(
        tester,
        'docs/brand/frames/${i.toString().padLeft(3, '0')}.png',
        pixelRatio: 1,
      );
    }
  });
}
