import 'package:dio/dio.dart';

import '../storage/session_storage.dart';
import 'api_endpoints.dart';

/// Attaches `Authorization: Bearer <token>` to protected requests and reports
/// 401 responses on protected routes as an expired session.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SessionStorage sessionStorage,
    required void Function() onSessionExpired,
  })  : _sessionStorage = sessionStorage,
        _onSessionExpired = onSessionExpired;

  final SessionStorage _sessionStorage;
  final void Function() _onSessionExpired;

  static const String _attachedFlag = 'auth_attached';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!ApiEndpoints.unauthenticatedRoutes.contains(options.path)) {
      final token = await _sessionStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        options.extra[_attachedFlag] = true;
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    final wasAuthenticated = err.requestOptions.extra[_attachedFlag] == true;
    final isLogout = err.requestOptions.path == ApiEndpoints.logout;

    // A 401 on a protected route means the token is invalid or expired
    // (the backend issues 7-day sessions). Logout failures are ignored
    // because the session is being cleared anyway.
    if (status == 401 && wasAuthenticated && !isLogout) {
      _onSessionExpired();
    }
    handler.next(err);
  }
}
