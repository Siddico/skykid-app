import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Font families and the text styles that mirror the site stylesheet.
///
/// Patrick Hand is used for headings and labels, IBM Plex Sans for running
/// text and IBM Plex Mono for the firmware listing. Every family is bundled in
/// `google_fonts/` so nothing is fetched at runtime.
abstract final class SkyTypography {
  static TextStyle hand({
    double? fontSize,
    Color? color,
    double? height,
    double? letterSpacing,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.patrickHand(
      fontSize: fontSize,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: fontWeight,
    );
  }

  static TextStyle sans({
    double? fontSize,
    Color? color,
    double? height,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.ibmPlexSans(
      fontSize: fontSize,
      color: color,
      height: height,
      fontWeight: fontWeight,
    );
  }

  static TextStyle mono({
    double? fontSize,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize,
      color: color,
      height: height,
    );
  }

  /// `body{font:15px/1.55 "IBM Plex Sans"}`
  static const double bodySize = 15;
  static const double bodyHeight = 1.55;

  /// `h1{font:400 clamp(30px,5vw,46px)/1.1 ...;letter-spacing:.5px}`
  static const double h1Min = 30;
  static const double h1Max = 46;
  static const double h1ViewportFactor = 0.05;
  static const double h1Height = 1.1;
  static const double h1LetterSpacing = 0.5;

  /// `h2{font:400 26px ...}`
  static const double h2Size = 26;

  /// `h3{font-size:15px}`
  static const double h3Size = 15;
}
