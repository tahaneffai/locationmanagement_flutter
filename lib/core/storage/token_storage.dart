import 'package:shared_preferences/shared_preferences.dart';

const String _keyAccessToken = 'access_token';
const String _keyRefreshToken = 'refresh_token';
const String _keyTokenType = 'token_type';

/// Persists and retrieves access token, refresh token, and token type using [SharedPreferences].
class TokenStorage {
  TokenStorage(this._prefs);

  final SharedPreferences _prefs;

  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(_keyAccessToken, token);
  }

  String? getAccessToken() {
    return _prefs.getString(_keyAccessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(_keyRefreshToken, token);
  }

  String? getRefreshToken() {
    return _prefs.getString(_keyRefreshToken);
  }

  Future<void> saveTokenType(String type) async {
    await _prefs.setString(_keyTokenType, type);
  }

  String get tokenType => _prefs.getString(_keyTokenType) ?? 'Bearer';

  /// Saves access token, optional refresh token, and optional token type.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? tokenType,
  }) async {
    await _prefs.setString(_keyAccessToken, accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _prefs.setString(_keyRefreshToken, refreshToken);
    }
    if (tokenType != null && tokenType.isNotEmpty) {
      await _prefs.setString(_keyTokenType, tokenType);
    }
  }

  Future<void> clear() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyTokenType);
  }
}
