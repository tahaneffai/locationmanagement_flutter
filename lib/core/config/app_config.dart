import 'app_config_platform_stub.dart'
    if (dart.library.io) 'app_config_platform_io.dart' as platform;

/// Single source of truth for API base URL. All Dio clients must use [apiBaseUrl].
/// On Android emulator, host is 10.0.2.2 so the app can reach the host machine's backend.
class AppConfig {
  AppConfig._();

  static String get _apiHost => platform.getApiHost();

  static String get authBaseUrl => 'http://$_apiHost:8081';
  static String get catalogBaseUrl => 'http://$_apiHost:8082';
  static String get rentalsBaseUrl => 'http://$_apiHost:8083';
  static String get paymentsBaseUrl => 'http://$_apiHost:8085';
  static String get gatewayBaseUrl => 'http://$_apiHost:8080';
  static const bool useGateway = false;

  /// Admin dashboard (Angular) base URL. Documented for reference only; not used by this Flutter client app.
  static String get adminBaseUrl => 'http://$_apiHost:4200';

  /// Effective base URL for all API calls. Use this when creating Dio or any HTTP client.
  static String get apiBaseUrl => useGateway ? gatewayBaseUrl : authBaseUrl;
}
