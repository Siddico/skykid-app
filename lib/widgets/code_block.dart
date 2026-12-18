import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_typography.dart';

/// `pre`: a paper card with a horizontally scrollable monospace listing.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sky.paper,
        border: Border.all(color: sky.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          code,
          style: SkyTypography.mono(
            fontSize: 12.5,
            height: 1.5,
            color: sky.ink,
          ),
        ),
      ),
    );
  }
}
