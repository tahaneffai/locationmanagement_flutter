import 'package:flutter/material.dart';

/// Drive brand: deep purple accent, premium dark default.
const Color appPrimaryDeepPurple = Color(0xFF6D28D9);
const Color appPrimaryVariant = Color(0xFF5B21B6);
const Color appAccentPurple = Color(0xFF8B5CF6);

// Aliases for existing widgets
const Color appPrimaryStart = appPrimaryDeepPurple;
const Color appPrimaryEnd = appPrimaryVariant;
const Color appAccentDark = appAccentPurple;

// Dark theme: near-black scaffold (not pure black)
const Color appDarkBackground = Color(0xFF0D0D12);
const Color appDarkSurface = Color(0xFF16161D);
const Color appDarkSurfaceVariant = Color(0xFF1E1E28);
const Color appDarkTextPrimary = Color(0xFFF3F4F6);
const Color appDarkTextSecondary = Color(0xFF9CA3AF);

// Light theme
const Color appLightBackground = Color(0xFFF8FAFC);
const Color appLightSurface = Color(0xFFFFFFFF);
const Color appLightTextPrimary = Color(0xFF111827);
const Color appLightTextSecondary = Color(0xFF6B7280);

LinearGradient get appPrimaryGradient => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [appPrimaryDeepPurple, appPrimaryVariant],
    );

ColorScheme get appLightColorScheme => ColorScheme.light(
      primary: appPrimaryDeepPurple,
      onPrimary: Colors.white,
      primaryContainer: appPrimaryDeepPurple.withValues(alpha: 0.15),
      onPrimaryContainer: appPrimaryVariant,
      secondary: appAccentPurple,
      onSecondary: Colors.white,
      secondaryContainer: appAccentPurple.withValues(alpha: 0.2),
      onSecondaryContainer: appPrimaryVariant,
      surface: appLightSurface,
      onSurface: appLightTextPrimary,
      surfaceContainerHighest: const Color(0xFFF1F5F9),
      onSurfaceVariant: appLightTextSecondary,
      outline: const Color(0xFFE5E7EB),
      error: const Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFF991B1B),
    );

ColorScheme get appDarkColorScheme => ColorScheme.dark(
      primary: appAccentPurple,
      onPrimary: appDarkBackground,
      primaryContainer: appPrimaryDeepPurple.withValues(alpha: 0.4),
      onPrimaryContainer: appAccentPurple,
      secondary: appAccentPurple,
      onSecondary: appDarkBackground,
      secondaryContainer: appPrimaryDeepPurple.withValues(alpha: 0.3),
      onSecondaryContainer: appDarkTextPrimary,
      surface: appDarkSurface,
      onSurface: appDarkTextPrimary,
      surfaceContainerHighest: appDarkSurfaceVariant,
      onSurfaceVariant: appDarkTextSecondary,
      outline: const Color(0xFF475569),
      error: const Color(0xFFF87171),
      onError: appDarkBackground,
      errorContainer: const Color(0x40F87171),
      onErrorContainer: const Color(0xFFFECACA),
    );
