import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/clock_in_usecase.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_fakes.dart';

class _MockLocalAuth extends Mock implements LocalAuthentication {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthenticationOptions());
  });

  late _MockLocalAuth localAuth;

  setUp(() {
    localAuth = _MockLocalAuth();
  });

  group('Phase I — BiometricAuthenticator hardening', () {
    test('13. Hardware available returns true from isAvailable', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      expect(await authenticator.isAvailable(), isTrue);
    });

    test('14. No hardware returns unavailable without silent bypass', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => false);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => false);

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      expect(await authenticator.isAvailable(), isFalse);

      final result = await authenticator.authenticate('Verify identity');
      expect(result.outcome, BiometricAuthOutcome.unavailable);

      await expectLater(
        () => requireBiometricVerification(authenticator, 'Verify identity'),
        throwsA(isA<BiometricException>()
            .having((e) => e.code, 'code', 'BIOMETRIC_UNAVAILABLE')),
      );
    });

    test('15. No enrolled biometrics returns notEnrolled when biometricOnly', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => localAuth.getAvailableBiometrics())
          .thenAnswer((_) async => const []);

      final authenticator = LocalAuthBiometricAuthenticator(
        localAuth,
        policy: const BiometricAuthPolicy(allowDeviceCredentialFallback: false),
      );
      final result = await authenticator.authenticate('Verify identity');
      expect(result.outcome, BiometricAuthOutcome.notEnrolled);

      await expectLater(
        () => requireBiometricVerification(authenticator, 'Verify identity'),
        throwsA(isA<BiometricException>()
            .having((e) => e.code, 'code', 'BIOMETRIC_NOT_ENROLLED')),
      );
    });

    test('16. Successful authentication returns authenticated', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => localAuth.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);
      when(() => localAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => true);

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      final result = await authenticator.authenticate('Clock in');
      expect(result.outcome, BiometricAuthOutcome.authenticated);
      expect(result.isAuthenticated, isTrue);

      await requireBiometricVerification(authenticator, 'Clock in');
    });

    test('17. User cancellation returns cancelled and does not create attendance event', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => localAuth.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);
      when(() => localAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => false);

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      final repo = _MockAttendanceRepo();
      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: FakeLocationProvider(),
        biometricAuthenticator: authenticator,
      );

      await expectLater(
        useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.notStarted,
        ),
        throwsA(isA<BiometricException>()
            .having((e) => e.code, 'code', 'BIOMETRIC_CANCELLED')),
      );

      verifyZeroInteractions(repo);
    });

    test('18. Temporary & permanent lockout codes are mapped explicitly', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => localAuth.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);
      when(() => localAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          )).thenThrow(PlatformException(code: auth_error.lockedOut));

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      final temp = await authenticator.authenticate('Clock in');
      expect(temp.outcome, BiometricAuthOutcome.lockedOut);
      await expectLater(
        () => requireBiometricVerification(authenticator, 'Clock in'),
        throwsA(isA<BiometricException>()
            .having((e) => e.code, 'code', 'BIOMETRIC_LOCKED_OUT')),
      );

      when(() => localAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          )).thenThrow(PlatformException(code: auth_error.permanentlyLockedOut));

      final perm = await authenticator.authenticate('Clock in');
      expect(perm.outcome, BiometricAuthOutcome.permanentlyLockedOut);
      await expectLater(
        () => requireBiometricVerification(authenticator, 'Clock in'),
        throwsA(isA<BiometricException>()
            .having((e) => e.code, 'code', 'BIOMETRIC_PERMANENTLY_LOCKED_OUT')),
      );
    });

    test('19. Platform error returns BiometricAuthOutcome.error with message', () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => localAuth.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);
      when(() => localAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          )).thenThrow(PlatformException(code: 'SENSOR_BUSY', message: 'Busy'));

      final authenticator = LocalAuthBiometricAuthenticator(localAuth);
      final result = await authenticator.authenticate('Clock in');
      expect(result.outcome, BiometricAuthOutcome.error);
      expect(result.errorCode, 'SENSOR_BUSY');
      expect(result.message, 'Busy');
    });

    test('20. No silent verification bypass on error/failed/unavailable outcomes', () async {
      final fake = FakeBiometricAuthenticator();
      for (final outcome in [
        BiometricAuthOutcome.cancelled,
        BiometricAuthOutcome.failed,
        BiometricAuthOutcome.notEnrolled,
        BiometricAuthOutcome.lockedOut,
        BiometricAuthOutcome.permanentlyLockedOut,
        BiometricAuthOutcome.unavailable,
        BiometricAuthOutcome.error,
      ]) {
        fake.nextResult = BiometricAuthResult(outcome: outcome);
        await expectLater(
          requireBiometricVerification(fake, 'Verify'),
          throwsA(isA<BiometricException>()),
        );
      }
    });
  });
}
