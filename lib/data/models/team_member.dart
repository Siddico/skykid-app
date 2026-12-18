import 'package:flutter/foundation.dart';

@immutable
class TeamMember {
  const TeamMember({required this.initials, required this.name});

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      initials: json['initials'] as String,
      name: json['name'] as String,
    );
  }

  final String initials;
  final String name;
}
