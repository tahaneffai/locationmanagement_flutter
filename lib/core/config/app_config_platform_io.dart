// Used on Android, iOS, and desktop where dart:io is available.
import 'dart:io' show Platform;

String getApiHost() => Platform.isAndroid ? '10.0.2.2' : 'localhost';
