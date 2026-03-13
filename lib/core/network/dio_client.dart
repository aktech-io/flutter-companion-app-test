import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import 'api_response.dart';
import 'auth_interceptor.dart';

class DioClient {
  static DioClient? _instance;
  late final Dio _dio;

  DioClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(AuthInterceptor(_dio));
  }

  static DioClient get instance => _instance ??= DioClient._();

  Dio get dio => _dio;

  /// Makes a request and unwraps the ApiResponse envelope.
  /// Returns the `data` field from `{ success: true, data: ... }`.
  Future<T> request<T>(
    String path, {
    String method = 'GET',
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          extra: {'auth': auth},
        ),
      );

      final json = response.data as Map<String, dynamic>;
      if (json['success'] != true) {
        final error = json['error'] as Map<String, dynamic>? ?? {};
        throw ApiRequestException(
          code: error['code'] as String? ?? 'UNKNOWN',
          message: error['message'] as String? ?? 'Unknown error',
          status: response.statusCode ?? 500,
          details: error['details'],
        );
      }

      final responseData = json['data'];
      if (fromJson != null) {
        return fromJson(responseData);
      }
      return responseData as T;
    } on DioException catch (e) {
      if (e.response?.data is Map<String, dynamic>) {
        final json = e.response!.data as Map<String, dynamic>;
        if (json['success'] == false && json['error'] != null) {
          final error = json['error'] as Map<String, dynamic>;
          throw ApiRequestException(
            code: error['code'] as String? ?? 'UNKNOWN',
            message: error['message'] as String? ?? 'Request failed',
            status: e.response?.statusCode ?? 500,
            details: error['details'],
          );
        }
      }
      throw ApiRequestException(
        code: 'NETWORK_ERROR',
        message: e.message ?? 'Network error',
        status: e.response?.statusCode ?? 0,
      );
    }
  }

  /// Makes a paginated request and returns ApiSuccess with data + meta.
  Future<ApiSuccess<T>> requestPaginated<T>(
    String path, {
    String method = 'GET',
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          extra: {'auth': auth},
        ),
      );

      final json = response.data as Map<String, dynamic>;
      if (json['success'] != true) {
        final error = json['error'] as Map<String, dynamic>? ?? {};
        throw ApiRequestException(
          code: error['code'] as String? ?? 'UNKNOWN',
          message: error['message'] as String? ?? 'Unknown error',
          status: response.statusCode ?? 500,
          details: error['details'],
        );
      }

      return ApiSuccess(
        data: fromJson(json['data']),
        meta: json['meta'] != null
            ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
            : null,
      );
    } on DioException catch (e) {
      if (e.response?.data is Map<String, dynamic>) {
        final json = e.response!.data as Map<String, dynamic>;
        if (json['success'] == false && json['error'] != null) {
          final error = json['error'] as Map<String, dynamic>;
          throw ApiRequestException(
            code: error['code'] as String? ?? 'UNKNOWN',
            message: error['message'] as String? ?? 'Request failed',
            status: e.response?.statusCode ?? 500,
            details: error['details'],
          );
        }
      }
      throw ApiRequestException(
        code: 'NETWORK_ERROR',
        message: e.message ?? 'Network error',
        status: e.response?.statusCode ?? 0,
      );
    }
  }
}
