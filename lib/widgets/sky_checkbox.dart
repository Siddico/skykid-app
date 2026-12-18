import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';

/// A 14px checkbox that matches the native `<input type="checkbox">` of the
/// site without Material's 48px tap padding.
class SkyCheckbox extends StatelessWidget {
  const SkyCheckbox({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: value ? sky.ind : sky.paper,
            border: Border.all(color: value ? sky.ind : sky.line, width: 1),
            borderRadius: BorderRadius.circular(2),
          ),
          child: value
              ? const Icon(Icons.check, size: 11, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
