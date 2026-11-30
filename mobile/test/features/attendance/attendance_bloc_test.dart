import 'dart:io';
import 'package:fieldops_mobile/core/location/location_service.dart';
import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/core/security/evidence_storage_service.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/core/sync/sync_coordinator.dart';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/auth/domain/entities/employee.dart';
import 'package:fieldops_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../helpers/test_fakes.dart';

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockAuthRepo extends Mock implements AuthRepository {}

AttendanceSessionSummary _summary(
  AttendanceSessionState state, {
  List<AttendanceEventEntity> events = const [],
  int pendingCount = 0,
}) =>
    AttendanceSessionSummary(
      state: state,
      workingDuration: Duration.zero,
      breakDuration: Duration.zero,
      events: events,
      pendingCount: pendingCount,
      rejectedCount: 0,
    );

void main() {
  setUpAll(() {
    registerFallbackValue(AttendanceEventType.clockIn);
  });

  late _MockAttendanceRepo repo;
  late _MockAuthRepo authRepo;
  late FakeLocationProvider location;
  late FakeBiometricAuthenticator biometrics;
  late FakeConnectivityService connectivity;
  late SyncCoordinator syncCoordinator;
  late AuthCubit authCubit;
  late AttendanceBloc bloc;
  late EmployeeEntity empA;

  setUp(() async {
    empA = makeTestEmployee(id: 'emp-1', name: 'Abebe Bikila');
    repo = _MockAttendanceRepo();
    authRepo = _MockAuthRepo();
    location = FakeLocationProvider();
    biometrics = FakeBiometricAuthenticator();
    connectivity = FakeConnectivityService(online: true);

    when(() => authRepo.restoreSession()).thenAnswer((_) async => empA);
    when(() => repo.ensureContext()).thenAnswer((_) async => makeTestPolicy());
    when(() => repo.getCachedPolicy(any())).thenAnswer((_) async => makeTestPolicy());
    when(() => repo.getTodaySession(any(), refreshRemote: any(named: 'refreshRemote')))
        .thenAnswer((_) async => _summary(AttendanceSessionState.notStarted));
    when(() => repo.getSyncSnapshot(any()))
        .thenAnswer((_) async => const SyncSnapshot());
    when(() => repo.getNextScheduledRetryAt(any())).thenAnswer((_) async => null);
    when(() => repo.getHistory(limit: any(named: 'limit')))
        .thenAnswer((_) async => []);
    when(() => repo.syncPendingEvents(any())).thenAnswer(
      (_) async => const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
      ),
    );

    authCubit = AuthCubit(authRepository: authRepo);
    await authCubit.restoreSession();

    syncCoordinator = SyncCoordinator(
      connectivityService: connectivity,
      attendanceRepository: repo,
    );
    syncCoordinator.start(empA.id);

    bloc = AttendanceBloc(
      attendanceRepository: repo,
      locationProvider: location,
      biometricAuthenticator: biometrics,
      authCubit: authCubit,
      syncCoordinator: syncCoordinator,
    );
  });

  tearDown(() async {
    await bloc.close();
    syncCoordinator.dispose();
    await authCubit.close();
  });

  group('AttendanceBloc', () {
    test('1. LoadAttendance emits [AttendanceLoading, AttendanceReady]', () async {
      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceLoading>(),
          isA<AttendanceReady>().having((s) => s.employee.id, 'id', 'emp-1'),
        ]),
      );

      bloc.add(const LoadAttendance());
    });

    test('2 & 12. Successful clock-in emits biometric, location, progress, saved, ready', () async {
      final syncedEvent = makeTestEvent(
        id: 'ev-1',
        type: AttendanceEventType.clockIn,
        status: LocalSyncStatus.synced,
      );
      when(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: AttendanceEventType.clockIn,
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
          )).thenAnswer((_) async => syncedEvent);

      var getTodayCalls = 0;
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async {
        getTodayCalls++;
        return getTodayCalls == 1
            ? _summary(AttendanceSessionState.notStarted)
            : _summary(AttendanceSessionState.working, events: [syncedEvent]);
      });

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceBiometricRequired>(),
          isA<AttendanceLocationChecking>(),
          isA<AttendanceActionInProgress>(),
          isA<AttendanceActionSaved>()
              .having((s) => s.message, 'msg', 'Clocked in successfully!'),
          isA<AttendanceReady>()
              .having((s) => s.session.state, 'state', AttendanceSessionState.working),
        ]),
      );

      bloc.add(const ClockInRequested());
    });

    test('3, 4, 5. Start break, end break, and clock-out transition cleanly', () async {
      when(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: any(named: 'type'),
            latitude: any(named: 'latitude'),
            longitude: any(named: 'longitude'),
            accuracyM: any(named: 'accuracyM'),
          )).thenAnswer((inv) async => makeTestEvent(
            type: inv.namedArguments[#type] as AttendanceEventType,
            status: LocalSyncStatus.synced,
          ));

      // Start break (from working)
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async => _summary(AttendanceSessionState.working));
      bloc.add(const BreakStartRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceActionSaved>()),
      );

      // End break (from onBreak)
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async => _summary(AttendanceSessionState.onBreak));
      bloc.add(const BreakEndRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceActionSaved>()),
      );

      // Clock out (from working, requires biometrics)
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async => _summary(AttendanceSessionState.working));
      bloc.add(const ClockOutRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceBiometricRequired>(),
          isA<AttendanceActionInProgress>(),
          isA<AttendanceActionSaved>(),
          isA<AttendanceReady>(),
        ]),
      );
    });

    test('6. Invalid attendance transition emits AttendanceFailure(INVALID_TRANSITION)', () async {
      // Session is notStarted -> ClockOut is invalid
      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceFailure>().having((f) => f.code, 'code', 'INVALID_TRANSITION'),
          isA<AttendanceReady>(),
        ]),
      );
      bloc.add(const ClockOutRequested());
    });

    test('7, 8, 9. Location permission denied, GPS disabled, and timeout emit failures', () async {
      for (final err in const [
        LocationException(message: 'Denied', code: 'PERMISSION_DENIED'),
        LocationException(message: 'Disabled', code: 'GPS_DISABLED'),
        LocationException(message: 'Timeout', code: 'ACQUISITION_FAILED'),
      ]) {
        location.errorToThrow = err;
        expectLater(
          bloc.stream,
          emitsInOrder([
            isA<AttendanceBiometricRequired>(),
            isA<AttendanceLocationChecking>(),
            isA<AttendanceFailure>().having((f) => f.code, 'code', err.code),
            isA<AttendanceReady>(),
          ]),
        );
        bloc.add(const ClockInRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });

    test('10. Geofence rejection emits AttendanceFailure(GEOFENCE_REJECTED)', () async {
      location.nextLocation = LocationResult(
        latitude: 9.01, // > 1km away from 9.0, 38.75
        longitude: 38.75,
        accuracyM: 10,
        timestamp: DateTime.utc(2026, 11, 30, 8, 30),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceBiometricRequired>(),
          isA<AttendanceLocationChecking>(),
          isA<AttendanceFailure>().having((f) => f.code, 'code', 'GEOFENCE_REJECTED'),
          isA<AttendanceReady>(),
        ]),
      );
      bloc.add(const ClockInRequested());
    });

    test('11. Uncertain geofence result is allowed to record clock-in', () async {
      // ~140m away with 25m accuracy, radius 150m -> UNCERTAIN
      location.nextLocation = LocationResult(
        latitude: 9.00125,
        longitude: 38.75,
        accuracyM: 25,
        timestamp: DateTime.now().toUtc(),
      );
      final ev = makeTestEvent(status: LocalSyncStatus.synced);
      when(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: AttendanceEventType.clockIn,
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
          )).thenAnswer((_) async => ev);

      var calls = 0;
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async {
        calls++;
        return calls == 1
            ? _summary(AttendanceSessionState.notStarted)
            : _summary(AttendanceSessionState.working, events: [ev]);
      });

      expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceActionSaved>()),
      );
      bloc.add(const ClockInRequested());
    });

    test('13, 14, 15. Biometric cancellation, unavailable hardware, and operational error fail explicitly', () async {
      for (final pair in const [
        (BiometricAuthOutcome.cancelled, 'BIOMETRIC_CANCELLED'),
        (BiometricAuthOutcome.unavailable, 'BIOMETRIC_UNAVAILABLE'),
        (BiometricAuthOutcome.error, 'BIOMETRIC_ERROR'),
      ]) {
        biometrics.nextResult = BiometricAuthResult(
          outcome: pair.$1,
          message: 'Bio issue',
        );
        expectLater(
          bloc.stream,
          emitsInOrder([
            isA<AttendanceBiometricRequired>(),
            isA<AttendanceFailure>().having((f) => f.code, 'code', pair.$2),
            isA<AttendanceReady>(),
          ]),
        );
        bloc.add(const ClockInRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });

    test('16. Offline attendance recording saves locally and shows queued message', () async {
      final pendingEvent = makeTestEvent(status: LocalSyncStatus.pending);
      when(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: AttendanceEventType.clockIn,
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
          )).thenAnswer((_) async => pendingEvent);

      var calls = 0;
      when(() => repo.getTodaySession('emp-1', refreshRemote: any(named: 'refreshRemote')))
          .thenAnswer((_) async {
        calls++;
        return calls == 1
            ? _summary(AttendanceSessionState.notStarted)
            : _summary(
                AttendanceSessionState.working,
                events: [pendingEvent],
                pendingCount: 1,
              );
      });

      expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceActionSaved>()
              .having((s) => s.message, 'msg', contains('saved locally')),
        ),
      );
      bloc.add(const ClockInRequested());
    });

    test('17 & 18. Synchronization success and failure emit appropriate states', () async {
      when(() => repo.syncPendingEvents('emp-1')).thenAnswer(
        (_) async => const SyncBatchResult(
          submitted: 2,
          accepted: 2,
          duplicate: 0,
          rejected: 0,
        ),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceActionInProgress>(),
          isA<AttendanceActionSaved>()
              .having((s) => s.message, 'msg', contains('2 synced')),
          isA<AttendanceReady>(),
        ]),
      );
      bloc.add(const AttendanceSyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      when(() => repo.syncPendingEvents('emp-1')).thenThrow(
        const ApiException(message: 'Sync broken', code: 'BAD_SYNC'),
      );
      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AttendanceActionInProgress>(),
          isA<AttendanceFailure>().having((f) => f.code, 'code', 'BAD_SYNC'),
          isA<AttendanceReady>(),
        ]),
      );
      bloc.add(const AttendanceSyncRequested());
    });

    test('19 & 20. Retry-exhausted snapshot and manual retry reset & sync', () async {
      const exhaustedSnap = SyncSnapshot(
        state: SyncStateKind.requiresAttention,
        retryExhaustedCount: 1,
        lastError: 'TIMEOUT',
      );
      when(() => repo.getSyncSnapshot('emp-1')).thenAnswer((_) async => exhaustedSnap);
      when(() => repo.resetExhaustedEventsForRetry('emp-1'))
          .thenAnswer((_) async => 1);
      when(() => repo.syncPendingEvents('emp-1')).thenAnswer(
        (_) async => const SyncBatchResult(
          submitted: 1,
          accepted: 1,
          duplicate: 0,
          rejected: 0,
        ),
      );

      bloc.add(const LoadAttendance());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((bloc.state as AttendanceReady).syncSnapshot?.retryExhaustedCount, 1);

      expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceActionSaved>().having((s) => s.message, 'msg', contains('1 synced')),
        ),
      );
      bloc.add(const AttendanceRetryExhaustedRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(() => repo.resetExhaustedEventsForRetry('emp-1')).called(1);
    });

    test('21 & 22. AttendanceSessionCleared resets state and LoadAttendance switches employee', () async {
      bloc.add(const LoadAttendance());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<AttendanceReady>());

      bloc.add(const AttendanceSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<AttendanceInitial>());

      // Login as Employee B
      when(() => authRepo.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => makeTestLoginEntity(empId: 'emp-2'));
      await authCubit.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-002',
        password: 'Password123!',
      );
      syncCoordinator.start('emp-2');

      bloc.add(const LoadAttendance());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        (bloc.state as AttendanceReady).employee.id,
        equals('emp-2'),
      );
    });

    test('23. requireSelfie policy emits AttendanceSelfieRequired and supports confirm & cancel', () async {
      final policyWithSelfie = BranchPolicyEntity(
        policyVersionId: 'pol-selfie',
        branchId: 'br-1',
        branchName: 'Bole Branch',
        latitude: 9.0,
        longitude: 38.75,
        geofenceRadiusMeters: 150,
        maxGpsAccuracyMeters: 50,
        policyHash: 'hash-s',
        expiresAt: DateTime.utc(2099, 1, 1),
        requireSelfie: true,
      );
      when(() => repo.ensureContext()).thenAnswer((_) async => policyWithSelfie);

      expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceSelfieRequired>()),
      );
      bloc.add(const ClockInRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Cancel selfie -> no event recorded
      bloc.add(const ClockInSelfieCancelled());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verifyNever(() => repo.recordEvent(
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
          ));

      // Confirm selfie -> event recorded with attached evidence
      final syncedEvent = makeTestEvent(status: LocalSyncStatus.synced);
      when(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: AttendanceEventType.clockIn,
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
          )).thenAnswer((_) async => syncedEvent);

      bloc.add(const ClockInRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(ClockInSelfieConfirmed(SelfieEvidenceAttachment(
        localFilePath: '/private/selfie.enc',
        mimeType: 'image/jpeg',
        byteLength: 1024,
        sha256Hex: 'abc123',
        capturedAt: DateTime.now().toUtc(),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      verify(() => repo.recordEvent(
            employeeId: 'emp-1',
            type: AttendanceEventType.clockIn,
            latitude: any(named: 'latitude'),
            longitude: any(named: 'longitude'),
            accuracyM: any(named: 'accuracyM'),
            locationTimestamp: any(named: 'locationTimestamp'),
            locationPlatform: any(named: 'locationPlatform'),
            mockLocationStatus: any(named: 'mockLocationStatus'),
            geofenceOutcome: any(named: 'geofenceOutcome'),
            verificationStatus: any(named: 'verificationStatus'),
            securityReasonCode: any(named: 'securityReasonCode'),
            selfieEvidence: any(named: 'selfieEvidence', that: isNotNull),
          )).called(1);
    });

    test('24. Mid-camera logout deletes orphaned encrypted evidence without recording event', () async {
      final tmpDir = await Directory.systemTemp.createTemp('fieldops_orphan_');
      final orphanFile = File('${tmpDir.path}/orphan.enc');
      await orphanFile.writeAsBytes([1, 2, 3, 4]);

      final evidenceStorage = EvidenceStorageService(
        secureStorage: SecureStorageService(InMemorySecureStorage()),
        baseDirectoryProvider: () async => tmpDir,
      );
      final blocWithStorage = AttendanceBloc(
        attendanceRepository: repo,
        locationProvider: location,
        biometricAuthenticator: biometrics,
        authCubit: authCubit,
        syncCoordinator: syncCoordinator,
        evidenceStorage: evidenceStorage,
      );

      final policyWithSelfie = BranchPolicyEntity(
        policyVersionId: 'pol-selfie',
        branchId: 'br-1',
        branchName: 'Bole Branch',
        latitude: 9.0,
        longitude: 38.75,
        geofenceRadiusMeters: 150,
        maxGpsAccuracyMeters: 50,
        policyHash: 'hash-s',
        expiresAt: DateTime.utc(2099, 1, 1),
        requireSelfie: true,
      );
      when(() => repo.ensureContext()).thenAnswer((_) async => policyWithSelfie);

      blocWithStorage.add(const ClockInRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Simulate logout occurring before selfie confirmation arrives
      blocWithStorage.add(const AttendanceSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      blocWithStorage.add(ClockInSelfieConfirmed(SelfieEvidenceAttachment(
        localFilePath: orphanFile.path,
        mimeType: 'image/jpeg',
        byteLength: 4,
        sha256Hex: 'deadbeef',
        capturedAt: DateTime.now().toUtc(),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(await orphanFile.exists(), isFalse);
      verifyNever(() => repo.recordEvent(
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
          ));

      await blocWithStorage.close();
      await tmpDir.delete(recursive: true);
    });
  });
}
