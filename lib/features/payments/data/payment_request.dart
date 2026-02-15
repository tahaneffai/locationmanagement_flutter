/// Request body for creating a payment (POST /api/payments).
class PaymentRequest {
  PaymentRequest({
    required this.referenceId,
    required this.referenceType,
    required this.amount,
    this.currency,
  });

  final String referenceId;
  final String referenceType;
  final double amount;
  final String? currency;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'referenceId': referenceId,
      'referenceType': referenceType,
      'amount': amount,
      if (currency != null && currency!.trim().isNotEmpty) 'currency': currency,
    };
  }

  factory PaymentRequest.fromJson(Map<String, dynamic> json) {
    final amountRaw = json['amount'];
    double amount = 0;
    if (amountRaw is num) {
      amount = amountRaw.toDouble();
    } else if (amountRaw is String) {
      amount = double.tryParse(amountRaw) ?? 0;
    }
    return PaymentRequest(
      referenceId: json['referenceId'] as String? ?? '',
      referenceType: json['referenceType'] as String? ?? '',
      amount: amount,
      currency: json['currency'] as String?,
    );
  }
}
