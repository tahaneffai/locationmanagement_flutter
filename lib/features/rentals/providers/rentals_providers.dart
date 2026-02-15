import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../data/reservation.dart';
import '../data/rentals_api.dart';
import '../data/rentals_page_result.dart';
import 'rentals_state.dart';

final rentalsApiProvider = Provider<RentalsApi>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return RentalsApi(tokenStorage: tokenStorage);
});

final rentalsPagedProvider = FutureProvider<RentalsPageResult>((ref) {
  final filter = ref.watch(rentalsFilterProvider);
  return ref.read(rentalsApiProvider).getRentalsPaged(
        page: filter.page,
        size: filter.size,
        sort: filter.sort?.trim().isEmpty == true ? null : filter.sort,
        userId: filter.userId?.trim().isEmpty == true ? null : filter.userId,
        status: filter.status?.trim().isEmpty == true ? null : filter.status,
      );
});

/// Rentals list scoped to the current user only (for client app).
/// Uses currentUserIdProvider so it works when /me returns 403.
final myRentalsPagedProvider = FutureProvider<RentalsPageResult>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final filter = ref.watch(rentalsFilterProvider);
  return ref.read(rentalsApiProvider).getRentalsPaged(
        page: filter.page,
        size: filter.size,
        sort: filter.sort?.trim().isEmpty == true ? null : filter.sort,
        userId: userId?.trim().isEmpty == true ? null : userId,
        status: filter.status?.trim().isEmpty == true ? null : filter.status,
      );
});

final rentalByIdProvider = FutureProvider.family<Reservation, String>((ref, id) {
  return ref.read(rentalsApiProvider).getById(id);
});

/// Latest PENDING or CONFIRMED trip for Home "Your next trip".
final nextTripProvider = FutureProvider<Reservation?>((ref) async {
  final result = await ref.read(rentalsApiProvider).getRentalsPaged(
        page: 0,
        size: 20,
        userId: ref.read(currentUserIdProvider),
      );
  for (final r in result.items) {
    final s = r.status?.toUpperCase();
    if (s == 'PENDING' || s == 'CONFIRMED') return r;
  }
  return null;
});
