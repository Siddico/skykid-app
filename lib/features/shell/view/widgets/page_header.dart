import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';

/// `header` block: the site title, its description and the appearance toggle.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.titleSize,
    required this.isDark,
    required this.onToggleAppearance,
  });

  final double titleSize;
  final bool isDark;
  final VoidCallback onToggleAppearance;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SkyLayout.pageMaxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SkyLayout.pageGutter,
            SkyLayout.headerPaddingTop,
            SkyLayout.pageGutter,
            SkyLayout.headerPaddingBottom,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      SkyStrings.appTitle,
                      style: SkyTypography.hand(
                        fontSize: titleSize,
                        height: SkyTypography.h1Height,
                        letterSpacing: SkyTypography.h1LetterSpacing,
                        color: sky.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: SkyLayout.descriptionMaxWidth,
                      ),
                      child: Text(
                        SkyStrings.appDescription,
                        style: SkyTypography.sans(
                          fontSize: SkyTypography.bodySize,
                          height: SkyTypography.bodyHeight,
                          color: sky.mute,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onToggleAppearance,
                behavior: HitTestBehavior.opaque,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12, top: 2),
                    child: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                      color: sky.mute,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
