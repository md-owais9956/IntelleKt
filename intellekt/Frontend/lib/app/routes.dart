/// Route paths and helpers. Keep every path here so navigation calls never
/// hard-code strings.
abstract final class Routes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';

  // Bottom-navigation roots
  static const String home = '/home';
  static const String explore = '/explore';
  static const String assistant = '/assistant';
  static const String progress = '/progress';
  static const String profile = '/profile';

  // Nested
  static const String recommendations = '/home/recommendations';

  /// Full-screen games area (no bottom navigation). The screen behind this
  /// route is owned by the games teammate.
  static const String games = '/games';

  static String subject(int subjectId) => '/explore/subjects/$subjectId';

  static String topic(int subjectId, int topicId) =>
      '/explore/subjects/$subjectId/topics/$topicId';

  static String quiz(int subjectId, int topicId) => '/quiz/$subjectId/$topicId';

  static String quizResult(int subjectId, int topicId) =>
      '/quiz/$subjectId/$topicId/result';

  /// Routes reachable without signing in.
  static const Set<String> public = {splash, login, register};
}
