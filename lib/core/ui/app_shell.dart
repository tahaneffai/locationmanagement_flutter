import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../storage/token_storage.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/neon_bottom_nav.dart';

/// App name used in drawer and branding.
const String appName = 'Drive';

/// Route paths shown in the drawer. Payments are not in drawer (access via reservation).
const List<ShellNavItem> shellNavItems = [
  ShellNavItem(path: '/home', label: 'Home', icon: Icons.home_outlined),
  ShellNavItem(path: '/cars', label: 'Cars', icon: Icons.directions_car_outlined),
  ShellNavItem(path: '/rentals', label: 'My Trips', icon: Icons.route_outlined),
  ShellNavItem(path: '/profile', label: 'Profile', icon: Icons.person_outline),
  ShellNavItem(path: '/settings', label: 'Settings', icon: Icons.settings_outlined),
];

class ShellNavItem {
  const ShellNavItem({
    required this.path,
    required this.label,
    required this.icon,
  });

  final String path;
  final String label;
  final IconData icon;
}

String appBarTitleForLocation(String location) {
  if (location == '/home') return 'Home';
  if (location == '/cars' || location == '/catalog') return 'Cars';
  if (location.startsWith('/catalog/')) return 'Car Details';
  if (location.startsWith('/rentals/') && location != '/rentals') return 'Trip Details';
  if (location == '/rentals') return 'My Trips';
  if (location.startsWith('/payments/') && location != '/payments') return 'Payment';
  if (location == '/profile') return 'Profile';
  if (location == '/settings') return 'Settings';
  return appName;
}

bool isDetailRoute(String location) {
  if (location.startsWith('/catalog/') && location != '/catalog') return true;
  if (location.startsWith('/rentals/') && location != '/rentals') return true;
  if (location.startsWith('/payments/') && location != '/payments') return true;
  return false;
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.tokenStorage,
    required this.refreshListenable,
    required this.currentLocation,
    required this.child,
  });

  final TokenStorage tokenStorage;
  final Listenable refreshListenable;
  final String currentLocation;
  final Widget child;

  Future<void> _logout(BuildContext context) async {
    await tokenStorage.clear();
    if (context.mounted) {
      (refreshListenable as ValueNotifier<int>).value++;
      context.go('/login?from=logout');
    }
  }

  @override
  Widget build(BuildContext context) {
    final showBack = isDetailRoute(currentLocation);
    final title = appBarTitleForLocation(currentLocation);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? appAccentDark : appPrimaryStart;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else if (currentLocation.startsWith('/rentals/')) {
                    context.go('/rentals');
                  } else if (currentLocation.startsWith('/payments/')) {
                    context.go('/rentals');
                  } else if (currentLocation.startsWith('/catalog/')) {
                    context.go('/cars');
                  } else {
                    context.go('/cars');
                  }
                },
                tooltip: 'Back',
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: isDark ? appDarkBackground : null,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: isDark ? appPrimaryGradient : null,
                  color: isDark ? null : theme.colorScheme.primaryContainer,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      size: 40,
                      color: isDark ? Colors.white : theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      appName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: isDark ? appDarkTextPrimary : theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rent cars in minutes',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? appDarkTextPrimary.withValues(alpha: 0.8)
                            : theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              for (final item in shellNavItems)
                ListTile(
                  leading: Icon(
                    item.icon,
                    color: _isSelected(currentLocation, item.path)
                        ? primaryColor
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(item.label),
                  selected: _isSelected(currentLocation, item.path),
                  selectedTileColor: primaryColor.withValues(alpha: 0.12),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(item.path);
                  },
                ),
            ],
          ),
        ),
      ),
      body: GradientScaffold(child: child),
      bottomNavigationBar: isDetailRoute(currentLocation) ? null : NeonBottomNav(currentLocation: currentLocation),
    );
  }

  bool _isSelected(String location, String itemPath) {
    if (itemPath == '/home') return location == '/home';
    if (itemPath == '/cars') {
      return location == '/catalog' || location.startsWith('/catalog/');
    }
    if (itemPath == '/rentals') {
      return location == '/rentals' || location.startsWith('/rentals/');
    }
    return location == itemPath;
  }
}
