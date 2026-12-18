import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_typography.dart';
import '../../simulator/view/simulator_view.dart';
import 'widgets/page_header.dart';

/// Page frame: the header and the simulator, in one scrolling document.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final SkyColors sky = context.sky;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double titleSize =
        (MediaQuery.sizeOf(context).width * SkyTypography.h1ViewportFactor)
            .clamp(SkyTypography.h1Min, SkyTypography.h1Max);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: sky.bg,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: sky.bg,
        // One document, like the site: the header scrolls away with the
        // simulator instead of staying pinned above it.
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                PageHeader(titleSize: titleSize),
                const SimulatorView(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
