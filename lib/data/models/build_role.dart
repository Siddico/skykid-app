import 'package:flutter/foundation.dart';

/// One node of the build-guide diagram.
@immutable
class BuildRole {
  const BuildRole({
    required this.id,
    required this.number,
    required this.groupIndex,
    required this.positionInGroup,
    required this.shortLabel,
    required this.title,
    required this.goal,
    required this.whatToBuild,
    required this.doneWhen,
  });

  factory BuildRole.fromJson(Map<String, dynamic> json) {
    return BuildRole(
      id: json['id'] as int,
      number: json['number'] as int,
      groupIndex: json['groupIndex'] as int,
      positionInGroup: json['positionInGroup'] as int,
      shortLabel: json['shortLabel'] as String,
      title: json['title'] as String,
      goal: json['goal'] as String,
      whatToBuild: (json['whatToBuild'] as List<dynamic>).cast<String>(),
      doneWhen: json['doneWhen'] as String,
    );
  }

  final int id;
  final int number;
  final int groupIndex;
  final int positionInGroup;
  final String shortLabel;
  final String title;
  final String goal;
  final List<String> whatToBuild;
  final String doneWhen;

  /// The first role is the diagram root and sits above the four groups.
  bool get isRoot => groupIndex < 0;

  String get zeroPaddedNumber => number.toString().padLeft(2, '0');
}

/// A column of the build-guide diagram.
@immutable
class RoleGroup {
  const RoleGroup({
    required this.name,
    required this.subtitle,
    required this.roleIds,
  });

  factory RoleGroup.fromJson(Map<String, dynamic> json) {
    return RoleGroup(
      name: json['name'] as String,
      subtitle: json['subtitle'] as String,
      roleIds: (json['roleIds'] as List<dynamic>).cast<int>(),
    );
  }

  final String name;
  final String subtitle;
  final List<int> roleIds;
}
