import 'package:dio/dio.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:milo/core/config/app_config.dart';
import 'package:milo/core/errors/app_failure.dart';

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? FlutterBetterAuth.dioClient;

  final Dio _dio;

  Future<T> get<T>(String url, {required String errorMessage}) =>
      _request(() => _dio.get<T>(url), errorMessage);

  Future<T> post<T>(String url, {Object? data, required String errorMessage}) =>
      _request(() => _dio.post<T>(url, data: data), errorMessage);

  Future<T> patch<T>(
    String url, {
    Object? data,
    required String errorMessage,
  }) => _request(() => _dio.patch<T>(url, data: data), errorMessage);

  Future<void> delete(String url, {required String errorMessage}) =>
      _request(() => _dio.delete<void>(url), errorMessage);

  Future<T> _request<T>(
    Future<Response<T>> Function() request,
    String fallback,
  ) async {
    try {
      return (await request().timeout(AppConfig.requestTimeout)).data as T;
    } catch (error) {
      throw _mapError(error, fallback);
    }
  }

  AppFailure _mapError(Object error, String fallback) {
    if (error is! DioException) return AppFailure(fallback);

    final status = error.response?.statusCode;
    final data = error.response?.data;
    final message = data is Map ? data['message'] : null;

    return AppFailure(
      status != 401 &&
              status != null &&
              status >= 400 &&
              status < 500 &&
              message is String
          ? message
          : fallback,
      statusCode: status,
    );
  }
}
