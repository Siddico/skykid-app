import 'package:material_ui/material_ui.dart';

import '../core/theme/sky_layout.dart';

/// The scrolling body of a tab: `main { max-width:1100px; margin:0 auto;
/// padding:22px 20px 60px }`.
class PageScrollView extends StatelessWidget {
  const PageScrollView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SkyLayout.pageMaxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SkyLayout.pageGutter,
              SkyLayout.mainPaddingTop,
              SkyLayout.pageGutter,
              SkyLayout.mainPaddingBottom,
            ),
            // Fill the column: a loose ConstrainedBox would otherwise shrink
            // the page to its widest child and centre it.
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}
