import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/sky_strings.dart';
import '../../../data/models/build_role.dart';
import '../../../data/models/skykid_content.dart';
import '../../../widgets/page_scroll_view.dart';
import '../../../widgets/section_header.dart';
import '../viewmodel/build_guide_viewmodel.dart';
import 'widgets/build_graph.dart';
import 'widgets/role_detail_panel.dart';

class BuildGuideView extends StatelessWidget {
  const BuildGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    final BuildGuideViewModel viewModel = context.watch<BuildGuideViewModel>();
    final List<BuildRole> roles = context.read<SkykidContent>().roles;

    return PageScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: SkyStrings.buildGuideTitle,
            subtitle: SkyStrings.buildGuideSubtitle,
          ),
          const SizedBox(height: 18),
          BuildGraph(
            roles: roles,
            selectedRoleId: viewModel.selectedRoleId,
            onSelect: viewModel.select,
          ),
          const SizedBox(height: 14),
          RoleDetailPanel(role: viewModel.selectedRole),
        ],
      ),
    );
  }
}
