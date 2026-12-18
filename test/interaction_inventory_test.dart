import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skykid_app/app.dart';
import 'package:skykid_app/core/sky_strings.dart';
import 'package:skykid_app/data/models/build_role.dart';
import 'package:skykid_app/data/models/skykid_content.dart';
import 'package:skykid_app/data/repositories/skykid_repository.dart';
import 'package:skykid_app/features/build_guide/viewmodel/build_guide_viewmodel.dart';
import 'package:skykid_app/features/shell/view/home_shell.dart';
import 'package:skykid_app/features/shell/view/widgets/sky_tab_bar.dart';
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

    // Simulator: the two sketch hit targets carry the site's aria-labels.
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

    // Build guide: one target per node, labelled like the site's aria-labels.
    await tester.tap(find.widgetWithText(SkyTab, 'Build guide'));
    await tester.pump(const Duration(milliseconds: 300));
    final List<BuildRole> roles = content.roles;
    expect(roles.length, 16);
    for (final BuildRole role in roles) {
      expect(
        find.bySemanticsLabel(
          RegExp(
            RegExp.escape(
              role.isRoot ? SkyStrings.projectPlanLabel : role.shortLabel,
            ),
          ),
        ),
        findsOneWidget,
        reason: 'node ${role.id} ${role.shortLabel}',
      );
    }

    // Opening a node swaps the panel, like the site's show(n).
    final BuildGuideViewModel vm = Provider.of<BuildGuideViewModel>(
      tester.element(find.byType(HomeShell)),
      listen: false,
    );
    // A node in the first column: the graph scrolls horizontally, so a node
    // further right would be off screen at this width.
    final BuildRole first = roles.firstWhere(
      (BuildRole r) => !r.isRoot && r.groupIndex == 0,
    );
    await tester.tap(
      find.bySemanticsLabel(RegExp(RegExp.escape(first.shortLabel))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(vm.selectedRoleId, first.id);

    handle.dispose();
  });

  testWidgets('Firmware and Team add no controls the site does not have', (
    WidgetTester tester,
  ) async {
    await boot(tester);
    for (final String tab in <String>['Firmware', 'Team']) {
      await tester.tap(find.widgetWithText(SkyTab, tab));
      await tester.pump(const Duration(milliseconds: 300));
      final int extra = find
          .byWidgetPredicate(
            (Widget w) =>
                w is GestureDetector && w.onTap != null && w is! ObjectChip,
          )
          .evaluate()
          .where(
            (Element e) => e.findAncestorWidgetOfExactType<SkyTab>() == null,
          )
          .length;
      // Firmware has the copy button the app adds; Team has none.
      expect(extra, tab == 'Firmware' ? 1 : 0, reason: tab);
    }
  });
}
