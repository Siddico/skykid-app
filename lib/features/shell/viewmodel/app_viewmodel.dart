import 'package:material_ui/material_ui.dart';

/// Shell state: which tab is open and which appearance the app uses.
///
/// The app always starts light, like the site does on the phone this was
/// matched against. It does not follow the system appearance: the site has no
/// appearance toggle, and a phone in dark mode would otherwise open the app in
/// a theme the site never shows. The dark palette stays available through
/// [toggleAppearance] for anyone who wants it later; there is no UI for it.
class AppViewModel extends ChangeNotifier {
  AppViewModel({ThemeMode initialTheme = ThemeMode.light})
      : _themeMode = initialTheme;

  ThemeMode _themeMode;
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
