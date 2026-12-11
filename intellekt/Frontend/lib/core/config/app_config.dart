/// Build-time and runtime configuration.
///
/// The backend base URL is resolved in this order:
///   1. A URL the student saved in Profile > Settings > Backend server
///      (stored in SharedPreferences; useful for ngrok URLs that change).
///   2. `--dart-define=API_BASE_URL=...` passed to flutter run / build.
///   3. [AppConfig.fallbackBaseUrl] (Android emulator -> host machine).
abstract final class AppConfig {
  static const String appName = 'IntelleKt';
  static const String appVersion = '1.0.0';

  /// Value from `--dart-define=API_BASE_URL=...`, empty if not provided.
  static const String dartDefineBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  /// Android emulator alias for the host machine's localhost. This is only a
  /// development default, not an assumption about where the backend runs.
  static const String fallbackBaseUrl = 'http://10.0.2.2:8000';

  static String get defaultBaseUrl =>
      dartDefineBaseUrl.isNotEmpty ? dartDefineBaseUrl : fallbackBaseUrl;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Splash screen minimum display time so the launch animation can finish.
  static const Duration splashMinimumDuration = Duration(milliseconds: 1400);

  /// Maximum number of recently visited topics remembered on the device.
  static const int maxRecentTopics = 12;

  /// Normalises a user-entered URL: trims, removes trailing slashes.
  static String normaliseBaseUrl(String raw) {
    var url = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// True if [raw] looks like an absolute http(s) URL.
  static bool isValidBaseUrl(String raw) {
    final uri = Uri.tryParse(normaliseBaseUrl(raw));
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
