import '../../core/errors/app_exception.dart';
import '../../core/storage/session_storage.dart';
import '../models/auth_models.dart';
import '../services/auth_api.dart';
import '../services/student_api.dart';

/// Coordinates the auth API with secure session storage.
class AuthRepository {
  AuthRepository({
    required AuthApi authApi,
    required StudentApi studentApi,
    required SessionStorage sessionStorage,
  })  : _authApi = authApi,
        _studentApi = studentApi,
        _storage = sessionStorage;

  final AuthApi _authApi;
  final StudentApi _studentApi;
  final SessionStorage _storage;

  /// Signs in and persists the token. The login response has no name, so the
  /// name is read from `/student/dashboard` (field `student`) when possible.
  Future<StudentSession> login({
    required String email,
    required String password,
    String? knownFullName,
  }) async {
    final normalisedEmail = email.trim();
    final response = await _authApi.login(
      LoginRequest(email: normalisedEmail, password: password),
    );

    await _storage.saveSession(StoredSession(
      accessToken: response.accessToken,
      tokenType: response.tokenType,
      studentId: response.studentId,
      fullName: knownFullName,
      email: normalisedEmail,
    ));

    var fullName = knownFullName;
    if (fullName == null) {
      try {
        final dashboard = await _studentApi.fetchDashboard();
        if (dashboard.studentName.isNotEmpty) {
          fullName = dashboard.studentName;
          await _storage.saveFullName(fullName);
        }
      } on AppException {
        // Name is optional for the session; the dashboard will retry.
      }
    }

    return StudentSession(
      studentId: response.studentId,
      fullName: fullName,
      email: normalisedEmail,
    );
  }

  /// Registers, then signs in with the same credentials so the student lands
  /// directly on the dashboard.
  Future<StudentSession> registerAndLogin({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final registered = await _authApi.register(RegisterRequest(
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
    ));
    return login(
      email: email,
      password: password,
      knownFullName: registered.fullName,
    );
  }

  /// Restores a stored session. The token is validated against
  /// `/student/dashboard`; a 401 clears it. If the server is unreachable, the
  /// stored session is kept so the student can retry once online.
  Future<StudentSession?> restoreSession() async {
    final stored = await _storage.readSession();
    if (stored == null) return null;

    var session = StudentSession(
      studentId: stored.studentId,
      fullName: stored.fullName,
      email: stored.email,
    );

    try {
      final dashboard = await _studentApi.fetchDashboard();
      if (dashboard.studentName.isNotEmpty &&
          dashboard.studentName != stored.fullName) {
        await _storage.saveFullName(dashboard.studentName);
        session = session.copyWith(fullName: dashboard.studentName);
      }
    } on UnauthorizedException {
      await _storage.clear();
      return null;
    } on AppException {
      // Offline or server error: keep the local session.
    }
    return session;
  }

  /// Ends the server session (best effort) and always clears local storage.
  Future<void> logout() async {
    try {
      await _authApi.logout();
    } on AppException {
      // Token may already be expired or the server unreachable.
    } finally {
      await _storage.clear();
    }
  }

  /// Clears local data after the server rejected the token.
  Future<void> clearLocalSession() => _storage.clear();

  Future<void> updateCachedName(String fullName) =>
      _storage.saveFullName(fullName);
}
