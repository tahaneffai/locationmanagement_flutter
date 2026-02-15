import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter state for catalog list: backend-supported filters and pagination.
class CatalogFilter {
  const CatalogFilter({
    this.page = 0,
    this.size = 10,
    this.brand,
    this.year,
    this.availableSale,
    this.sort,
  });

  final int page;
  final int size;
  final String? brand;
  final int? year;
  final bool? availableSale;
  final String? sort;

  CatalogFilter copyWith({
    int? page,
    int? size,
    String? brand,
    int? year,
    bool? availableSale,
    String? sort,
  }) {
    return CatalogFilter(
      page: page ?? this.page,
      size: size ?? this.size,
      brand: brand ?? this.brand,
      year: year ?? this.year,
      availableSale: availableSale ?? this.availableSale,
      sort: sort ?? this.sort,
    );
  }

  bool get hasActiveFilters =>
      (brand != null && brand!.trim().isNotEmpty) ||
      year != null ||
      availableSale != null ||
      (sort != null && sort!.trim().isNotEmpty);
}

class CatalogFilterNotifier extends Notifier<CatalogFilter> {
  @override
  CatalogFilter build() => const CatalogFilter();

  void update({
    String? brand,
    int? year,
    bool? availableSale,
    String? sort,
  }) {
    state = CatalogFilter(
      page: 0,
      size: state.size,
      brand: brand,
      year: year,
      availableSale: availableSale,
      sort: sort,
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
    state = const CatalogFilter();
  }
}

final catalogFilterProvider =
    NotifierProvider<CatalogFilterNotifier, CatalogFilter>(
  CatalogFilterNotifier.new,
);
