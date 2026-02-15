import 'car.dart';

/// Pagination meta from backend { page, size, total }.
class CatalogMeta {
  const CatalogMeta({
    this.page = 0,
    this.size = 10,
    this.total = 0,
  });

  final int page;
  final int size;
  final int total;

  int get totalPages => size > 0 ? (total / size).ceil().clamp(0, 0x7fffffff) : 0;
  bool get hasNext => (page + 1) * size < total;
  bool get hasPrev => page > 0;
}

/// Result of a paginated cars request.
class CatalogPageResult {
  const CatalogPageResult({
    required this.items,
    required this.meta,
  });

  final List<Car> items;
  final CatalogMeta meta;
}
