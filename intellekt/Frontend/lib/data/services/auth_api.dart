import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/json_parsing.dart';
import '../models/auth_models.dart';

/// `/auth/*` routes.
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  /// `POST /auth/register` -> 200 `{message, student_id, full_name}`;
  /// 400 "Email already registered"; 422 validation errors.
  Future<RegisterResponse> register(RegisterRequest request) async {
    final data = await _client.post(ApiEndpoints.register, body: request.toJson());
    return RegisterResponse.fromJson(Json.asMap(data));
  }

  /// `POST /auth/login` -> 200 `{message, access_token, token_type, student_id}`;
  /// 401 "Incorrect email or password".
  Future<LoginResponse> login(LoginRequest request) async {
    final data = await _client.post(ApiEndpoints.login, body: request.toJson());
    return LoginResponse.fromJson(Json.asMap(data));
  }

  /// `POST /auth/logout` (Bearer) -> 200 `{message}`. Deletes the server
  /// session for the current token.
  Future<void> logout() async {
    await _client.post(ApiEndpoints.logout);
  }
}
