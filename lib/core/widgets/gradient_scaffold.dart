import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Wraps [child] in the correct background color for the current theme.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? appDarkBackground : appLightBackground,
      child: child,
    );
  }
}
