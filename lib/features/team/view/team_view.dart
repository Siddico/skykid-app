import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/sky_layout.dart';
import '../../../data/models/skykid_content.dart';
import '../../../data/models/team_member.dart';
import '../../../widgets/page_scroll_view.dart';
import '../../../widgets/section_header.dart';
import '../viewmodel/team_viewmodel.dart';
import 'widgets/team_card.dart';

class TeamView extends StatelessWidget {
  const TeamView({super.key});

  @override
  Widget build(BuildContext context) {
    final TeamViewModel viewModel = context.watch<TeamViewModel>();
    final SkykidContent content = context.read<SkykidContent>();

    return PageScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: content.teamHeading,
            subtitle: content.teamSubtitle,
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double available = constraints.maxWidth;
              const double minWidth = SkyLayout.teamCardMinWidth;
              const double gap = SkyLayout.teamGridGap;
              final int columns =
                  math.max(1, ((available + gap) / (minWidth + gap)).floor());
              final double cardWidth =
                  (available - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (final TeamMember member in viewModel.members)
                    SizedBox(
                      width: cardWidth,
                      child: TeamCard(member: member),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
