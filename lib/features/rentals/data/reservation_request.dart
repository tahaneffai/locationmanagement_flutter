/// Request body for creating a reservation (POST /api/rentals).
/// startDate/endDate sent as yyyy-MM-dd strings.
class ReservationRequest {
  ReservationRequest({
    required this.userId,
    required this.carId,
    required this.startDate,
    required this.endDate,
  });

  final String userId;
  final String carId;
  final DateTime startDate;
  final DateTime endDate;

  static String _toDateString(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'carId': carId,
      'startDate': _toDateString(startDate),
      'endDate': _toDateString(endDate),
    };
  }

  factory ReservationRequest.fromJson(Map<String, dynamic> json) {
    final startStr = json['startDate'] as String? ?? '';
    final endStr = json['endDate'] as String? ?? '';
    return ReservationRequest(
      userId: json['userId'] as String? ?? '',
      carId: json['carId'] as String? ?? '',
      startDate: startStr.isEmpty ? DateTime.now() : DateTime.parse(startStr),
      endDate: endStr.isEmpty ? DateTime.now() : DateTime.parse(endStr),
    );
  }
}
