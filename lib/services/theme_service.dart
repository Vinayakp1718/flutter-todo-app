import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/hive_constants.dart';
import '../core/logging/app_logger.dart';

/// Persists and exposes theme mode (light / dark / system).
class ThemeService {
  ThemeService(this._prefs);

  final SharedPreferences _prefs;

  static Future<ThemeService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeService(prefs);
  }

  ThemeMode get themeMode {
    final value = _prefs.getString(HiveConstants.themeModeKey) ?? 'system';
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(HiveConstants.themeModeKey, value);
    AppLogger.info('Theme mode set to $value');
  }
}
