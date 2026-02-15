import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Placeholder when car has no imageUrl. Subtle gradient + icon + optional label.
class CarImagePlaceholder extends StatelessWidget {
  const CarImagePlaceholder({
    super.key,
    this.height = 160,
    this.label,
    this.borderRadius,
  });

  final double height;
  final String? label;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(18);

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [
              appPrimaryStart.withValues(alpha: 0.35),
              appPrimaryEnd.withValues(alpha: 0.45),
            ]
          : [
              colorScheme.primaryContainer.withValues(alpha: 0.5),
              colorScheme.secondaryContainer.withValues(alpha: 0.4),
            ],
    );

    final iconColor = isDark
        ? appAccentDark.withValues(alpha: 0.9)
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.7);
    final textColor = isDark
        ? appDarkTextPrimary.withValues(alpha: 0.9)
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.9);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: gradient,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car_rounded, size: 48, color: iconColor),
            if (label != null && label!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  label!,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: textColor,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
