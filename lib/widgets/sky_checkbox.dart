import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';

/// A 14px checkbox that matches the native `<input type="checkbox">` of the
/// site without Material's 48px tap padding. Chrome paints a checked box in
/// the system accent blue, not in the page's indigo.
class SkyCheckbox extends StatelessWidget {
  const SkyCheckbox({super.key, required this.value, required this.onChanged});

  /// Chrome's default accent colour for `<input type="checkbox">`.
  static const Color accent = Color(0xFF0075FF);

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
            color: value ? accent : sky.paper,
            border: Border.all(color: value ? accent : sky.line, width: 1),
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
