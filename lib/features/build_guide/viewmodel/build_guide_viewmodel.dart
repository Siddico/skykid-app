import 'package:flutter/foundation.dart';

import '../../../data/models/build_role.dart';

/// Tracks which part of the build guide is open.
class BuildGuideViewModel extends ChangeNotifier {
  BuildGuideViewModel({required this.roles, int initialRoleId = 0})
      : _selectedRoleId = initialRoleId;

  final List<BuildRole> roles;
  int _selectedRoleId;

  int get selectedRoleId => _selectedRoleId;

  BuildRole get selectedRole =>
      roles.firstWhere((BuildRole role) => role.id == _selectedRoleId);

  void select(int roleId) {
    if (roleId == _selectedRoleId) {
      return;
    }
    _selectedRoleId = roleId;
    notifyListeners();
  }
}
