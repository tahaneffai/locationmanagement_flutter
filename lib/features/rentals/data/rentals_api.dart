import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_error_parser.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import 'reservation.dart';
import 'reservation_request.dart';
import 'rentals_page_result.dart';

/// API client for rentals service. Uses shared Dio with [AuthInterceptor]
/// and [AppConfig.rentalsBaseUrl].
class RentalsApi {
  RentalsApi({required TokenStorage tokenStorage})
      : _dio = createDioClient(tokenStorage)..options.baseUrl = AppConfig.rentalsBaseUrl;

  final Dio _dio;

  List<Reservation> _parseList(dynamic dataRaw) {
    if (dataRaw is! List) return [];
    return dataRaw
        .map((e) => Reservation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Reservation? _parseOne(Map<String, dynamic>? data) {
    if (data == null) return null;
    return Reservation.fromJson(data);
  }

  /// GET /api/rentals with pagination and filters. Only non-null query params sent.
  Future<RentalsPageResult> getRentalsPaged({
    required int page,
    required int size,
    String? sort,
    String? userId,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (sort != null && sort.trim().isNotEmpty) {
        queryParams['sort'] = sort.trim();
      }
      if (userId != null && userId.trim().isNotEmpty) {
        queryParams['userId'] = userId.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        queryParams['status'] = status.trim();
      }
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/rentals',
        queryParameters: queryParams,
      );
      final raw = response.data;
      if (raw == null) {
        return RentalsPageResult(
          items: [],
          meta: RentalsMeta(page: page, size: size, total: 0),
        );
      }
      final dataRaw = raw['data'];
      final items = _parseList(dataRaw);
      final metaRaw = raw['meta'];
      RentalsMeta meta = const RentalsMeta(page: 0, size: 10, total: 0);
      if (metaRaw is Map<String, dynamic>) {
        meta = RentalsMeta(
          page: (metaRaw['page'] as num?)?.toInt() ?? page,
          size: (metaRaw['size'] as num?)?.toInt() ?? size,
          total: (metaRaw['total'] as num?)?.toInt() ?? 0,
        );
      }
      return RentalsPageResult(items: items, meta: meta);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// GET /api/rentals/{id}
  Future<Reservation> getById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/rentals/$id');
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final reservation = _parseOne(apiResponse.data);
      if (reservation == null) throw Exception(apiResponse.message ?? 'Reservation not found');
      return reservation;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// POST /api/rentals
  Future<Reservation> create(ReservationRequest req) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/rentals',
        data: req.toJson(),
      );
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final created = _parseOne(apiResponse.data);
      if (created == null) throw Exception(apiResponse.message ?? 'Create failed');
      return created;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// PATCH /api/rentals/{id}/status. Status sent as query param ?status=CONFIRMED etc.
  Future<Reservation> updateStatus(String id, String status) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/rentals/$id/status',
        queryParameters: <String, dynamic>{'status': status},
      );
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final updated = _parseOne(apiResponse.data);
      if (updated == null) throw Exception(apiResponse.message ?? 'Update failed');
      return updated;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }
}
