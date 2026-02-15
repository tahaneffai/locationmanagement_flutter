import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../data/payment.dart';
import '../data/payments_api.dart';
import '../data/payments_page_result.dart';
import 'payments_state.dart';

final paymentsApiProvider = Provider<PaymentsApi>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return PaymentsApi(tokenStorage: tokenStorage);
});

final paymentsPagedProvider = FutureProvider<PaymentsPageResult>((ref) {
  final filter = ref.watch(paymentsFilterProvider);
  return ref.read(paymentsApiProvider).getPaymentsPaged(
        page: filter.page,
        size: filter.size,
        sort: filter.sort?.trim().isEmpty == true ? null : filter.sort,
        referenceId: filter.referenceId?.trim().isEmpty == true
            ? null
            : filter.referenceId,
        status: filter.status?.trim().isEmpty == true ? null : filter.status,
      );
});

final paymentByIdProvider =
    FutureProvider.family<Payment, String>((ref, id) {
  return ref.read(paymentsApiProvider).getPaymentById(id);
});

/// Payment linked to a reservation (referenceId = reservationId). Used for Pay Now on reservation details.
/// Client does not create payments; backend creates payment for reservation when appropriate.
final paymentForReservationProvider =
    FutureProvider.family<Payment?, String>((ref, reservationId) async {
  final result = await ref.read(paymentsApiProvider).getPaymentsPaged(
        page: 0,
        size: 10,
        sort: 'createdAt',
        referenceId: reservationId,
      );
  return result.items.isNotEmpty ? result.items.first : null;
});
