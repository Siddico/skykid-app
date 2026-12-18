import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/sky_strings.dart';
import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_typography.dart';
import '../../../data/models/firmware_doc.dart';
import '../../../data/models/skykid_content.dart';
import '../../../widgets/code_block.dart';
import '../../../widgets/page_scroll_view.dart';
import '../../../widgets/sky_chip.dart';
import '../viewmodel/firmware_viewmodel.dart';

class FirmwareView extends StatelessWidget {
  const FirmwareView({super.key});

  static const double _textBlockMaxWidth = 530;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final FirmwareDoc doc = context.read<SkykidContent>().firmware;
    final FirmwareViewModel viewModel = context.watch<FirmwareViewModel>();

    final TextStyle body = SkyTypography.sans(
      fontSize: SkyTypography.bodySize,
      height: SkyTypography.bodyHeight,
      color: sky.mute,
    );

    return PageScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            doc.title,
            style: SkyTypography.hand(
              fontSize: SkyTypography.h2Size,
              color: sky.ind,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _textBlockMaxWidth),
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  for (final FirmwareSpan span in doc.intro)
                    TextSpan(
                      text: span.value,
                      style: span.isCode
                          ? SkyTypography.mono(fontSize: 12.5, color: sky.mute)
                          : null,
                    ),
                ],
              ),
              style: body,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: SkyChip(
              label: viewModel.copied ? SkyStrings.copied : SkyStrings.copy,
              active: viewModel.copied,
              onTap: viewModel.copyToClipboard,
            ),
          ),
          const SizedBox(height: 8),
          CodeBlock(code: doc.code),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _textBlockMaxWidth),
            child: Text(doc.nextSteps, style: body),
          ),
        ],
      ),
    );
  }
}
