import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_layout.dart';
import '../core/theme/sky_typography.dart';

/// `.chip` from the site: a pill with a 1.5px ink border.
class SkyChip extends StatelessWidget {
  const SkyChip({
    super.key,
    required this.label,
    this.onTap,
    this.active = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool active;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final Color border = active ? sky.ind : sky.ink;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: active ? sky.ind : Colors.transparent,
              border: Border.all(color: border, width: 1.5),
              borderRadius: BorderRadius.circular(SkyLayout.chipRadius),
            ),
            child: Text(
              label,
              style: SkyTypography.sans(
                fontSize: 12,
                height: 1.35,
                color: active ? Colors.white : sky.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
