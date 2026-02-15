import 'package:flutter/material.dart';

/// Gradient hero area for car cards and detail hero (icon or custom child).
class GradientHero extends StatelessWidget {
  const GradientHero({
    super.key,
    this.height = 140,
    this.child,
    this.icon,
    this.iconSize = 56,
  });

  final double height;
  final Widget? child;
  final IconData? icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withValues(alpha: 0.6),
            colorScheme.secondaryContainer.withValues(alpha: 0.4),
          ],
        ),
      ),
      child: child ??
          Center(
            child: Icon(
              icon ?? Icons.directions_car_rounded,
              size: iconSize,
              color: colorScheme.primary.withValues(alpha: 0.9),
            ),
          ),
    );
  }
}
