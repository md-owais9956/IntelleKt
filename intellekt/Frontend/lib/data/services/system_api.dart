import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_error_mapper.dart';

/// Result of a backend reachability check.
class HealthStatus {
  const HealthStatus({required this.status, required this.database});

  final String status;
  final String database;

  bool get isHealthy => status == 'healthy';
}

/// Public system routes. Uses its own short-lived Dio so the Settings screen
/// can test a URL before it is saved.
class SystemApi {
  /// `GET /health` -> `{"status": "healthy", "database": "connected"}`
  static Future<HealthStatus> checkHealth(String baseUrl) async {
    final dio = Dio(BaseOptions(
      baseUrl: AppConfig.normaliseBaseUrl(baseUrl),
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    ));
    try {
      final response = await dio.get<dynamic>(ApiEndpoints.health);
      final data = response.data;
      if (data is! Map) throw const InvalidResponseException();
      return HealthStatus(
        status: data['status']?.toString() ?? 'unknown',
        database: data['database']?.toString() ?? 'unknown',
      );
    } catch (error) {
      throw ApiErrorMapper.map(error);
    } finally {
      dio.close();
    }
  }
}
