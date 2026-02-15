import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _keyThemeMode = 'theme_mode';
const String _valueSystem = 'system';
const String _valueLight = 'light';
const String _valueDark = 'dark';

ThemeMode loadThemeMode(SharedPreferences prefs) {
  final s = prefs.getString(_keyThemeMode);
  if (s == _valueLight) return ThemeMode.light;
  if (s == _valueDark) return ThemeMode.dark;
  if (s == _valueSystem) return ThemeMode.system;
  return ThemeMode.dark;
}

Future<void> saveThemeMode(SharedPreferences prefs, ThemeMode mode) async {
  final value = switch (mode) {
    ThemeMode.light => _valueLight,
    ThemeMode.dark => _valueDark,
    ThemeMode.system => _valueSystem,
  };
  await prefs.setString(_keyThemeMode, value);
}
