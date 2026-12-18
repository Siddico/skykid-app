import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';

/// One `nav button`: 10px/14px padding, a 3px bottom rule and, when selected,
/// the indigo rule and semibold label of the site.
class SkyTab extends StatelessWidget {
  const SkyTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.width,
    this.height,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return SizedBox(
      width: width,
      height: height,
      // `role="tab"` plus `aria-selected` on the site.
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SkyLayout.navPaddingH,
              vertical: SkyLayout.navPaddingV,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? sky.ind : Colors.transparent,
                  width: SkyLayout.navBorderWidth,
                ),
              ),
            ),
            // A `<button>` centres its content both ways, and the site lets a
            // label overflow rather than clip it.
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                softWrap: true,
                overflow: TextOverflow.visible,
                style: SkyTypography.sans(
                  fontSize: SkyTypography.bodySize,
                  height: SkyTypography.bodyHeight,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? sky.ink : sky.mute,
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

/// `nav`: four underlined tabs with the site's paddings, 6px gap and CSS flex
/// shrinking (so "Build guide" wraps to two lines on a phone).
class SkyTabBar extends StatelessWidget {
  const SkyTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static double _labelWidth(String label, bool selected, TextScaler scaler) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: SkyTypography.sans(
          fontSize: SkyTypography.bodySize,
          height: SkyTypography.bodyHeight,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    return painter.width;
  }

  /// Width of the longest word: a flex item cannot shrink past its
  /// `min-width: auto` in the site's nav.
  static double _minWidth(String label, bool selected, TextScaler scaler) {
    double widest = 0;
    for (final String word in label.split(' ')) {
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: word,
          style: SkyTypography.sans(
            fontSize: SkyTypography.bodySize,
            height: SkyTypography.bodyHeight,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      if (painter.width > widest) {
        widest = painter.width;
      }
    }
    // A hair of slack: a box exactly as wide as its text still wraps when
    // the two measurements round differently.
    return widest + 2 * SkyLayout.navPaddingH + 0.5;
  }

  static int _lines(String label, double contentWidth, TextScaler scaler) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: SkyTypography.sans(
          fontSize: SkyTypography.bodySize,
          height: SkyTypography.bodyHeight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: contentWidth);
    return painter.computeLineMetrics().length;
  }

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    const List<String> labels = SkyStrings.tabLabels;

    return Container(
      margin: const EdgeInsets.only(top: SkyLayout.navMarginTop),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: sky.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SkyLayout.pageMaxWidth),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double available =
                  constraints.maxWidth - 2 * SkyLayout.pageGutter;
              final List<double> intrinsic = <double>[
                for (int i = 0; i < labels.length; i++)
                  _labelWidth(labels[i], i == selectedIndex, scaler) +
                      2 * SkyLayout.navPaddingH,
              ];
              final double gaps = SkyLayout.navGap * (labels.length - 1);
              final double total = intrinsic.fold<double>(0, (a, b) => a + b);
              final List<double> widths = List<double>.of(intrinsic);
              double deficit = total + gaps - available;
              if (deficit > 0) {
                // CSS flex shrinking: proportional to the base size, but no
                // item goes below its min-content width.
                final List<double> floors = <double>[
                  for (int i = 0; i < labels.length; i++)
                    _minWidth(labels[i], i == selectedIndex, scaler),
                ];
                List<int> open = <int>[
                  for (int i = 0; i < labels.length; i++)
                    if (intrinsic[i] - floors[i] > 0.01) i,
                ];
                while (deficit > 0.01 && open.isNotEmpty) {
                  final double basis = open.fold<double>(
                    0,
                    (a, i) => a + intrinsic[i],
                  );
                  if (basis <= 0) {
                    break;
                  }
                  final double factor = deficit / basis;
                  final List<int> clamped = <int>[];
                  for (final int i in open) {
                    final double room = widths[i] - floors[i];
                    if (intrinsic[i] * factor >= room) {
                      deficit -= room;
                      widths[i] = floors[i];
                      clamped.add(i);
                    }
                  }
                  if (clamped.isEmpty) {
                    for (final int i in open) {
                      widths[i] -= intrinsic[i] * factor;
                    }
                    deficit = 0;
                  } else {
                    open = open
                        .where((int i) => !clamped.contains(i))
                        .toList(growable: false);
                  }
                }
              }

              int maxLines = 1;
              for (int i = 0; i < labels.length; i++) {
                final int lines = _lines(
                  labels[i],
                  widths[i] - 2 * SkyLayout.navPaddingH,
                  scaler,
                );
                if (lines > maxLines) {
                  maxLines = lines;
                }
              }
              final double lineHeight =
                  scaler.scale(SkyTypography.bodySize) *
                  SkyTypography.bodyHeight;
              final double height =
                  maxLines * lineHeight +
                  2 * SkyLayout.navPaddingV +
                  SkyLayout.navBorderWidth;

              return SizedBox(
                height: height,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SkyLayout.pageGutter,
                  ),
                  // Below ~370px the four labels no longer fit at their
                  // min-content widths; the site lets the nav overflow, so
                  // the row stays its natural width and can be scrolled.
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (int i = 0; i < labels.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(width: SkyLayout.navGap),
                          SkyTab(
                            label: labels[i],
                            selected: i == selectedIndex,
                            width: widths[i],
                            onTap: () => onTap(i),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
