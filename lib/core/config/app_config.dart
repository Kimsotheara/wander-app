/// Compile-time configuration.
///
/// The Google Maps Platform key is injected at build time so it never lives
/// in source control:
///
/// ```sh
/// flutter run --dart-define=MAPS_API_KEY=YOUR_KEY
/// ```
abstract final class AppConfig {
  static const String mapsApiKey = String.fromEnvironment('MAPS_API_KEY');

  static const bool hasMapsApiKey = mapsApiKey != '';

  static const String appName = 'Wander';
  static const String appVersion = '1.0.0';
}
