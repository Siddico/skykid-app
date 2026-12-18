import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_typography.dart';

/// `h2` plus the optional `.tp` subtitle used by the Build guide and Team tabs.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: SkyTypography.hand(
            fontSize: SkyTypography.h2Size,
            color: sky.ind,
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: SkyTypography.sans(
              fontSize: SkyTypography.bodySize,
              height: SkyTypography.bodyHeight,
              color: sky.mute,
            ),
          ),
        ],
      ],
    );
  }
}
