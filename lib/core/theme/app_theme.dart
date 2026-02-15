import 'package:flutter/material.dart';

import 'app_colors.dart';

const double _cardRadius = 18;
const double _buttonRadius = 14;
const double _inputRadius = 14;

/// Consistent layout spacing.
const double spacingXs = 8;
const double spacingSm = 12;
const double spacingMd = 16;
const double spacingLg = 20;
const double spacingXl = 24;
const double spacingXxl = 32;

ThemeData appTheme(Brightness brightness) {
  final colorScheme =
      brightness == Brightness.dark ? appDarkColorScheme : appLightColorScheme;
  final isDark = brightness == Brightness.dark;
  final scaffoldBg = isDark ? appDarkBackground : appLightBackground;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBg,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: isDark ? 0 : 1,
      surfaceTintColor: Colors.transparent,
      backgroundColor: scaffoldBg,
      foregroundColor: colorScheme.onSurface,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: isDark ? 0 : 2,
      shadowColor: isDark ? null : Colors.black.withValues(alpha: 0.06),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      margin: EdgeInsets.zero,
      color: isDark ? appDarkSurface : appLightSurface,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputRadius),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: isDark ? appDarkSurface : appLightSurface,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: isDark ? appDarkSurface : appLightSurface,
      selectedItemColor: appAccentPurple,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}

/// Light theme variant for Settings toggle.
ThemeData get appThemeLight => appTheme(Brightness.light);

/// Dark theme variant (default premium look).
ThemeData get appThemeDark => appTheme(Brightness.dark);
