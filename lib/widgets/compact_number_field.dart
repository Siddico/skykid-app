import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_colors.dart';
import '../core/theme/sky_typography.dart';

/// The 62px wide latitude/longitude inputs of the simulator.
class CompactNumberField extends StatefulWidget {
  const CompactNumberField({
    super.key,
    required this.value,
    required this.onSubmitted,
  });

  final double value;
  final ValueChanged<double> onSubmitted;

  @override
  State<CompactNumberField> createState() => _CompactNumberFieldState();
}

class _CompactNumberFieldState extends State<CompactNumberField> {
  late final TextEditingController _controller = TextEditingController(
    text: _format(widget.value),
  );

  static String _format(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  @override
  void didUpdateWidget(CompactNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        double.tryParse(_controller.text) != widget.value) {
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _commit(String raw) {
    widget.onSubmitted(double.tryParse(raw.trim()) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return SizedBox(
      width: 62,
      child: TextField(
        controller: _controller,
        onSubmitted: _commit,
        onEditingComplete: () => _commit(_controller.text),
        keyboardType: const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        ),
        style: SkyTypography.sans(fontSize: 12, color: sky.ink),
        cursorColor: sky.ind,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: sky.paper,
          // `.ctl input` on the site is 26.6px tall: 12px text at 1.55 line
          // height plus the padding below. 4 keeps the same box.
          contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: sky.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: sky.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: sky.ind),
          ),
        ),
      ),
    );
  }
}
