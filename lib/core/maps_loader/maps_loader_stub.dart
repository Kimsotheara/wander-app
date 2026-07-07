/// No-op on mobile: the native Maps SDKs get their key from the platform
/// config (AndroidManifest / AppDelegate).
Future<void> loadGoogleMapsScript(String apiKey) async {}
