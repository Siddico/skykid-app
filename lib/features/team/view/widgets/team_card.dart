import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';
import '../../../../data/models/team_member.dart';

/// `.tm` with the dashed-ring avatar of the site.
class TeamCard extends StatelessWidget {
  const TeamCard({super.key, required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sky.paper,
        border: Border.all(color: sky.line),
        borderRadius: BorderRadius.circular(SkyLayout.smallRadius),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DashedRingPainter(color: sky.line),
                  ),
                ),
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: sky.ind, width: 2),
                  ),
                  child: Text(
                    member.initials,
                    style: SkyTypography.hand(
                      fontSize: 22,
                      color: sky.ind,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              member.name,
              style: SkyTypography.hand(
                fontSize: 20,
                color: sky.ink,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    final double radius = size.width / 2 - 1;
    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );
    const int dashes = 20;
    final double step = 2 * math.pi / dashes;
    for (int i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * step, step * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter oldDelegate) =>
      oldDelegate.color != color;
}
