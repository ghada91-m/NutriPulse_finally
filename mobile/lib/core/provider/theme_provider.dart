import 'package:flutter/material.dart';

import '../storage/app_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode;

  /// Reads the persisted preference synchronously on startup
  /// (AppPreferences.init() must have been called before runApp).
  ThemeProvider()
      : _themeMode =
            AppPreferences.getTheme() ? ThemeMode.dark : ThemeMode.light;

  // ── Public API ────────────────────────────────────────────────────────────

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  /// Switches to dark when [value] is true, light otherwise.
  /// Persists the choice and notifies listeners.
  Future<void> setDark(bool value) async {
    if (isDark == value) return; // no-op if already correct
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();                   // update UI immediately
    await AppPreferences.setTheme(value); // persist in background
  }
}
