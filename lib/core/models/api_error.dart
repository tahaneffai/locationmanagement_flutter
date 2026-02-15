/// Single error item from backend errors array.
class ApiError {
  const ApiError({
    this.code,
    this.field,
    this.message,
  });

  final String? code;
  final String? field;
  final String? message;

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String?,
      field: json['field'] as String?,
      message: json['message'] as String?,
    );
  }
}
