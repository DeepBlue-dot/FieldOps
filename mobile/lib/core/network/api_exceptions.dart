// API error types
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.retryAfter,
    this.isRetryable = false,
    this.isCancelled = false,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Duration? retryAfter;
  final bool isRetryable;
  final bool isCancelled;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

class NetworkException extends ApiException {
  const NetworkException({required super.message, super.code = 'NETWORK_ERROR'})
      : super(isRetryable: true);

  @override
  String toString() => 'NetworkException: $message';
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException({required super.message, super.code})
      : super(statusCode: 401, isRetryable: false);
}

class RateLimitException extends ApiException {
  const RateLimitException({
    required super.message,
    super.code = 'RATE_LIMITED',
    super.retryAfter,
  }) : super(statusCode: 429, isRetryable: true);
}

class NotFoundException extends ApiException {
  const NotFoundException({required super.message})
      : super(statusCode: 404, isRetryable: false);
}

class ServerException extends ApiException {
  const ServerException({
    required super.message,
    super.statusCode = 500,
    super.code = 'SERVER_ERROR',
    super.retryAfter,
  }) : super(isRetryable: true);
}

class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'OfflineException: Device is offline';
}

class LocationException implements Exception {
  const LocationException({required this.message, this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'LocationException($code): $message';
}

class BiometricException implements Exception {
  const BiometricException({required this.message, this.code = 'BIOMETRIC_FAILED'});
  final String message;
  final String code;

  @override
  String toString() => 'BiometricException($code): $message';
}

class AttendanceException implements Exception {
  const AttendanceException({required this.message, this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'AttendanceException($code): $message';
}
