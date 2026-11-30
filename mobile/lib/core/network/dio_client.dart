import 'dart:io';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../config/environment.dart';
import 'api_exceptions.dart';

class DioClient {
  DioClient() : _dio = Dio() {
    _dio.options = BaseOptions(
      baseUrl: Environment.isDevelopment ? AppConfig.devBaseUrl : AppConfig.prodBaseUrl,
      connectTimeout: const Duration(milliseconds: AppConfig.connectTimeoutMs),
      receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeoutMs),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    );
  }

  final Dio _dio;
  Dio get dio => _dio;

  CancelToken _sessionCancelToken = CancelToken();
  CancelToken get sessionCancelToken => _sessionCancelToken;

  /// Cancels all in-flight non-login requests for the ending session and
  /// rotates a fresh [CancelToken] for the next session.
  void cancelActiveRequests([String reason = 'Session ended']) {
    if (!_sessionCancelToken.isCancelled) {
      _sessionCancelToken.cancel(reason);
    }
    _sessionCancelToken = CancelToken();
  }

  void addInterceptor(Interceptor interceptor) => _dio.interceptors.add(interceptor);

  void clearInterceptors() => _dio.interceptors.clear();
}

ApiException mapDioError(DioException e) {
  if (CancelToken.isCancel(e)) {
    return const ApiException(
      message: 'Request cancelled.',
      code: 'CANCELLED',
      isCancelled: true,
    );
  }

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const ApiException(
        message: 'Request timed out. Check your connection.',
        code: 'TIMEOUT',
        isRetryable: true,
      );
    case DioExceptionType.connectionError:
      return const NetworkException(
        message: 'No internet connection.',
        code: 'NO_CONNECTION',
      );
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final retryAfter = _parseRetryAfter(
        e.response?.headers.value('retry-after'),
      );
      final data = e.response?.data is Map<String, dynamic>
          ? e.response?.data as Map<String, dynamic>
          : null;
      final error = data?['error'] as Map<String, dynamic>?;
      final code = error?['code'] as String? ?? 'UNKNOWN';
      final message = error?['message'] as String? ?? e.message ?? 'Unknown error';

      if (statusCode == 401) {
        return UnauthorizedException(message: message, code: code);
      }
      if (statusCode == 408) {
        return ApiException(
          message: message,
          statusCode: 408,
          code: code == 'UNKNOWN' ? 'REQUEST_TIMEOUT' : code,
          retryAfter: retryAfter,
          isRetryable: true,
        );
      }
      if (statusCode == 429) {
        return RateLimitException(
          message: message,
          code: code == 'UNKNOWN' ? 'RATE_LIMITED' : code,
          retryAfter: retryAfter,
        );
      }
      if (statusCode == 404) {
        return NotFoundException(message: message);
      }
      if (statusCode != null && statusCode >= 500) {
        return ServerException(
          message: message,
          statusCode: statusCode,
          code: code == 'UNKNOWN' ? 'SERVER_ERROR' : code,
          retryAfter: retryAfter,
        );
      }
      return ApiException(
        message: message,
        statusCode: statusCode,
        code: code,
        isRetryable: false,
      );
    default:
      final isSocket = e.error is SocketException || e.error is HttpException;
      return ApiException(
        message: e.message ?? 'Unknown network error',
        code: isSocket ? 'NETWORK_ERROR' : 'UNKNOWN',
        isRetryable: isSocket,
      );
  }
}

Duration? _parseRetryAfter(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final trimmed = raw.trim();
  final seconds = int.tryParse(trimmed);
  if (seconds != null) {
    return seconds > 0 ? Duration(seconds: seconds) : null;
  }
  try {
    final target = HttpDate.parse(trimmed).toUtc();
    final diff = target.difference(DateTime.now().toUtc());
    return diff > Duration.zero ? diff : null;
  } catch (_) {
    return null;
  }
}
