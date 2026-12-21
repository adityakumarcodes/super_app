import 'package:dio/dio.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:milo/core/config/app_config.dart';
import 'package:milo/core/errors/app_failure.dart';

/// Shared HTTP client that applies timeouts and maps errors to [AppFailure].
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? FlutterBetterAuth.dioClient;

  final Dio _dio;

  Future<T> get<T>(String url, {required String errorMessage}) => _run(
    () => _dio.get<T>(url).timeout(AppConfig.requestTimeout),
    errorMessage,
  );

  Future<T> post<T>(
    String url, {
    Object? data,
    required String errorMessage,
  }) => _run(
    () => _dio.post<T>(url, data: data).timeout(AppConfig.requestTimeout),
    errorMessage,
  );

  Future<T> patch<T>(
    String url, {
    Object? data,
    required String errorMessage,
  }) => _run(
    () => _dio.patch<T>(url, data: data).timeout(AppConfig.requestTimeout),
    errorMessage,
  );

  Future<void> delete(String url, {required String errorMessage}) async {
    try {
      await _dio.delete<void>(url).timeout(AppConfig.requestTimeout);
    } catch (error) {
      throw _mapError(error, errorMessage);
    }
  }

  Future<T> _run<T>(
    Future<Response<T>> Function() request,
    String fallbackMessage,
  ) async {
    try {
      final response = await request();
      return response.data as T;
    } catch (error) {
      throw _mapError(error, fallbackMessage);
    }
  }

  static AppFailure _mapError(Object error, String fallback) {
    final response = error is DioException ? error.response : null;
    final status = response?.statusCode;
    final data = response?.data;
    final message = data is Map ? data['message'] : null;
    if (status != null &&
        status >= 400 &&
        status < 500 &&
        status != 401 &&
        message is String) {
      return AppFailure(message, statusCode: status);
    }
    return AppFailure(fallback, statusCode: status);
  }
}
