import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/jwt_helper.dart';
import '../data/auth_api.dart';

final authApiProvider = Provider<AuthApi>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthApi(tokenStorage: tokenStorage);
});

/// Current user from GET /api/auth/me. Returns map with id, email, etc.
/// May fail with 403 or other errors; use [currentUserIdProvider] for a resilient user id.
final currentUserProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(authApiProvider).me();
});

/// User id for the current session. Uses /me when available, otherwise falls back to JWT [sub].
/// Use this when /api/auth/me may return 403 but the token is still valid for other APIs.
final currentUserIdProvider = Provider<String?>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final fromMe = userAsync.valueOrNull?['id'] as String?;
  if (fromMe != null && fromMe.isNotEmpty) return fromMe;
  final token = ref.watch(tokenStorageProvider).getAccessToken();
  return getSubjectFromAccessToken(token);
});
