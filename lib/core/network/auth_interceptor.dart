import 'dart:async';
import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import '../constants/api_endpoints.dart';


class AuthInterceptor extends Interceptor {
  final Dio _dio;
  Completer<bool>? _refreshCompleter;

  AuthInterceptor(this._dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for unauthenticated endpoints
    if (options.extra['auth'] == false) {
      return handler.next(options);
    }

    final token = await SecureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 ||
        err.requestOptions.extra['auth'] == false) {
      return handler.next(err);
    }

    // Attempt token refresh with mutex
    final refreshed = await _refreshWithMutex();
    if (!refreshed) {
      await SecureStorage.clearTokens();
      return handler.next(err);
    }

    // Retry the original request with new token
    final token = await SecureStorage.getAccessToken();
    final opts = err.requestOptions;
    opts.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await _dio.fetch(opts);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refreshWithMutex() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();
    try {
      final result = await _tryRefresh();
      _refreshCompleter!.complete(result);
      return result;
    } catch (_) {
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await SecureStorage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await _dio.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
        options: Options(extra: {'auth': false}),
      );

      final json = response.data as Map<String, dynamic>;
      if (json['success'] == true && json['data'] != null) {
        final data = json['data'] as Map<String, dynamic>;
        await SecureStorage.setTokens(
          data['access_token'] as String,
          data['refresh_token'] as String,
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
