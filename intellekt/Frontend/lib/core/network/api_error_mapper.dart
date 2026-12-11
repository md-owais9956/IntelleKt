import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Maps Dio failures and FastAPI error bodies to [AppException]s.
///
/// FastAPI returns errors as `{"detail": "..."}` for HTTPException, and as
/// `{"detail": [{"loc": [...], "msg": "...", "type": "..."}]}` for 422
/// validation errors. Both shapes are handled.
abstract final class ApiErrorMapper {
  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is! DioException) return const UnknownException();

    // The interceptor may already have wrapped an AppException.
    final inner = error.error;
    if (inner is AppException) return inner;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badCertificate:
        return const NetworkException(
            'The server\'s security certificate could not be verified.');
      case DioExceptionType.cancel:
        return const UnknownException('The request was cancelled.');
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        // SocketException and similar end up here on some platforms.
        final text = '${error.error ?? ''} ${error.message ?? ''}';
        if (text.contains('SocketException') ||
            text.contains('Failed host lookup') ||
            text.contains('Connection refused') ||
            text.contains('HttpException')) {
          return const NetworkException();
        }
        return const UnknownException();
    }
  }

  static AppException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final data = response?.data;
    final detail = _detailMessage(data);

    if (status == 400) {
      return BadRequestException(detail ?? 'The request could not be processed.');
    }
    if (status == 401 || status == 403) {
      return UnauthorizedException(
          detail == null || detail == 'Not authenticated'
              ? 'Your session has expired. Please sign in again.'
              : detail);
    }
    if (status == 404) {
      return NotFoundException(detail ?? 'The requested item was not found.');
    }
    if (status == 422) {
      final fields = _fieldErrors(data);
      final message = fields.isNotEmpty
          ? fields.values.first
          : (detail ?? 'Some of the submitted information is invalid.');
      return ValidationException(message, fieldErrors: fields);
    }
    if (status >= 500) {
      return const ServerException();
    }
    return UnknownException(detail ?? 'Unexpected response ($status).');
  }

  /// Extracts `detail` when it is a string.
  static String? _detailMessage(dynamic data) {
    if (data is Map && data['detail'] is String) {
      return data['detail'] as String;
    }
    if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data.trim();
    }
    return null;
  }

  /// Extracts FastAPI 422 field errors: `{"detail": [{"loc": ["body", "email"], "msg": "..."}]}`.
  static Map<String, String> _fieldErrors(dynamic data) {
    final result = <String, String>{};
    if (data is! Map || data['detail'] is! List) return result;
    for (final item in data['detail'] as List) {
      if (item is! Map) continue;
      final loc = item['loc'];
      final msg = item['msg']?.toString();
      if (msg == null) continue;
      final field = (loc is List && loc.isNotEmpty) ? loc.last.toString() : 'form';
      result.putIfAbsent(field, () => _friendly(field, msg));
    }
    return result;
  }

  static String _friendly(String field, String msg) {
    final name = field.replaceAll('_', ' ');
    final cleaned = msg.replaceFirst(RegExp(r'^Value error, '), '');
    if (name.isEmpty) return cleaned.isEmpty ? 'Invalid input' : cleaned;
    if (cleaned.isEmpty) return 'Invalid $name';
    return '${name[0].toUpperCase()}${name.substring(1)}: $cleaned';
  }
}
