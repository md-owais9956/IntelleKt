import '../../core/utils/json_parsing.dart';

/// Body for `POST /auth/register` (backend: RegisterRequest).
class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'email': email,
        'password': password,
      };
}

/// Response of `POST /auth/register`:
/// `{"message": "...", "student_id": 5, "full_name": "Demo Student"}`
class RegisterResponse {
  const RegisterResponse({
    required this.message,
    required this.studentId,
    required this.fullName,
  });

  final String message;
  final int studentId;
  final String fullName;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(
        message: Json.stringOrNull(json, 'message') ?? 'Registration successful',
        studentId: Json.requireInt(json, 'student_id'),
        fullName: Json.requireString(json, 'full_name'),
      );
}

/// Body for `POST /auth/login` (backend: LoginRequest).
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

/// Response of `POST /auth/login`:
/// `{"message": "...", "access_token": "...", "token_type": "bearer", "student_id": 5}`
class LoginResponse {
  const LoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.studentId,
  });

  final String accessToken;
  final String tokenType;
  final int studentId;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: Json.requireString(json, 'access_token'),
        tokenType: Json.stringOrNull(json, 'token_type') ?? 'bearer',
        studentId: Json.requireInt(json, 'student_id'),
      );
}

/// The signed-in student as known to the app.
///
/// The backend has no profile endpoint, so: [studentId] comes from login,
/// [fullName] from `/student/dashboard` (or registration), and [email] is the
/// address the student typed when signing in.
class StudentSession {
  const StudentSession({
    required this.studentId,
    this.fullName,
    this.email,
  });

  final int studentId;
  final String? fullName;
  final String? email;

  StudentSession copyWith({String? fullName, String? email}) => StudentSession(
        studentId: studentId,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
      );
}
