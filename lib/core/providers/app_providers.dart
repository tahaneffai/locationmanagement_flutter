import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';

/// Must be overridden in main with the app's [TokenStorage] instance.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  throw UnimplementedError('TokenStorage must be overridden in main');
});

/// Must be overridden in main with the same [ValueNotifier] passed to [createAppRouter].
/// Used by Profile (and others) to trigger router refresh after logout.
final refreshNotifierProvider = Provider<ValueNotifier<int>>((ref) {
  throw UnimplementedError('RefreshNotifier must be overridden in main');
});
