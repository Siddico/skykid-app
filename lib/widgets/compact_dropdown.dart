import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_typography.dart';

/// A `<select>` replacement sized like the one in the site's control row.
class CompactDropdown<T> extends StatelessWidget {
  const CompactDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return PopupMenuButton<T>(
      initialValue: value,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      color: sky.paper,
      padding: EdgeInsets.zero,
      splashRadius: 0,
      itemBuilder: (BuildContext context) => options
          .map(
            (T option) => PopupMenuItem<T>(
              value: option,
              height: 34,
              child: Text(
                labelOf(option),
                style: SkyTypography.sans(fontSize: 12, color: sky.ink),
              ),
            ),
          )
          .toList(growable: false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        decoration: BoxDecoration(
          color: sky.paper,
          border: Border.all(color: sky.line),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              labelOf(value),
              style: SkyTypography.sans(fontSize: 12, color: sky.ink),
            ),
            const SizedBox(width: 6),
            // A native `<select>` shows a thin chevron, not a filled caret.
            SizedBox(
              width: 10,
              height: 10,
              child: CustomPaint(painter: _ChevronPainter(sky.ink)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path path = Path()
      ..moveTo(1, 3)
      ..lineTo(size.width / 2, size.height - 3)
      ..lineTo(size.width - 1, 3);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => oldDelegate.color != color;
}
