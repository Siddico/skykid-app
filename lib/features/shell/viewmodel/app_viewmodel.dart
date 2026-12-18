import 'package:material_ui/material_ui.dart';

/// Shell state: which tab is open and which appearance the user picked.
///
/// The app starts on [ThemeMode.system] and switches to an explicit light or
/// dark choice the first time the toggle is used.
class AppViewModel extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedTab = 0;

  ThemeMode get themeMode => _themeMode;
  int get selectedTab => _selectedTab;
  bool get followsSystem => _themeMode == ThemeMode.system;

  void selectTab(int index) {
    if (index == _selectedTab) {
      return;
    }
    _selectedTab = index;
    notifyListeners();
  }

  void toggleAppearance(Brightness current) {
    _themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
