import 'package:material_ui/material_ui.dart';

import '../../../../core/sky_strings.dart';
import '../../../../core/theme/sky_colors.dart';
import '../../../../core/theme/sky_layout.dart';
import '../../../../core/theme/sky_typography.dart';

/// `nav`: four underlined tabs with the site's paddings and indicator.
class SkyTabBar extends StatelessWidget {
  const SkyTabBar({
    super.key,
    required this.controller,
    required this.onTap,
  });

  static const double _tabHeight = 44;

  final TabController controller;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SkyLayout.pageMaxWidth),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: sky.line)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: SkyLayout.pageGutter),
          child: TabBar(
            controller: controller,
            onTap: onTap,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(width: 3, color: sky.ind),
            ),
            indicatorPadding: EdgeInsets.zero,
            dividerColor: Colors.transparent,
            overlayColor: WidgetStateProperty.all<Color>(Colors.transparent),
            splashFactory: NoSplash.splashFactory,
            labelColor: sky.ink,
            unselectedLabelColor: sky.mute,
            labelStyle: SkyTypography.sans(
              fontSize: SkyTypography.bodySize,
              fontWeight: FontWeight.w600,
              color: sky.ink,
            ),
            unselectedLabelStyle: SkyTypography.sans(
              fontSize: SkyTypography.bodySize,
              color: sky.mute,
            ),
            labelPadding: const EdgeInsets.symmetric(horizontal: 14),
            tabs: <Widget>[
              for (final String label in SkyStrings.tabLabels)
                Tab(text: label, height: _tabHeight),
            ],
          ),
        ),
      ),
    );
  }
}
