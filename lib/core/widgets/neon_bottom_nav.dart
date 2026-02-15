import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../ui/app_shell.dart';

const List<ShellNavItem> _bottomNavItems = [
  ShellNavItem(path: '/home', label: 'Home', icon: Icons.home_outlined),
  ShellNavItem(path: '/cars', label: 'Cars', icon: Icons.directions_car_outlined),
  ShellNavItem(path: '/rentals', label: 'Trips', icon: Icons.route_outlined),
  ShellNavItem(path: '/profile', label: 'Profile', icon: Icons.person_outline),
];

int _selectedIndexFor(String location) {
  if (location == '/home') return 0;
  if (location == '/catalog' || location.startsWith('/catalog/')) return 1;
  if (location == '/rentals' || location.startsWith('/rentals/')) return 2;
  if (location == '/profile') return 3;
  return 0;
}

/// Bottom nav with animated active indicator. Clean, no glow.
class NeonBottomNav extends StatelessWidget {
  const NeonBottomNav({
    super.key,
    required this.currentLocation,
  });

  final String currentLocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? appDarkSurface : appLightSurface,
        border: Border(
          top: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < _bottomNavItems.length; i++)
                _NavItem(
                  item: _bottomNavItems[i],
                  selected: _selectedIndexFor(currentLocation) == i,
                  onTap: () => context.go(_bottomNavItems[i].path),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ShellNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? appAccentDark : appPrimaryStart;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: selected
                ? primaryColor.withValues(alpha: 0.12)
                : Colors.transparent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: 24,
                color: selected
                    ? primaryColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected
                      ? primaryColor
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
