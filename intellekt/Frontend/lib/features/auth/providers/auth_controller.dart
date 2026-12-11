import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/config/app_config.dart';
import '../../../data/models/auth_models.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState._({
    required this.status,
    this.session,
    this.sessionExpired = false,
  });

  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.authenticated(StudentSession session)
      : this._(status: AuthStatus.authenticated, session: session);

  const AuthState.unauthenticated({bool sessionExpired = false})
      : this._(
            status: AuthStatus.unauthenticated,
            sessionExpired: sessionExpired);

  final AuthStatus status;
  final StudentSession? session;

  /// True when the user was signed out because the server rejected the token.
  final bool sessionExpired;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

/// Owns the authentication lifecycle. Screens call [login] / [register] and
/// handle the thrown AppException themselves (for inline error messages).
class AuthController extends Notifier<AuthState> {
  bool _bootstrapped = false;

  @override
  AuthState build() => const AuthState.unknown();

  /// Called once by the splash screen.
  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    final repo = ref.read(authRepositoryProvider);
    final results = await Future.wait<Object?>([
      repo.restoreSession().catchError((Object _) => null),
      Future<void>.delayed(AppConfig.splashMinimumDuration),
    ]);
    final session = results.first as StudentSession?;
    state = session == null
        ? const AuthState.unauthenticated()
        : AuthState.authenticated(session);
  }

  Future<void> login({required String email, required String password}) async {
    final session = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    state = AuthState.authenticated(session);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final session = await ref.read(authRepositoryProvider).registerAndLogin(
          fullName: fullName,
          email: email,
          password: password,
        );
    state = AuthState.authenticated(session);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState.unauthenticated();
  }

  /// Invoked by AuthInterceptor on a 401 from a protected route.
  void onSessionExpired() {
    if (!state.isAuthenticated) return;
    ref.read(authRepositoryProvider).clearLocalSession();
    state = const AuthState.unauthenticated(sessionExpired: true);
  }

  /// Keeps the cached name in sync with `/student/dashboard`.
  void syncName(String fullName) {
    final session = state.session;
    if (session == null || fullName.isEmpty || session.fullName == fullName) {
      return;
    }
    ref.read(authRepositoryProvider).updateCachedName(fullName);
    state = AuthState.authenticated(session.copyWith(fullName: fullName));
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Convenience: the current session (null when signed out).
final currentSessionProvider = Provider<StudentSession?>(
  (ref) => ref.watch(authControllerProvider).session,
);

/// The signed-in student's id. Data providers watch this so that cached
/// server data is discarded when the student signs out or switches account.
final sessionScopeProvider = Provider<int?>(
  (ref) => ref.watch(authControllerProvider.select((s) => s.session?.studentId)),
);
