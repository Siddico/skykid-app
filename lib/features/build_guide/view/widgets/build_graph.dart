import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../../../data/models/build_role.dart';

/// The hand-drawn project diagram.
///
/// The site builds this SVG with JavaScript; the asset shipped here is that
/// exact output, rendered with flutter_svg. Node rectangles below repeat the
/// generator's geometry so taps and the selection highlight land on the nodes.
class BuildGraph extends StatelessWidget {
  const BuildGraph({
    super.key,
    required this.roles,
    required this.selectedRoleId,
    required this.onSelect,
  });

  static const double _viewWidth = 1100;
  static const double _groupOriginY = 165;
  static const double _groupWidth = 250;
  static const double _nodeOffsetY = 72;
  static const double _nodeStep = 46;
  static const double _nodeHeight = 38;
  static const Rect _rootRect = Rect.fromLTWH(380, 10, 340, 54);

  final List<BuildRole> roles;
  final int selectedRoleId;
  final ValueChanged<int> onSelect;

  static Rect _scaled(Rect rect, double scale) => Rect.fromLTWH(
        rect.left * scale,
        rect.top * scale,
        rect.width * scale,
        rect.height * scale,
      );

  static Rect rectForRole(BuildRole role) {
    if (role.isRoot) {
      return _rootRect;
    }
    final double x = 20 + role.groupIndex * 270 + 12;
    final double y = _groupOriginY + _nodeOffsetY + role.positionInGroup * _nodeStep;
    return Rect.fromLTWH(x, y, _groupWidth - 24, _nodeHeight);
  }

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String asset = isDark
        ? 'assets/build/graph_dark.svg'
        : 'assets/build/graph_light.svg';

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: sky.paper,
        border: Border.all(color: sky.line),
        borderRadius: BorderRadius.circular(SkyLayout.cardRadius),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = math.max(
            constraints.maxWidth,
            SkyLayout.buildGraphMinWidth,
          );
          final double height = width / SkyLayout.buildGraphAspectRatio;
          final double scale = width / _viewWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: SvgPicture.asset(asset, fit: BoxFit.fill),
                  ),
                  for (final BuildRole role in roles)
                    Positioned.fromRect(
                      rect: _scaled(rectForRole(role), scale),
                      // `role="button"` with an aria-label on the site.
                      child: Semantics(
                        button: true,
                        selected: role.id == selectedRoleId,
                        label: role.isRoot
                            ? SkyStrings.projectPlanLabel
                            : role.shortLabel,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(role.id),
                          child: role.id == selectedRoleId
                              ? _SelectedNode(role: role, scale: scale)
                              : const SizedBox.expand(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SelectedNode extends StatelessWidget {
  const _SelectedNode({required this.role, required this.scale});

  final BuildRole role;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11 * scale),
      decoration: BoxDecoration(
        color: sky.ind,
        borderRadius: BorderRadius.circular(9 * scale),
      ),
      child: Row(
        children: <Widget>[
          Text(
            role.zeroPaddedNumber,
            style: SkyTypography.hand(
              fontSize: 20 * scale,
              height: 1,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 14 * scale),
          Expanded(
            child: Text(
              role.shortLabel,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: SkyTypography.hand(
                fontSize: 18 * scale,
                height: 1,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
