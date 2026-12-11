/// Every route the IntelleKt FastAPI backend (IntelleKt_backend_V1.ipynb)
/// actually exposes. Nothing here is invented: if a route is not in the
/// notebook, it is not in this file. See docs/BACKEND_INTEGRATION.md.
abstract final class ApiEndpoints {
  // Public
  static const String root = '/'; // GET
  static const String health = '/health'; // GET

  // Auth
  static const String register = '/auth/register'; // POST
  static const String login = '/auth/login'; // POST
  static const String logout = '/auth/logout'; // POST (Bearer)

  // Curriculum (Bearer)
  static const String subjects = '/subjects'; // GET
  static String subjectTopics(int subjectId) =>
      '/subjects/$subjectId/topics'; // GET
  static String topicQuestions(int topicId) =>
      '/topics/$topicId/questions'; // GET

  // Quizzes (Bearer)
  static const String submitQuiz = '/quizzes/submit'; // POST

  // Student (Bearer)
  static const String dashboard = '/student/dashboard'; // GET
  static const String progress = '/student/progress'; // GET
  static const String recommendations = '/student/recommendations'; // GET

  // Gamification (Bearer)
  static const String levels = '/gamification/levels'; // GET

  /// Routes that never carry a token and whose 401 means "wrong credentials"
  /// rather than "session expired".
  static const Set<String> unauthenticatedRoutes = {
    root,
    health,
    register,
    login,
  };
}
