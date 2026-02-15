import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/theme_mode_storage.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier(this._prefs);

  final SharedPreferences _prefs;

  @override
  ThemeMode build() => loadThemeMode(_prefs);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await saveThemeMode(_prefs, mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  () => throw UnimplementedError('Override themeModeProvider with ThemeModeNotifier(prefs) in main'),
);
