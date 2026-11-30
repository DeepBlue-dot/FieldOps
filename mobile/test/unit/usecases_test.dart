import 'package:fieldops_mobile/core/location/location_service.dart';
import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/clock_in_usecase.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/clock_out_usecase.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/end_break_usecase.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/get_attendance_history_usecase.dart';
import 'package:fieldops_mobile/features/attendance/domain/usecases/start_break_usecase.dart';
import 'package:fieldops_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:fieldops_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:fieldops_mobile/features/auth/domain/usecases/logout_usecase.dart';
import 'package:fieldops_mobile/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../helpers/test_fakes.dart';

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockAuthRepo extends Mock implements AuthRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(AttendanceEventType.clockIn);
  });

  group('Attendance UseCases', () {
    late _MockAttendanceRepo repo;
    late FakeLocationProvider location;
    late FakeBiometricAuthenticator biometrics;

    setUp(() {
      repo = _MockAttendanceRepo();
      location = FakeLocationProvider();
      biometrics = FakeBiometricAuthenticator();
      when(() => repo.ensureContext()).thenAnswer((_) async => makeTestPolicy());
      when(() => repo.recordEvent(
            employeeId: any(named: 'employeeId'),
            type: any(named: 'type'),
            latitude: any(named: 'latitude'),
            longitude: any(named: 'longitude'),
            accuracyM: any(named: 'accuracyM'),
            locationTimestamp: any(named: 'locationTimestamp'),
            locationPlatform: any(named: 'locationPlatform'),
            mockLocationStatus: any(named: 'mockLocationStatus'),
            geofenceOutcome: any(named: 'geofenceOutcome'),
            verificationStatus: any(named: 'verificationStatus'),
            securityReasonCode: any(named: 'securityReasonCode'),
            selfieEvidence: any(named: 'selfieEvidence'),
          )).thenAnswer((inv) async => makeTestEvent(
            type: inv.namedArguments[#type] as AttendanceEventType,
            status: LocalSyncStatus.pending,
          ));
    });

    test('ClockInUseCase succeeds when valid state, biometrics, accuracy, and geofence pass', () async {
      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );
      final steps = <ClockInStep>[];

      final res = await useCase(
        employeeId: 'emp-1',
        currentState: AttendanceSessionState.notStarted,
        onStep: steps.add,
      );

      expect(res.event.eventType, AttendanceEventType.clockIn);
      expect(steps, [
        ClockInStep.checkingBiometrics,
        ClockInStep.acquiringLocation,
        ClockInStep.recording,
      ]);
      expect(biometrics.callCount, 1);
    });

    test('ClockInUseCase rejects invalid state before calling biometrics or GPS', () async {
      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );

      expect(
        () => useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.working,
        ),
        throwsA(isA<AttendanceException>().having((e) => e.code, 'code', 'INVALID_TRANSITION')),
      );
      expect(biometrics.callCount, 0);
    });

    test('ClockInUseCase rejects biometric cancellation', () async {
      biometrics.nextResult = const BiometricAuthResult(
        outcome: BiometricAuthOutcome.cancelled,
      );
      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );

      expect(
        () => useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.notStarted,
        ),
        throwsA(isA<BiometricException>().having((e) => e.code, 'code', 'BIOMETRIC_CANCELLED')),
      );
    });

    test('ClockInUseCase rejects failed location acquisition and poor accuracy', () async {
      location.errorToThrow = const LocationException(
        message: 'Disabled',
        code: 'GPS_DISABLED',
      );
      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );

      await expectLater(
        () => useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.notStarted,
        ),
        throwsA(isA<LocationException>().having((e) => e.code, 'code', 'GPS_DISABLED')),
      );

      location.errorToThrow = null;
      location.nextLocation = LocationResult(
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 80, // policy max is 50
        timestamp: DateTime.utc(2026, 11, 30, 8, 30),
      );

      await expectLater(
        () => useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.notStarted,
        ),
        throwsA(isA<AttendanceException>().having((e) => e.code, 'code', 'MAX_ACCURACY_EXCEEDED')),
      );
    });

    test('ClockInUseCase propagates repository failures', () async {
      when(() => repo.recordEvent(
            employeeId: any(named: 'employeeId'),
            type: any(named: 'type'),
            latitude: any(named: 'latitude'),
            longitude: any(named: 'longitude'),
            accuracyM: any(named: 'accuracyM'),
            locationTimestamp: any(named: 'locationTimestamp'),
            locationPlatform: any(named: 'locationPlatform'),
            mockLocationStatus: any(named: 'mockLocationStatus'),
            geofenceOutcome: any(named: 'geofenceOutcome'),
            verificationStatus: any(named: 'verificationStatus'),
            securityReasonCode: any(named: 'securityReasonCode'),
            selfieEvidence: any(named: 'selfieEvidence'),
          )).thenThrow(const AttendanceException(message: 'DB error', code: 'DB'));

      final useCase = ClockInUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );

      expect(
        () => useCase(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.notStarted,
        ),
        throwsA(isA<AttendanceException>()),
      );
    });

    test('StartBreakUseCase, EndBreakUseCase, ClockOutUseCase, and GetAttendanceHistoryUseCase', () async {
      final startBreak = StartBreakUseCase(repository: repo, locationProvider: location);
      final endBreak = EndBreakUseCase(repository: repo, locationProvider: location);
      final clockOut = ClockOutUseCase(
        repository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
      );
      final getHistory = GetAttendanceHistoryUseCase(repo);

      when(() => repo.getHistory(limit: 10)).thenAnswer((_) async => []);

      expect(
        (await startBreak(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.working,
        )).event.eventType,
        AttendanceEventType.breakStart,
      );
      expect(
        (await endBreak(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.onBreak,
        )).event.eventType,
        AttendanceEventType.breakEnd,
      );
      expect(
        (await clockOut(
          employeeId: 'emp-1',
          currentState: AttendanceSessionState.working,
        )).event.eventType,
        AttendanceEventType.clockOut,
      );
      expect(await getHistory(limit: 10), isEmpty);
    });
  });

  group('Auth UseCases', () {
    test('LoginUseCase trims inputs, RestoreSessionUseCase and LogoutUseCase run cleanup before logout', () async {
      final authRepo = _MockAuthRepo();
      final emp = makeTestEmployee();
      final order = <String>[];

      when(() => authRepo.login(
            organizationCode: 'fieldops-demo',
            employeeId: 'EMP-001',
            password: 'secret',
          )).thenAnswer((_) async => makeTestLoginEntity());
      when(() => authRepo.restoreSession()).thenAnswer((_) async => emp);
      when(() => authRepo.logout()).thenAnswer((_) async {
        order.add('logout');
      });

      final login = LoginUseCase(authRepo);
      final restore = RestoreSessionUseCase(authRepo);
      final logout = LogoutUseCase(
        authRepo,
        onBeforeLogout: (id) async => order.add('cleanup:$id'),
      );

      final res = await login(
        organizationCode: '  fieldops-demo ',
        employeeId: ' EMP-001 ',
        password: 'secret',
      );
      expect(res.employee.id, 'emp-1');
      expect(await restore(), emp);

      await logout(employeeId: 'emp-1');
      expect(order, ['cleanup:emp-1', 'logout']);
    });
  });
}
