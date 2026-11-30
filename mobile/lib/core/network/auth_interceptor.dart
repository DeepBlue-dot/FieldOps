import 'dart:async';
import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

typedef TokenRefreshCallback = Future<bool> Function();
typedef LogoutCallback = Future<void> Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.secureStorage,
    required this.onRefreshToken,
    required this.onLogout,
    required this.dio,
    this.getSessionCancelToken,
  });

  final SecureStorageService secureStorage;
  final TokenRefreshCallback onRefreshToken;
  final LogoutCallback onLogout;
  final Dio dio;
  final CancelToken Function()? getSessionCancelToken;

  bool _isRefreshing = false;
  final List<Completer<bool>> _pendingRequests = [];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth endpoints
    if (options.path.contains('/auth/login') ||
        options.path.contains('/auth/refresh')) {
      return handler.next(options);
    }

    if (getSessionCancelToken != null) {
      final sessionToken = getSessionCancelToken!();
      if (sessionToken.isCancelled) {
        return handler.reject(
          DioException.requestCancelled(
            requestOptions: options,
            reason: sessionToken.cancelError?.error ?? 'Session ended',
          ),
        );
      }
      options.cancelToken ??= sessionToken;
    }

    final token = await secureStorage.getAccessToken();
    if (options.cancelToken?.isCancelled == true) {
      return handler.reject(
        DioException.requestCancelled(
          requestOptions: options,
          reason: 'Session ended',
        ),
      );
    }
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (CancelToken.isCancel(err) || err.requestOptions.cancelToken?.isCancelled == true) {
      return handler.next(err);
    }
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Avoid retrying refresh endpoint itself
    if (err.requestOptions.path.contains('/auth/refresh') ||
        err.requestOptions.path.contains('/auth/login')) {
      await onLogout();
      return handler.next(err);
    }

    // Avoid infinite retry loop
    if (err.requestOptions.extra['_retried'] == true) {
      await onLogout();
      return handler.next(err);
    }

    if (_isRefreshing) {
      // Wait for the ongoing refresh
      final completer = Completer<bool>();
      _pendingRequests.add(completer);
      final success = await completer.future;
      if (!success) {
        return handler.next(err);
      }
      return _retryRequest(err, handler);
    }

    _isRefreshing = true;
    final success = await onRefreshToken();
    _isRefreshing = false;

    // Notify waiting requests
    for (final c in _pendingRequests) {
      c.complete(success);
    }
    _pendingRequests.clear();

    if (!success) {
      await onLogout();
      return handler.next(err);
    }

    return _retryRequest(err, handler);
  }

  Future<void> _retryRequest(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final token = await secureStorage.getAccessToken();
      final opts = err.requestOptions;
      opts.extra['_retried'] = true;
      opts.headers['Authorization'] = 'Bearer $token';
      final response = await dio.fetch(opts);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }
}
