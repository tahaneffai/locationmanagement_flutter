/// Payment response model from payments API.
class Payment {
  Payment({
    this.id,
    this.referenceId,
    this.referenceType,
    this.amount,
    this.currency,
    this.status,
    this.createdAt,
  });

  final String? id;
  final String? referenceId;
  final String? referenceType;
  final double? amount;
  final String? currency;
  final String? status;
  final String? createdAt;

  factory Payment.fromJson(Map<String, dynamic> json) {
    final amountRaw = json['amount'];
    double? amount;
    if (amountRaw != null) {
      if (amountRaw is num) {
        amount = amountRaw.toDouble();
      } else if (amountRaw is String) {
        amount = double.tryParse(amountRaw);
      }
    }
    return Payment(
      id: json['id'] as String?,
      referenceId: json['referenceId'] as String?,
      referenceType: json['referenceType'] as String?,
      amount: amount,
      currency: json['currency'] as String?,
      status: json['status'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      if (referenceId != null) 'referenceId': referenceId,
      if (referenceType != null) 'referenceType': referenceType,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (status != null) 'status': status,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }
}

String paymentStatusLabel(String? s) {
  if (s == null || s.isEmpty) return 'Unknown';
  switch (s.toUpperCase()) {
    case 'PENDING':
      return 'Pending';
    case 'SUCCESS':
      return 'Success';
    case 'FAILED':
      return 'Failed';
    default:
      return s;
  }
}
