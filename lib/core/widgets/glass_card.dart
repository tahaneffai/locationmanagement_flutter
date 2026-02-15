import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Glassmorphism card with blur and optional neon border glow.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius,
    this.glow = false,
    this.blur = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final bool glow;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(20);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: blur && isDark
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: appDarkSurface.withValues(alpha: 0.8),
                  border: Border.all(
                    color: glow ? appPrimaryStart.withValues(alpha: 0.3) : appDarkSurface,
                    width: 1,
                  ),
                  boxShadow: glow
                      ? [
                          BoxShadow(
                            color: appPrimaryStart.withValues(alpha: 0.2),
                            blurRadius: 12,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: child,
              ),
            )
          : Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: isDark ? appDarkSurface : Theme.of(context).colorScheme.surfaceContainerLow,
                border: Border.all(
                  color: glow ? appPrimaryStart.withValues(alpha: 0.3) : appDarkSurface,
                  width: 1,
                ),
                boxShadow: glow
                    ? [
                        BoxShadow(
                          color: appPrimaryStart.withValues(alpha: 0.2),
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: child,
            ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: content,
        ),
      );
    }
    return content;
  }
}
