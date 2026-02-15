import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentsFilter {
  const PaymentsFilter({
    this.page = 0,
    this.size = 10,
    this.referenceId,
    this.status,
    this.sort,
  });

  final int page;
  final int size;
  final String? referenceId;
  final String? status;
  final String? sort;

  PaymentsFilter copyWith({
    int? page,
    int? size,
    String? referenceId,
    String? status,
    String? sort,
  }) {
    return PaymentsFilter(
      page: page ?? this.page,
      size: size ?? this.size,
      referenceId: referenceId ?? this.referenceId,
      status: status ?? this.status,
      sort: sort ?? this.sort,
    );
  }

  bool get hasActiveFilters =>
      (referenceId != null && referenceId!.trim().isNotEmpty) ||
      (status != null && status!.trim().isNotEmpty) ||
      (sort != null && sort!.trim().isNotEmpty);
}

class PaymentsFilterNotifier extends Notifier<PaymentsFilter> {
  @override
  PaymentsFilter build() => const PaymentsFilter();

  void update({
    String? referenceId,
    String? status,
    String? sort,
  }) {
    state = PaymentsFilter(
      page: 0,
      size: state.size,
      referenceId: referenceId?.trim().isEmpty == true ? null : referenceId,
      status: status?.trim().isEmpty == true ? null : status,
      sort: sort?.trim().isEmpty == true ? null : sort,
    );
  }

  void nextPage() {
    state = state.copyWith(page: state.page + 1);
  }

  void prevPage() {
    if (state.page > 0) {
      state = state.copyWith(page: state.page - 1);
    }
  }

  void setPage(int page) {
    state = state.copyWith(page: page.clamp(0, 0x7fffffff));
  }

  void setSize(int size) {
    state = state.copyWith(size: size.clamp(1, 100), page: 0);
  }

  void reset() {
    state = const PaymentsFilter();
  }
}

final paymentsFilterProvider =
    NotifierProvider<PaymentsFilterNotifier, PaymentsFilter>(
  PaymentsFilterNotifier.new,
);
