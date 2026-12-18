import 'package:flutter/foundation.dart';

import '../../../data/models/team_member.dart';

/// Exposes the team roster to the view.
class TeamViewModel extends ChangeNotifier {
  TeamViewModel({required this.members});

  final List<TeamMember> members;
}
