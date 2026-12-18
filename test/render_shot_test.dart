@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/data/models/skykid_content.dart';
import 'package:skykid_app/data/repositories/skykid_repository.dart';

Future<void> _loadFonts() async {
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
}

// The bundled content is read once, outside the per-test fake clock: reading
// assets from disk needs real I/O, which a second test in the same file would
// otherwise wait on forever.
class _PreloadedRepository extends SkykidRepository {
  const _PreloadedRepository(this.content);

  final SkykidContent content;

  @override
  Future<SkykidContent> loadContent() async => content;
}

void main() {
  late SkykidContent content;

  setUpAll(() async {
    await _loadFonts();
    content = await const SkykidRepository().loadContent();
  });

  for (final String theme in <String>['dark', 'light', 'initial', 'saturngo']) {
    testWidgets('shot 360x800@1.6 $theme', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.6;
      tester.view.physicalSize = const Size(576, 1280);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        SkykidApp(
          showSplash: false,
          repository: _PreloadedRepository(content),
          clockStart: DateTime.utc(2026, 12, 18, 20),
          themeMode: theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
        ),
      );
      for (int i = 0; i < 60 && find.text('Connect').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.runAsync(() async {
        for (final Element element in find.byType(Image).evaluate()) {
          final Image image = element.widget as Image;
          await precacheImage(image.image, element);
        }
      });
      await tester.pump(const Duration(milliseconds: 50));

      if (theme == 'dark' || theme == 'light') {
        await tester.tap(find.text('Connect').first);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Vega').first);
        await tester.pump(const Duration(milliseconds: 50));
      }
      if (theme == 'saturngo') {
        await tester.tap(find.text('Connect').first);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Go').first);
        await tester.pump(const Duration(milliseconds: 50));
      }
      // Let the mount slew the 51 degrees to Vega at 8 deg/s.
      for (int i = 0; i < 720; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await expectLater(
        find.byType(SkykidApp),
        matchesGoldenFile('shots/app_360_$theme.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  }
}
