class AppConstants {
  // Backend address. Defaults to the Android emulator's alias for this computer.
  // For a phone or release build, pass the deployed URL at build time:
  //   flutter build apk --release --dart-define=API_BASE_URL=https://<backend-url>
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}
