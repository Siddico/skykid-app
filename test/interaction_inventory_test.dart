import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/core/sky_strings.dart';
import 'package:skykid_app/data/models/skykid_content.dart';
import 'package:skykid_app/data/repositories/skykid_repository.dart';
import 'package:skykid_app/features/shell/view/home_shell.dart';
import 'package:skykid_app/widgets/object_chip.dart';
import 'package:skykid_app/widgets/sky_chip.dart';

class _PreloadedRepository extends SkykidRepository {
  const _PreloadedRepository(this.content);

  final SkykidContent content;

  @override
  Future<SkykidContent> loadContent() async => content;
}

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
  for (final MapEntry<String, List<String>> e in families.entries) {
    final FontLoader l = FontLoader(e.key);
    for (final String p in e.value) {
      l.addFont(rootBundle.load(p));
    }
    await l.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SkykidContent content;

  setUpAll(() async {
    await _loadFonts();
    content = await const SkykidRepository().loadContent();
  });

  Future<void> boot(WidgetTester tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SkykidApp(
        showSplash: false,
        repository: _PreloadedRepository(content),
        clockStart: DateTime.utc(2026, 12, 18, 20),
        frozenClock: true,
      ),
    );
    for (int i = 0; i < 40 && find.byType(HomeShell).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('every control the site exposes exists in the app', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await boot(tester);

    // The two sketch hit targets carry the site's aria-labels.
    expect(find.bySemanticsLabel(SkyStrings.bluetoothToggle), findsOneWidget);
    expect(find.bySemanticsLabel(SkyStrings.goToSelected), findsOneWidget);

    // The eleven objects, the two pills, the toggle and the location button.
    expect(find.byType(ObjectChip), findsNWidgets(11));
    expect(find.widgetWithText(SkyChip, SkyStrings.connect), findsOneWidget);
    expect(find.widgetWithText(SkyChip, SkyStrings.go), findsOneWidget);
    expect(
      find.widgetWithText(SkyChip, SkyStrings.useMyLocation),
      findsOneWidget,
    );
    expect(find.text(SkyStrings.keepTracking), findsOneWidget);

    // The sketch icon toggles the connection exactly like the Connect pill.
    await tester.tap(find.bySemanticsLabel(SkyStrings.bluetoothToggle));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(SkyStrings.connected), findsOneWidget);

    handle.dispose();
  });
}
