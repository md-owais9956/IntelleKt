/// Typed failures surfaced to the UI. Every API error is mapped to one of
/// these by `ApiErrorMapper`, so screens never deal with Dio directly.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Human-readable message, safe to show to the student.
  final String message;

  /// Short title for error states.
  String get title;

  /// Whether retrying the same request could reasonably succeed.
  bool get isRetryable => false;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure, refused connection, wrong base URL.
final class NetworkException extends AppException {
  const NetworkException([
    super.message =
        'Could not reach the IntelleKt server. Check your internet connection '
            'and the backend address in Settings.',
  ]);
  @override
  String get title => 'Connection problem';
  @override
  bool get isRetryable => true;
}

/// Connect / send / receive timeout.
final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([
    super.message = 'The server took too long to respond. Please try again.',
  ]);
  @override
  String get title => 'Request timed out';
  @override
  bool get isRetryable => true;
}

/// HTTP 401 - missing, invalid or expired token, or wrong credentials.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]);
  @override
  String get title => 'Not signed in';
}

/// HTTP 400 - e.g. "Email already registered".
final class BadRequestException extends AppException {
  const BadRequestException(super.message);
  @override
  String get title => 'Request not accepted';
}

/// HTTP 404 - e.g. "Topic not found", "No questions available for this topic".
final class NotFoundException extends AppException {
  const NotFoundException(super.message);
  @override
  String get title => 'Not found';
}

/// HTTP 422 - FastAPI / Pydantic validation error.
final class ValidationException extends AppException {
  const ValidationException(super.message, {this.fieldErrors = const {}});

  /// Field name -> message, parsed from FastAPI's `detail` list.
  final Map<String, String> fieldErrors;

  @override
  String get title => 'Please check your input';
}

/// HTTP 5xx.
final class ServerException extends AppException {
  const ServerException([
    super.message = 'The server ran into a problem. Please try again shortly.',
  ]);
  @override
  String get title => 'Server error';
  @override
  bool get isRetryable => true;
}

/// The response did not have the expected structure.
final class InvalidResponseException extends AppException {
  const InvalidResponseException([
    super.message = 'The server returned data in an unexpected format.',
  ]);
  @override
  String get title => 'Unexpected response';
}

/// A feature the Phase-I report describes but the backend does not yet
/// expose. The UI is built; only the integration is missing.
final class FeatureNotAvailableException extends AppException {
  const FeatureNotAvailableException(this.featureName, super.message);

  final String featureName;

  @override
  String get title => '$featureName is awaiting backend integration';
}

/// Anything else.
final class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong. Please try again.',
  ]);
  @override
  String get title => 'Something went wrong';
  @override
  bool get isRetryable => true;
}

/// Converts any thrown object to an [AppException].
AppException asAppException(Object error) {
  if (error is AppException) return error;
  return const UnknownException();
}
