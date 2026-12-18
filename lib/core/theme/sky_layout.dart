/// Layout constants copied from the site stylesheet so spacing matches the
/// original page rather than being estimated.
abstract final class SkyLayout {
  /// `header, nav, main { max-width: 1100px; margin: 0 auto }`
  static const double pageMaxWidth = 1100;

  /// `padding: 28px 20px 8px`
  static const double headerPaddingTop = 28;
  static const double headerPaddingBottom = 8;

  /// Horizontal gutter used by `header`, `nav` and `main`.
  static const double pageGutter = 20;

  /// `nav { margin: 14px auto 0; gap: 6px; border-bottom: 1px }`
  static const double navMarginTop = 14;
  static const double navGap = 6;

  /// `nav button { padding: 10px 14px; border-bottom: 3px }`
  static const double navPaddingV = 10;
  static const double navPaddingH = 14;
  static const double navBorderWidth = 3;

  /// The UA `small { font-size: smaller }` factor Chrome applies to the
  /// altitude label inside a `.list button`.
  static const double smallFontScale = 5 / 6;

  /// `main { padding: 22px 20px 60px }`
  static const double mainPaddingTop = 22;
  static const double mainPaddingBottom = 60;

  /// `header p { max-width: 62ch }`
  static const double descriptionMaxWidth = 620;

  /// `.hint`, `.note` and `.status` measurements.
  static const double hintFontSize = 13;
  static const double noteFontSize = 12;
  static const double statusFontSize = 14;
  static const double noteMaxWidth = 330;

  /// `.bar { max-width: 760px }`
  static const double controlBarMaxWidth = 760;

  /// `.sim { grid-template-columns: 1fr 330px; gap: 28px }`
  static const double simulatorSideColumn = 330;
  static const double simulatorGap = 28;

  /// `.stagebox { border-radius: 14px }`
  static const double stageRadius = 14;

  /// `.dgw`, `.det` and `.tm` radii.
  static const double cardRadius = 16;
  static const double smallRadius = 14;
  static const double chipRadius = 99;

  /// Responsive breakpoints used by the app shell.
  static const double compactWidth = 600;
  static const double mediumWidth = 900;
  static const double expandedWidth = 1000;

  /// `#dg { min-width: 760px }`
  static const double buildGraphMinWidth = 760;
  static const double buildGraphAspectRatio = 1100 / 485;

  /// The stage drawing is authored in a 1400x614 viewBox.
  static const double stageWidth = 1400;
  static const double stageHeight = 614;

  /// `.tg { grid-template-columns: repeat(auto-fill, minmax(210px, 1fr)); gap: 14px }`
  static const double teamCardMinWidth = 210;
  static const double teamGridGap = 14;
}
