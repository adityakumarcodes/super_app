import 'package:material_ui/material_ui.dart';
import 'package:milo/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _accentColor = 'theme.accentColor';
  static const _themeMode = 'theme.mode';
  static const _navigationView = 'navigation.view';
  static const _tabOrder = 'navigation.tabOrder';
  static const _hiddenTabs = 'navigation.hiddenTabs';

  static Future<PreferencesService> load() async =>
      PreferencesService(await SharedPreferences.getInstance());

  // Getters
  Color get accentColor => Color(
    _prefs.getInt(_accentColor) ?? AppTheme.defaultSeedColor.toARGB32(),
  );

  String? get themeMode => _prefs.getString(_themeMode);
  String? get navigationView => _prefs.getString(_navigationView);

  List<String> get navigationTabOrder => _prefs.getStringList(_tabOrder) ?? [];

  List<String> get hiddenNavigationTabs =>
      _prefs.getStringList(_hiddenTabs) ?? [];

  // Setters
  Future<bool> setAccentColor(Color color) =>
      _prefs.setInt(_accentColor, color.toARGB32());

  Future<bool> setThemeMode(String mode) => _prefs.setString(_themeMode, mode);

  Future<bool> setNavigationView(String view) =>
      _prefs.setString(_navigationView, view);

  Future<bool> setNavigationTabOrder(List<String> tabs) =>
      _prefs.setStringList(_tabOrder, tabs);

  Future<bool> setHiddenNavigationTabs(List<String> tabs) =>
      _prefs.setStringList(_hiddenTabs, tabs);
}
