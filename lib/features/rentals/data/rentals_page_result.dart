import 'reservation.dart';

/// Pagination meta from backend { page, size, total }.
class RentalsMeta {
  const RentalsMeta({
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

/// Result of a paginated rentals request.
class RentalsPageResult {
  const RentalsPageResult({
    required this.items,
    required this.meta,
  });

  final List<Reservation> items;
  final RentalsMeta meta;
}
