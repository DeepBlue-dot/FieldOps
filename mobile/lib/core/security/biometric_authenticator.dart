import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import '../network/api_exceptions.dart';

/// Explicit local device-verification outcome.
///
/// Note: `local_auth` verifies local device presence/unlock (biometric or
/// permitted device credential) and does NOT identify a specific employee account.
enum BiometricAuthOutcome {
  authenticated,
  cancelled,
  failed,
  unavailable,
  notEnrolled,
  lockedOut,
  permanentlyLockedOut,
  error,
}

class BiometricAuthPolicy {
  const BiometricAuthPolicy({
    this.allowDeviceCredentialFallback = true,
    this.allowBypassWhenUnavailable = false,
  });

  final bool allowDeviceCredentialFallback;
  final bool allowBypassWhenUnavailable;
}

class BiometricAuthResult {
  const BiometricAuthResult({
    required this.outcome,
    this.message,
    this.errorCode,
  });

  final BiometricAuthOutcome outcome;
  final String? message;
  final String? errorCode;

  bool get isAuthenticated => outcome == BiometricAuthOutcome.authenticated;
}

/// Domain abstraction over local biometric / device credential authentication.
abstract interface class BiometricAuthenticator {
  Future<bool> isAvailable();
  Future<BiometricAuthResult> authenticate(String reason);
}

/// Production [BiometricAuthenticator] delegating to `local_auth`.
class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator(
    this._localAuth, {
    this.policy = const BiometricAuthPolicy(),
  });

  final LocalAuthentication _localAuth;
  final BiometricAuthPolicy policy;

  @override
  Future<bool> isAvailable() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!policy.allowDeviceCredentialFallback) {
        if (!canCheck) return false;
        final enrolled = await _localAuth.getAvailableBiometrics();
        return enrolled.isNotEmpty;
      }
      return supported || canCheck;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<BiometricAuthResult> authenticate(String reason) async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      final enrolled = canCheck
          ? await _localAuth.getAvailableBiometrics()
          : const <BiometricType>[];

      if (!supported && !canCheck) {
        return const BiometricAuthResult(
          outcome: BiometricAuthOutcome.unavailable,
          errorCode: 'NO_HARDWARE',
          message:
              'Biometric or device lock hardware is unavailable on this device.',
        );
      }

      if (!policy.allowDeviceCredentialFallback && !canCheck) {
        return const BiometricAuthResult(
          outcome: BiometricAuthOutcome.unavailable,
          errorCode: 'BIOMETRIC_HARDWARE_UNAVAILABLE',
          message:
              'Biometric hardware is unavailable and device-credential fallback is disabled by policy.',
        );
      }

      if (canCheck && enrolled.isEmpty && !policy.allowDeviceCredentialFallback) {
        return const BiometricAuthResult(
          outcome: BiometricAuthOutcome.notEnrolled,
          errorCode: auth_error.notEnrolled,
          message:
              'No biometrics are enrolled on this device. Enroll biometrics in device settings to continue.',
        );
      }

      if (!supported && enrolled.isEmpty) {
        return const BiometricAuthResult(
          outcome: BiometricAuthOutcome.notEnrolled,
          errorCode: auth_error.notEnrolled,
          message:
              'No biometrics or device credentials are set up on this device.',
        );
      }

      final ok = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: !policy.allowDeviceCredentialFallback,
          stickyAuth: true,
        ),
      );
      if (!ok) {
        return const BiometricAuthResult(
          outcome: BiometricAuthOutcome.cancelled,
          errorCode: 'CANCELLED',
          message: 'Verification was cancelled or did not complete.',
        );
      }
      return const BiometricAuthResult(
        outcome: BiometricAuthOutcome.authenticated,
      );
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return BiometricAuthResult(
        outcome: BiometricAuthOutcome.error,
        errorCode: 'UNEXPECTED_ERROR',
        message: 'Biometric authentication error: $e',
      );
    }
  }

  BiometricAuthResult _mapPlatformException(PlatformException e) {
    switch (e.code) {
      case auth_error.notEnrolled:
      case auth_error.passcodeNotSet:
        return BiometricAuthResult(
          outcome: BiometricAuthOutcome.notEnrolled,
          errorCode: e.code,
          message: e.message ??
              'No biometrics or device screen lock are enrolled on this device.',
        );
      case auth_error.notAvailable:
      case auth_error.otherOperatingSystem:
      case auth_error.biometricOnlyNotSupported:
        return BiometricAuthResult(
          outcome: BiometricAuthOutcome.unavailable,
          errorCode: e.code,
          message: e.message ??
              'Biometric authentication hardware is unavailable.',
        );
      case auth_error.lockedOut:
        return BiometricAuthResult(
          outcome: BiometricAuthOutcome.lockedOut,
          errorCode: e.code,
          message: e.message ??
              'Biometric authentication is temporarily locked due to too many failed attempts. Wait and try again.',
        );
      case auth_error.permanentlyLockedOut:
        return BiometricAuthResult(
          outcome: BiometricAuthOutcome.permanentlyLockedOut,
          errorCode: e.code,
          message: e.message ??
              'Biometrics are permanently locked out. Unlock with your device passcode in system settings before trying again.',
        );
      default:
        return BiometricAuthResult(
          outcome: BiometricAuthOutcome.error,
          errorCode: e.code,
          message: e.message ?? 'Biometric authentication failed (${e.code}).',
        );
    }
  }
}

/// Enforces biometric verification and throws [BiometricException] unless
/// authenticated (or hardware is unavailable AND explicitly permitted by policy).
Future<void> requireBiometricVerification(
  BiometricAuthenticator authenticator,
  String reason, {
  BiometricAuthPolicy policy = const BiometricAuthPolicy(),
}) async {
  final result = await authenticator.authenticate(reason);
  switch (result.outcome) {
    case BiometricAuthOutcome.authenticated:
      return;
    case BiometricAuthOutcome.cancelled:
      throw BiometricException(
        message: result.message ?? 'Authentication was cancelled.',
        code: 'BIOMETRIC_CANCELLED',
      );
    case BiometricAuthOutcome.failed:
      throw BiometricException(
        message: result.message ?? 'Biometric authentication failed.',
        code: 'BIOMETRIC_FAILED',
      );
    case BiometricAuthOutcome.notEnrolled:
      throw BiometricException(
        message: result.message ??
            'No biometrics are enrolled on this device. Please enroll in settings.',
        code: 'BIOMETRIC_NOT_ENROLLED',
      );
    case BiometricAuthOutcome.lockedOut:
      throw BiometricException(
        message: result.message ??
            'Biometric authentication is temporarily locked out.',
        code: 'BIOMETRIC_LOCKED_OUT',
      );
    case BiometricAuthOutcome.permanentlyLockedOut:
      throw BiometricException(
        message: result.message ??
            'Biometrics are permanently locked out. Unlock your device first.',
        code: 'BIOMETRIC_PERMANENTLY_LOCKED_OUT',
      );
    case BiometricAuthOutcome.unavailable:
      if (policy.allowBypassWhenUnavailable) {
        return;
      }
      throw BiometricException(
        message: result.message ??
            'Biometric authentication is unavailable on this device.',
        code: 'BIOMETRIC_UNAVAILABLE',
      );
    case BiometricAuthOutcome.error:
      throw BiometricException(
        message: result.message ?? 'Biometric authentication failed.',
        code: 'BIOMETRIC_ERROR',
      );
  }
}
