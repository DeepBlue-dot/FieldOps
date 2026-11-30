// lib/core/errors/app_error.dart
// Base error classes for the domain layer.

abstract class AppError implements Exception {
  const AppError(this.message);
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

/// Wraps API / network failures.
class NetworkError extends AppError {
  const NetworkError(super.message, {this.statusCode});
  final int? statusCode;
}

/// Auth-related failures (expired token, bad credentials, etc.).
class AuthError extends AppError {
  const AuthError(super.message);
}

/// GPS / location failures.
class LocationError extends AppError {
  const LocationError(super.message);
}

/// Biometrics failures.
class BiometricError extends AppError {
  const BiometricError(super.message);
}

/// Attendance business-rule violations.
class AttendanceError extends AppError {
  const AttendanceError(super.message);
}

/// No internet and no cached data available.
class OfflineError extends AppError {
  const OfflineError(super.message);
}

/// Local database failures.
class StorageError extends AppError {
  const StorageError(super.message);
}
