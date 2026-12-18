import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/sky_strings.dart';
import '../../../core/theme/sky_colors.dart';
import '../../../core/theme/sky_typography.dart';
import '../../build_guide/view/build_guide_view.dart';
import '../../firmware/view/firmware_view.dart';
import '../../simulator/view/simulator_view.dart';
import '../../team/view/team_view.dart';
import '../viewmodel/app_viewmodel.dart';
import 'widgets/page_header.dart';
import 'widgets/sky_tab_bar.dart';

/// Page frame: header, tab bar and the four tab bodies.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: SkyStrings.tabLabels.length,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppViewModel app = context.watch<AppViewModel>();
    final SkyColors sky = context.sky;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double titleSize =
        (MediaQuery.sizeOf(context).width * SkyTypography.h1ViewportFactor)
            .clamp(SkyTypography.h1Min, SkyTypography.h1Max);

    return PopScope(
      canPop: app.selectedTab == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          app.selectTab(0);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
        body: SafeArea(
          child: Column(
            children: <Widget>[
              PageHeader(
                titleSize: titleSize,
                isDark: isDark,
                onToggleAppearance: () =>
                    app.toggleAppearance(Theme.of(context).brightness),
              ),
              SkyTabBar(controller: _tabController, onTap: app.selectTab),
              Expanded(
                child: IndexedStack(
                  index: app.selectedTab,
                  children: <Widget>[
                    for (int i = 0; i < SkyStrings.tabLabels.length; i++)
                      TickerMode(
                        enabled: i == app.selectedTab,
                        child: _tabBody(i),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _tabBody(int index) {
    switch (index) {
      case 0:
        return const SimulatorView();
      case 1:
        return const BuildGuideView();
      case 2:
        return const FirmwareView();
      default:
        return const TeamView();
    }
  }
}
