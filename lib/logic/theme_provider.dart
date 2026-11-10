import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for managing dynamic visual theme mode (Dark Charcoal OLED vs Warm Sand Light).
class ThemeProvider extends ChangeNotifier {
  static const String _keyThemeMode = 'nusa_food_theme_mode';
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider({ThemeMode? initialMode}) {
    if (initialMode != null) {
      _themeMode = initialMode;
    } else {
      _loadThemeFromPrefs();
    }
  }

  Future<void> _loadThemeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_keyThemeMode);
      if (savedMode == 'light') {
        _themeMode = ThemeMode.light;
        notifyListeners();
      } else if (savedMode == 'dark') {
        _themeMode = ThemeMode.dark;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Toggles between Dark Charcoal OLED and Light Warm Sand themes.
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.dark) {
      await setThemeMode(ThemeMode.light);
    } else {
      await setThemeMode(ThemeMode.dark);
    }
  }

  /// Sets the explicit theme mode and persists it to local storage.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keyThemeMode,
        mode == ThemeMode.light ? 'light' : 'dark',
      );
    } catch (_) {}
  }
}
