/// Layout constants copied from the site stylesheet so spacing matches the
/// original page rather than being estimated.
abstract final class SkyLayout {
  /// `header, main { max-width: 1100px; margin: 0 auto }`
  static const double pageMaxWidth = 1100;

  /// `padding: 28px 20px 8px`
  static const double headerPaddingTop = 28;
  static const double headerPaddingBottom = 8;

  /// Horizontal gutter used by `header` and `main`.
  static const double pageGutter = 20;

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

  /// The corner the site's cards use, reused by the popup over the page.
  static const double cardRadius = 16;

  /// `.chip { border-radius: 99px }`
  static const double chipRadius = 99;

  /// The stage drawing is authored in a 1400x614 viewBox.
  static const double stageWidth = 1400;
  static const double stageHeight = 614;
}
