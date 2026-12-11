/// Keys for secure storage and SharedPreferences.
abstract final class StorageKeys {
  // Secure storage (session)
  static const String accessToken = 'auth.access_token';
  static const String tokenType = 'auth.token_type';
  static const String studentId = 'auth.student_id';
  static const String fullName = 'auth.full_name';
  static const String email = 'auth.email';

  // SharedPreferences (non-sensitive)
  static const String themeMode = 'settings.theme_mode';
  static const String baseUrlOverride = 'settings.base_url_override';

  /// Recently visited topics are stored per student so accounts don't mix.
  static String recentTopics(int studentId) => 'learning.recent_topics.$studentId';
}
