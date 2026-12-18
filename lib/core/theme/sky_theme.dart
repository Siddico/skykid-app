import 'package:material_ui/material_ui.dart';

import 'sky_colors.dart';
import 'sky_typography.dart';

/// Builds the two [ThemeData] variants from the site palette.
abstract final class SkyTheme {
  static ThemeData light() => _build(Brightness.light, SkyColors.light);

  static ThemeData dark() => _build(Brightness.dark, SkyColors.dark);

  static ThemeData _build(Brightness brightness, SkyColors colors) {
    final ThemeData base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: colors.bg,
      canvasColor: colors.bg,
      colorScheme: base.colorScheme.copyWith(
        primary: colors.ind,
        onPrimary: Colors.white,
        surface: colors.paper,
        onSurface: colors.ink,
        outline: colors.line,
      ),
      dividerColor: colors.line,
      extensions: <ThemeExtension<dynamic>>[colors],
      textTheme: base.textTheme.apply(
        bodyColor: colors.ink,
        displayColor: colors.ink,
        fontFamily: SkyTypography.sans().fontFamily,
      ),
      // The original page has no ripple or highlight feedback.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.ind,
        selectionColor: colors.ind.withValues(alpha: 0.25),
        selectionHandleColor: colors.ind,
      ),
    );
  }
}
