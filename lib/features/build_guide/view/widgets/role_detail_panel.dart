import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../../../data/models/build_role.dart';

/// `.det`: the open plan for the selected part.
class RoleDetailPanel extends StatelessWidget {
  const RoleDetailPanel({super.key, required this.role});

  final BuildRole role;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final TextStyle body = SkyTypography.sans(
      fontSize: SkyTypography.bodySize,
      height: SkyTypography.bodyHeight,
      color: sky.ink,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: sky.paper,
        border: Border.all(color: sky.line),
        borderRadius: BorderRadius.circular(SkyLayout.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            role.title,
            style: SkyTypography.hand(
              fontSize: SkyTypography.h2Size,
              color: sky.ind,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            role.goal,
            style: SkyTypography.hand(
              fontSize: 20,
              height: 1.3,
              color: sky.ind,
            ),
          ),
          _heading(context, SkyStrings.whatToBuild),
          for (final String item in role.whatToBuild)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 20,
                    child: Text('•', style: body),
                  ),
                  Expanded(child: Text(item, style: body)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          _heading(context, SkyStrings.doneWhen),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(role.doneWhen, style: body),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String text) {
    final SkyColors sky = context.sky;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 0),
      child: Text(
        text,
        style: SkyTypography.sans(
          fontSize: SkyTypography.h3Size,
          height: SkyTypography.bodyHeight,
          color: sky.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
