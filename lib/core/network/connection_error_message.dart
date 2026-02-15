import 'package:flutter/foundation.dart';

/// User-friendly message for connection/network errors.
/// On web, connection failures are often due to CORS.
String connectionErrorMessage() {
  if (kIsWeb) {
    return "Request blocked (often CORS). The backend must allow this app's origin "
        "(e.g. add Access-Control-Allow-Origin for your app URL, such as http://localhost:3000).";
  }
  return 'Cannot reach server. Please check that the backend is running and try again.';
}
