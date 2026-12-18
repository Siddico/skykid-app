import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skykid_app/core/sky_strings.dart';

/// The identity: the name, and the artwork the app ships.
///
/// The artwork is the user's own drawing. It is bundled exactly as delivered
/// and every launcher icon is a LANCZOS downscale of it, so these tests hold
/// the file itself to its real size and let the icons follow.
void main() {
  test('the app is called Thuraya, in both scripts', () {
    expect(SkyStrings.brandName, 'Thuraya');
    expect(SkyStrings.brandNameArabic, 'ثريا');
    expect(SkyStrings.appTitle, startsWith('Thuraya'));
  });

  test('the delivered artwork is bundled untouched', () {
    final File file = File('assets/brand/thuraya_logo_06.png');
    expect(file.existsSync(), isTrue);
    final List<int> bytes = file.readAsBytesSync();
    expect(bytes.length, 105159);
    expect(bytes.sublist(1, 4), <int>[0x50, 0x4E, 0x47]);
  });
}
