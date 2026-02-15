import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter state for rentals list: backend-supported filters and pagination.
class RentalsFilter {
  const RentalsFilter({
    this.page = 0,
    this.size = 10,
    this.sort,
    this.userId,
    this.status,
  });

  final int page;
  final int size;
  final String? sort;
  final String? userId;
  final String? status;

  RentalsFilter copyWith({
    int? page,
    int? size,
    String? sort,
    String? userId,
    String? status,
  }) {
    return RentalsFilter(
      page: page ?? this.page,
      size: size ?? this.size,
      sort: sort ?? this.sort,
      userId: userId ?? this.userId,
      status: status ?? this.status,
    );
  }

  bool get hasActiveFilters =>
      (sort != null && sort!.trim().isNotEmpty) ||
      (userId != null && userId!.trim().isNotEmpty) ||
      (status != null && status!.trim().isNotEmpty);
}

class RentalsFilterNotifier extends Notifier<RentalsFilter> {
  @override
  RentalsFilter build() => const RentalsFilter();

  void update({
    String? sort,
    String? userId,
    String? status,
  }) {
    state = RentalsFilter(
      page: 0,
      size: state.size,
      sort: sort,
      userId: userId,
      status: status,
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
    state = const RentalsFilter();
  }
}

final rentalsFilterProvider =
    NotifierProvider<RentalsFilterNotifier, RentalsFilter>(
  RentalsFilterNotifier.new,
);
