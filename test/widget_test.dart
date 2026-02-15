import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:locationmanagement_flutter/core/routing/app_router.dart';
import 'package:locationmanagement_flutter/core/storage/token_storage.dart';

void main() {
  testWidgets('App shows login page when no token', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final tokenStorage = TokenStorage(prefs);
    final refreshNotifier = ValueNotifier<int>(0);
    final goRouter = createAppRouter(tokenStorage, refreshNotifier);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: goRouter,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create account → Register'), findsOneWidget);
  });
}
