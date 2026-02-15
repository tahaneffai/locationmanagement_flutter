/// Backend wrapper: { "success", "message", "data", "errors" }.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.errors = const [],
  });

  final bool success;
  final String? message;
  final T? data;
  final List<dynamic> errors;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T? Function(dynamic)? fromJsonT,
  ) {
    final dataRaw = json['data'];
    final T? data = dataRaw == null
        ? null
        : (fromJsonT != null ? fromJsonT(dataRaw) : dataRaw as T?);
    final errorsRaw = json['errors'];
    final List<dynamic> errors = errorsRaw is List ? errorsRaw : [];
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: data,
      errors: errors,
    );
  }

  /// Parses raw response map into ApiResponse with data as Map.
  static ApiResponse<Map<String, dynamic>> fromJsonMap(Map<String, dynamic> json) {
    return ApiResponse.fromJson(json, (v) => v is Map ? Map<String, dynamic>.from(v) : null);
  }
}
