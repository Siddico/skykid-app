import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_layout.dart';
import '../core/theme/sky_typography.dart';

/// `.list button` from the simulator: name plus altitude, greyed out when the
/// object is under the horizon.
///
/// The altitude sits in a `<small>`, which Chrome renders at `smaller`
/// (13px × 5/6); it also inherits the semibold weight of a selected chip.
class ObjectChip extends StatelessWidget {
  const ObjectChip({
    super.key,
    required this.name,
    required this.altitudeLabel,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String name;
  final String altitudeLabel;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final Color textColor = enabled ? sky.ink : sky.mute;
    final FontWeight weight = selected ? FontWeight.w600 : FontWeight.w400;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      // `aria-pressed` and `disabled` on the site's list buttons.
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: Container(
            // `font:13px/1.55` is a 20.15 line box on the site and a rounded
            // 20 in Flutter; the trimmed padding keeps the 32.1px pill height.
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4.57),
            decoration: BoxDecoration(
              color: selected
                  ? sky.ind.withValues(alpha: 0.14)
                  : Colors.transparent,
              border: Border.all(
                color: selected ? sky.ind : sky.line,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(SkyLayout.chipRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  name,
                  style: SkyTypography.sans(
                    fontSize: 13,
                    height: SkyTypography.bodyHeight,
                    color: textColor,
                    fontWeight: weight,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  altitudeLabel,
                  style: SkyTypography.sans(
                    fontSize: 13 * SkyLayout.smallFontScale,
                    height: SkyTypography.bodyHeight,
                    color: sky.mute,
                    fontWeight: weight,
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
