import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_layout.dart';
import '../core/theme/sky_typography.dart';

/// `.list button` from the simulator: name plus altitude, greyed out when the
/// object is under the horizon.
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
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
                    height: 1.35,
                    color: textColor,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  altitudeLabel,
                  style: SkyTypography.sans(
                    fontSize: 13,
                    height: 1.35,
                    color: sky.mute,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
