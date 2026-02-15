import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/app_providers.dart';
import 'core/providers/theme_mode_provider.dart';
import 'core/routing/app_router.dart';
import 'core/storage/token_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final tokenStorage = TokenStorage(prefs);
  final refreshNotifier = ValueNotifier<int>(0);
  final goRouter = createAppRouter(tokenStorage, refreshNotifier);

  runApp(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        refreshNotifierProvider.overrideWithValue(refreshNotifier),
        themeModeProvider.overrideWith(() => ThemeModeNotifier(prefs)),
      ],
      child: App(router: goRouter),
    ),
  );
}
