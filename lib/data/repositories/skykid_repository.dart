import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/build_role.dart';
import '../models/firmware_doc.dart';
import '../models/sky_object.dart';
import '../models/skykid_content.dart';
import '../models/team_member.dart';

/// Reads the bundled content assets.
///
/// Swapping these JSON files for a remote API later only means replacing this
/// class; nothing above it knows where the data comes from.
class SkykidRepository {
  const SkykidRepository();

  static const String _buildGuideAsset = 'assets/data/build_guide.json';
  static const String _teamAsset = 'assets/data/team.json';
  static const String _firmwareAsset = 'assets/data/firmware.json';
  static const String _skyObjectsAsset = 'assets/data/sky_objects.json';

  Future<SkykidContent> loadContent() async {
    final List<String> raw = await Future.wait(<Future<String>>[
      rootBundle.loadString(_buildGuideAsset),
      rootBundle.loadString(_teamAsset),
      rootBundle.loadString(_firmwareAsset),
      rootBundle.loadString(_skyObjectsAsset),
    ]);

    final Map<String, dynamic> buildGuide =
        jsonDecode(raw[0]) as Map<String, dynamic>;
    final Map<String, dynamic> team = jsonDecode(raw[1]) as Map<String, dynamic>;
    final Map<String, dynamic> firmware =
        jsonDecode(raw[2]) as Map<String, dynamic>;
    final Map<String, dynamic> objects =
        jsonDecode(raw[3]) as Map<String, dynamic>;

    return SkykidContent(
      roleGroups: (buildGuide['groups'] as List<dynamic>)
          .map((dynamic e) => RoleGroup.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      roles: (buildGuide['roles'] as List<dynamic>)
          .map((dynamic e) => BuildRole.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      teamHeading: team['heading'] as String,
      teamSubtitle: team['subtitle'] as String,
      teamMembers: (team['members'] as List<dynamic>)
          .map((dynamic e) => TeamMember.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      firmware: FirmwareDoc.fromJson(firmware),
      skyObjects: (objects['objects'] as List<dynamic>)
          .map((dynamic e) => SkyObject.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
