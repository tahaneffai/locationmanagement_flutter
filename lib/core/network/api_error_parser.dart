import 'package:dio/dio.dart';

/// Extracts a user-friendly message from Dio or backend response body.
/// Order: first error.message from [errors] → [message] → "Unexpected error".
class ApiErrorParser {
  ApiErrorParser._();

  static const String _fallback = 'Unexpected error';

  /// From backend response body (Map). Uses errors[0].message, else message, else fallback.
  static String fromResponseBody(Map<String, dynamic>? data) {
    if (data == null) return _fallback;
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map) {
        final msg = first['message'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    }
    final message = data['message'];
    if (message is String && message.isNotEmpty) return message;
    return _fallback;
  }

  /// From [DioException]. Uses response.data if present, else Dio message, else fallback.
  static String fromDioException(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) return fromResponseBody(data);
    if (e.message != null && e.message!.isNotEmpty) return e.message!;
    return _fallback;
  }
}
