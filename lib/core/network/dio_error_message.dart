import 'package:dio/dio.dart';

/// Returns a short, user-friendly message for [DioException].
/// For 4xx/5xx with a JSON body, parses message/errors from the response.
String dioErrorMessage(DioException e) {
  // Prefer parsed response body over Dio's generic message.
  final data = e.response?.data;
  if (data is Map<String, dynamic>) {
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map && first['message'] != null) {
        return first['message'] as String;
      }
    }
    final message = data['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }
  }
  return e.message ?? e.type.name;
}
