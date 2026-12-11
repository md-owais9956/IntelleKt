import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'api_error_mapper.dart';

/// Builds the configured [Dio] instance.
Dio buildDio({
  required String baseUrl,
  required List<Interceptor> interceptors,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const {
        'Accept': 'application/json',
        // The notebook installs pyngrok. Free ngrok tunnels return an HTML
        // warning page unless this header is present; it is ignored by any
        // other server, so it is always safe to send.
        'ngrok-skip-browser-warning': 'true',
      },
    ),
  );
  dio.interceptors.addAll(interceptors);
  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: false,
      responseHeader: false,
      logPrint: (line) => debugPrint(line.toString()),
    ));
  }
  return dio;
}

/// Thin wrapper that converts all failures to AppException (via ApiErrorMapper).
///
/// Services call [get] / [post] and receive the decoded JSON body.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      return response.data;
    } catch (error) {
      throw ApiErrorMapper.map(error);
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final response = await _dio.post<dynamic>(path, data: body);
      return response.data;
    } catch (error) {
      throw ApiErrorMapper.map(error);
    }
  }
}
