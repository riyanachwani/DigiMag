import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light or dark mode, remembered across launches. Until the reader picks
/// one, the app follows the phone's setting.
class ThemeModel extends ChangeNotifier {
  ThemeModel({bool autoLoad = true}) {
    if (autoLoad) _loadTheme();
  }

  static const _key = 'isDarkMode';

  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// Whether the app is showing dark colours right now, taking the
  /// system setting into account.
  bool isDark(BuildContext context) => _mode == ThemeMode.system
      ? MediaQuery.platformBrightnessOf(context) == Brightness.dark
      : _mode == ThemeMode.dark;

  Future<void> toggleTheme([BuildContext? context]) async {
    final currentlyDark =
        context != null ? isDark(context) : _mode == ThemeMode.dark;
    _mode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _mode == ThemeMode.dark);
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_key);
    if (saved == null) return;
    _mode = saved ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
