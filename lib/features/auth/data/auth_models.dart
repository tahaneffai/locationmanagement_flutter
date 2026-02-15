/// Response from login or refresh; tokens may be at root or under [data].
class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    this.refreshToken,
    this.tokenType = 'Bearer',
  });

  final String accessToken;
  final String? refreshToken;
  final String tokenType;
}
