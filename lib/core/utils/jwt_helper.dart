import 'dart:convert';

/// Reads the payload of a JWT (no verification) and returns the [sub] claim if present.
/// Used as fallback when /api/auth/me is unavailable (e.g. 403).
String? getSubjectFromAccessToken(String? accessToken) {
  if (accessToken == null || accessToken.isEmpty) return null;
  final parts = accessToken.split('.');
  if (parts.length != 3) return null;
  try {
    String payload = parts[1];
    payload = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(payload));
    final map = jsonDecode(decoded) as Map<String, dynamic>?;
    if (map == null) return null;
    final sub = map['sub'];
    return sub is String ? sub : sub?.toString();
  } catch (_) {
    return null;
  }
}
