import 'package:flutter/foundation.dart';

import 'build_role.dart';
import 'firmware_doc.dart';
import 'sky_object.dart';
import 'team_member.dart';

/// Immutable snapshot of every content asset, loaded once at start-up.
@immutable
class SkykidContent {
  const SkykidContent({
    required this.roleGroups,
    required this.roles,
    required this.teamHeading,
    required this.teamSubtitle,
    required this.teamMembers,
    required this.firmware,
    required this.skyObjects,
  });

  final List<RoleGroup> roleGroups;
  final List<BuildRole> roles;
  final String teamHeading;
  final String teamSubtitle;
  final List<TeamMember> teamMembers;
  final FirmwareDoc firmware;
  final List<SkyObject> skyObjects;

  BuildRole roleById(int id) => roles.firstWhere((BuildRole r) => r.id == id);

  List<BuildRole> rolesOfGroup(int groupIndex) {
    final List<BuildRole> inGroup =
        roles.where((BuildRole r) => r.groupIndex == groupIndex).toList();
    inGroup.sort(
      (BuildRole a, BuildRole b) => a.positionInGroup.compareTo(b.positionInGroup),
    );
    return inGroup;
  }
}
