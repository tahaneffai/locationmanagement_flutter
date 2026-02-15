import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/app_shell.dart';
import '../../features/auth/ui/login_page.dart';
import '../../features/auth/ui/register_page.dart';
import '../../features/catalog/ui/car_details_page.dart';
import '../../features/catalog/ui/catalog_page.dart';
import '../../features/home/ui/home_page.dart';
import '../../features/rentals/ui/reservation_details_page.dart';
import '../../features/rentals/ui/rentals_page.dart';
import '../../features/payments/ui/payment_details_page.dart';
import '../../features/profile/ui/profile_page.dart';
import '../../features/settings/ui/settings_page.dart';
import '../storage/token_storage.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> _buildShellPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.02, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        ),
      );
    },
  );
}

/// Creates the app router. [refreshListenable] is notified after login/logout
/// so redirect is re-evaluated.
GoRouter createAppRouter(
  TokenStorage tokenStorage,
  Listenable refreshListenable,
) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final hasToken = tokenStorage.getAccessToken() != null &&
          tokenStorage.getAccessToken()!.isNotEmpty;
      final isPublic =
          state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isPublic && !hasToken) {
        return '/login';
      }
      if (isPublic && hasToken && state.matchedLocation == '/login') {
        return '/cars';
      }
      if (state.matchedLocation == '/dashboard') return '/home';
      if (state.matchedLocation == '/payments') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginPage(
          tokenStorage: tokenStorage,
          refreshListenable: refreshListenable,
          showLoggedOutSnackBar:
              state.uri.queryParameters['from'] == 'logout',
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterPage(
          tokenStorage: tokenStorage,
          refreshListenable: refreshListenable,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          tokenStorage: tokenStorage,
          refreshListenable: refreshListenable,
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => _buildShellPage(
              state,
              HomePage(
                tokenStorage: tokenStorage,
                refreshListenable: refreshListenable,
              ),
            ),
          ),
          GoRoute(
            path: '/cars',
            redirect: (context, state) => '/catalog',
          ),
          GoRoute(
            path: '/catalog',
            pageBuilder: (context, state) =>
                _buildShellPage(state, const CatalogPage()),
          ),
          GoRoute(
            path: '/catalog/:id',
            pageBuilder: (context, state) => _buildShellPage(
              state,
              CarDetailsPage(id: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/rentals',
            pageBuilder: (context, state) =>
                _buildShellPage(state, const RentalsPage()),
          ),
          GoRoute(
            path: '/rentals/:id',
            pageBuilder: (context, state) => _buildShellPage(
              state,
              ReservationDetailsPage(
                id: state.pathParameters['id']!,
                autopay: state.uri.queryParameters['autopay'] == '1',
              ),
            ),
          ),
          GoRoute(
            path: '/payments',
            redirect: (context, state) => '/home',
          ),
          GoRoute(
            path: '/payments/:id',
            pageBuilder: (context, state) => _buildShellPage(
              state,
              PaymentDetailsPage(id: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                _buildShellPage(state, const ProfilePage()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _buildShellPage(state, const SettingsPage()),
          ),
        ],
      ),
    ],
  );
}
