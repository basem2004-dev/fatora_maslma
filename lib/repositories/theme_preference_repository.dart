import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// حفظ مظهر التطبيق على الجهاز
class ThemePreferenceRepository {
  static const _themeModeKey = 'themeMode';

  Future<ThemeMode> load() async {
    final preferences = await SharedPreferences.getInstance();
    final name = preferences.getString(_themeModeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return ThemeMode.system;
  }

  Future<void> save(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, mode.name);
  }
}
