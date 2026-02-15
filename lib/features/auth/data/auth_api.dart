import 'package:dio/dio.dart';

import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

class AuthApi {
  AuthApi({required TokenStorage tokenStorage})
      : _tokenStorage = tokenStorage,
        _dio = createDioClient(tokenStorage);

  final TokenStorage _tokenStorage;
  final Dio _dio;

  /// POST /api/auth/register
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
      },
    );
  }

  /// POST /api/auth/login. Reads tokens from ApiResponse wrapper: response.data["data"].
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final raw = response.data;
    if (raw == null) {
      throw Exception('Login response body was null');
    }

    final apiResponse = ApiResponse.fromJsonMap(raw);
    final data = apiResponse.data;
    if (data == null) {
      throw Exception(apiResponse.message ?? 'Login response had no data');
    }

    final accessToken = data['accessToken'] as String? ?? data['token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception(apiResponse.message ?? 'Login response had no accessToken');
    }

    final refreshToken = data['refreshToken'] as String?;
    return AuthResponse(
      accessToken: accessToken,
      refreshToken: refreshToken?.isNotEmpty == true ? refreshToken : null,
      tokenType: (data['tokenType'] as String?)?.isNotEmpty == true
          ? (data['tokenType'] as String)
          : 'Bearer',
    );
  }

  /// POST /api/auth/refresh. Reads tokens from response.data["data"].
  Future<AuthResponse> refresh() async {
    final refreshToken = _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception('No refresh token available');
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/refresh',
      data: {'refreshToken': refreshToken},
    );

    final raw = response.data;
    if (raw == null) {
      throw Exception('Refresh response body was null');
    }

    final apiResponse = ApiResponse.fromJsonMap(raw);
    final data = apiResponse.data;
    if (data == null) {
      throw Exception(apiResponse.message ?? 'Refresh response had no data');
    }

    final accessToken = data['accessToken'] as String? ?? data['token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception(apiResponse.message ?? 'Refresh response had no accessToken');
    }

    final newRefreshToken = data['refreshToken'] as String?;
    return AuthResponse(
      accessToken: accessToken,
      refreshToken: newRefreshToken?.isNotEmpty == true ? newRefreshToken : null,
      tokenType: (data['tokenType'] as String?)?.isNotEmpty == true
          ? (data['tokenType'] as String)
          : 'Bearer',
    );
  }

  /// GET /api/auth/me. Returns user from ApiResponse wrapper: response.data["data"].
  Future<Map<String, dynamic>> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/auth/me');
    final raw = response.data;
    if (raw == null) return {};
    final apiResponse = ApiResponse.fromJsonMap(raw);
    final data = apiResponse.data;
    if (data == null) return {};
    return data;
  }
}
