# locationmanagement_flutter

Drive – client-only car rental mobile app (Flutter, Material 3, Riverpod, GoRouter).

**DEV:** This app is client-only. Admin management (cars CRUD, dashboards) lives in the Angular app. Payments are created only from Trip details, not from a standalone payments list.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Troubleshooting

### "Error connecting to the service protocol" on Android emulator

This message means the IDE/debugger lost connection to the Dart VM on the device (hot reload, DevTools). The app is still running; it is not an app bug.

**Try:**
1. **Run again** – `flutter run -d <device>` (often works on second run).
2. **Cold boot the emulator** – AVD Manager → your device → Cold Boot Now, then run the app again.
3. **Check firewall/antivirus** – Ensure they are not blocking connections to `127.0.0.1` on high ports (e.g. 53211).
4. **Use profile/release** – `flutter run -d <device> --profile` avoids some debug service setup.
