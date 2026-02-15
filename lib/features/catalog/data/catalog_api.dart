import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_error_parser.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import 'car.dart';
import 'car_request.dart';
import 'catalog_page_result.dart';

/// API client for catalog service. Uses shared Dio with [AuthInterceptor]
/// and [AppConfig.catalogBaseUrl].
class CatalogApi {
  CatalogApi({required TokenStorage tokenStorage})
      : _dio = createDioClient(tokenStorage)..options.baseUrl = AppConfig.catalogBaseUrl;

  final Dio _dio;

  List<Car> _parseCarList(dynamic dataRaw) {
    if (dataRaw is! List) return [];
    return dataRaw
        .map((e) => Car.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Car? _parseSingleCar(Map<String, dynamic>? data) {
    if (data == null) return null;
    return Car.fromJson(data);
  }

  /// GET /api/catalog/cars with pagination and backend-supported filters.
  /// Backend returns { success, data, errors, meta: { page, size, total } }.
  /// Query params: page, size, sort, brand, year, availableSale (only non-null sent).
  Future<CatalogPageResult> getCarsPaged({
    int page = 0,
    int size = 10,
    String? sort,
    String? brand,
    int? year,
    bool? availableSale,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (sort != null && sort.trim().isNotEmpty) {
        queryParams['sort'] = sort.trim();
      }
      if (brand != null && brand.trim().isNotEmpty) {
        queryParams['brand'] = brand.trim();
      }
      if (year != null) {
        queryParams['year'] = year;
      }
      if (availableSale != null) {
        queryParams['availableSale'] = availableSale;
      }
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/catalog/cars',
        queryParameters: queryParams,
      );
      final raw = response.data;
      if (raw == null) {
        return const CatalogPageResult(items: [], meta: CatalogMeta());
      }
      final dataRaw = raw['data'];
      final items = _parseCarList(dataRaw);
      final metaRaw = raw['meta'];
      CatalogMeta meta = const CatalogMeta();
      if (metaRaw is Map<String, dynamic>) {
        meta = CatalogMeta(
          page: (metaRaw['page'] as num?)?.toInt() ?? 0,
          size: (metaRaw['size'] as num?)?.toInt() ?? 10,
          total: (metaRaw['total'] as num?)?.toInt() ?? 0,
        );
      }
      return CatalogPageResult(items: items, meta: meta);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// GET /api/catalog/cars (no params, for backward compat).
  Future<List<Car>> getCars() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/catalog/cars');
      final raw = response.data;
      if (raw == null) return [];
      final dataRaw = raw['data'];
      return _parseCarList(dataRaw);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// GET /api/catalog/all-cars
  Future<List<Car>> getAllCars() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/catalog/all-cars');
      final raw = response.data;
      if (raw == null) return [];
      final dataRaw = raw['data'];
      return _parseCarList(dataRaw);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// GET /api/catalog/cars/{id}
  Future<Car> getCarById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/catalog/cars/$id');
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final car = _parseSingleCar(apiResponse.data);
      if (car == null) throw Exception(apiResponse.message ?? 'Car not found');
      return car;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// POST /api/catalog/cars
  Future<Car> createCar(CarRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/catalog/cars',
        data: request.toJson(),
      );
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final created = _parseSingleCar(apiResponse.data);
      if (created == null) throw Exception(apiResponse.message ?? 'Create failed');
      return created;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// PUT /api/catalog/cars/{id}
  Future<Car> updateCar(String id, CarRequest request) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/catalog/cars/$id',
        data: request.toJson(),
      );
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final updated = _parseSingleCar(apiResponse.data);
      if (updated == null) throw Exception(apiResponse.message ?? 'Update failed');
      return updated;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  /// DELETE /api/catalog/cars/{id}
  Future<void> deleteCar(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/api/catalog/cars/$id');
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }
}
