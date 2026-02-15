import 'payment.dart';

class PaymentsMeta {
  const PaymentsMeta({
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

class PaymentsPageResult {
  const PaymentsPageResult({
    required this.items,
    required this.meta,
  });

  final List<Payment> items;
  final PaymentsMeta meta;
}
