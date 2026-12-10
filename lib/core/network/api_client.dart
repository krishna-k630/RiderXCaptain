import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/exceptions.dart';

/// Thin Dio wrapper. Production endpoints are wired when [AppConfig.apiBaseUrl]
/// is provided. Phase 1 uses mock repositories and does not call a live API.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.hasApiBaseUrl ? AppConfig.apiBaseUrl : '',
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 20),
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Dio get dio => _dio;

  void setAuthToken(String? token) {
    if (token == null || token.isEmpty) {
      _dio.options.headers.remove('Authorization');
      return;
    }
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(() => _dio.get<T>(path, queryParameters: queryParameters));
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(
      () => _dio.post<T>(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<Response<T>> _guard<T>(Future<Response<T>> Function() request) async {
    if (!AppConfig.hasApiBaseUrl) {
      throw const ServerException(
        'API base URL is not configured. Demo mode uses local mock services.',
      );
    }
    try {
      return await request();
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw NetworkException(e.message ?? 'Network error');
      }
      throw ServerException(
        e.response?.data?.toString() ?? e.message ?? 'Server error',
      );
    }
  }
}
