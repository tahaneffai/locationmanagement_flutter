import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_error_parser.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import 'payment.dart';
import 'payment_request.dart';
import 'payments_page_result.dart';

/// API client for payments service. Uses shared Dio with [AuthInterceptor]
/// and [AppConfig.paymentsBaseUrl].
class PaymentsApi {
  PaymentsApi({required TokenStorage tokenStorage})
      : _dio = createDioClient(tokenStorage)..options.baseUrl = AppConfig.paymentsBaseUrl;

  final Dio _dio;

  List<Payment> _parseList(dynamic dataRaw) {
    if (dataRaw is! List) return [];
    return dataRaw
        .map((e) => Payment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Payment? _parseOne(Map<String, dynamic>? data) {
    if (data == null) return null;
    return Payment.fromJson(data);
  }

  Future<PaymentsPageResult> getPaymentsPaged({
    required int page,
    required int size,
    String? sort,
    String? referenceId,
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
      if (referenceId != null && referenceId.trim().isNotEmpty) {
        queryParams['referenceId'] = referenceId.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        queryParams['status'] = status.trim();
      }
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/payments',
        queryParameters: queryParams,
      );
      final raw = response.data;
      if (raw == null) {
        return PaymentsPageResult(
          items: [],
          meta: PaymentsMeta(page: page, size: size, total: 0),
        );
      }
      final dataRaw = raw['data'];
      final items = _parseList(dataRaw);
      final metaRaw = raw['meta'];
      PaymentsMeta meta = const PaymentsMeta(page: 0, size: 10, total: 0);
      if (metaRaw is Map<String, dynamic>) {
        meta = PaymentsMeta(
          page: (metaRaw['page'] as num?)?.toInt() ?? page,
          size: (metaRaw['size'] as num?)?.toInt() ?? size,
          total: (metaRaw['total'] as num?)?.toInt() ?? 0,
        );
      }
      return PaymentsPageResult(items: items, meta: meta);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  Future<Payment> getPaymentById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/payments/$id');
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final payment = _parseOne(apiResponse.data);
      if (payment == null) throw Exception(apiResponse.message ?? 'Payment not found');
      return payment;
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }

  Future<Payment> createPayment(PaymentRequest req) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/payments',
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

  Future<Payment> completePayment(String id) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/payments/$id/complete',
      );
      final raw = response.data;
      if (raw == null) throw Exception('Response body was null');
      final apiResponse = ApiResponse.fromJsonMap(raw);
      final payment = _parseOne(apiResponse.data);
      if (payment != null) return payment;
      return getPaymentById(id);
    } on DioException catch (e) {
      throw Exception(ApiErrorParser.fromDioException(e));
    }
  }
}
