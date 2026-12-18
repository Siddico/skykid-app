import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skykid_app/core/brand/thuraya_mark.dart';
import 'package:skykid_app/core/sky_strings.dart';

/// The identity: the name, the mark, and the artwork the app ships.
void main() {
  test('the app is called Thuraya, in both scripts', () {
    expect(SkyStrings.brandName, 'Thuraya');
    expect(SkyStrings.brandNameArabic, 'ثريا');
    expect(SkyStrings.appTitle, startsWith('Thuraya'));
  });

  test('the mark carries the seven stars of the Pleiades', () {
    expect(ThurayaMark.stars.length, 7);
    // Every star sits inside the drawing grid.
    for (final (double x, double y, double r) in ThurayaMark.stars) {
      expect(x - r, greaterThanOrEqualTo(0));
      expect(y - r, greaterThanOrEqualTo(0));
      expect(x + r, lessThanOrEqualTo(ThurayaMark.grid));
      expect(y + r, lessThanOrEqualTo(ThurayaMark.grid));
    }
  });

  test('the mark draws at every launcher size', () {
    for (final double size in <double>[24, 48, 96, 192, 512]) {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      canvas.scale(size / ThurayaMark.grid);
      ThurayaMark.paintMount(canvas, const Color(0xFF4535F0));
      ThurayaMark.paintTubeGap(canvas, const Color(0xFFF4F4F6));
      ThurayaMark.paintTube(canvas, const Color(0xFF4535F0));
      for (int i = 0; i < ThurayaMark.stars.length; i++) {
        ThurayaMark.paintStar(canvas, i, const Color(0xFF4535F0));
      }
      expect(recorder.endRecording(), isNotNull);
    }
  });

  testWidgets('the exported mark and lockup are bundled and parse', (
    WidgetTester tester,
  ) async {
    for (final String asset in <String>[
      'assets/brand/thuraya_mark.svg',
      'assets/brand/thuraya_mark_dark.svg',
      'assets/brand/thuraya_logo.svg',
      'assets/brand/thuraya_logo_dark.svg',
    ]) {
      await tester.pumpWidget(
        MaterialApp(home: Center(child: SvgPicture.asset(asset, width: 96))),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: asset);
      expect(find.byType(SvgPicture), findsOneWidget, reason: asset);
    }
  });
}
