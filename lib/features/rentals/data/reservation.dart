/// Reservation response model from rentals API (ReservationResponse).
/// All fields nullable; dates and status as strings from API.
class Reservation {
  Reservation({
    this.id,
    this.userId,
    this.carId,
    this.startDate,
    this.endDate,
    this.totalAmount,
    this.status,
    this.createdAt,
  });

  final String? id;
  final String? userId;
  final String? carId;
  final String? startDate;
  final String? endDate;
  final double? totalAmount;
  final String? status;
  final String? createdAt;

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      carId: json['carId'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      status: json['status'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      if (carId != null) 'carId': carId,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (totalAmount != null) 'totalAmount': totalAmount,
      if (status != null) 'status': status,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }
}

/// UI label for API status string.
String reservationStatusLabel(String? s) {
  if (s == null || s.isEmpty) return 'Unknown';
  switch (s.toUpperCase()) {
    case 'PENDING':
      return 'Pending';
    case 'CONFIRMED':
      return 'Confirmed';
    case 'CANCELLED':
      return 'Cancelled';
    case 'COMPLETED':
      return 'Completed';
    default:
      return s;
  }
}
