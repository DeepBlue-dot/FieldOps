import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:fieldops_mobile/core/connectivity/connectivity_service.dart';
import 'package:fieldops_mobile/core/database/app_database.dart';
import 'package:fieldops_mobile/core/location/location_provider.dart';
import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/network/dio_client.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/core/sync/retry_policy.dart';
import 'package:fieldops_mobile/core/sync/sync_coordinator.dart';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'package:fieldops_mobile/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fieldops_mobile/features/auth/data/models/auth_models.dart';
import 'package:fieldops_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _InMemorySecureStorage extends Mock implements FlutterSecureStorage {
  final Map<String, String> store = {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      store.remove(key);
    } else {
      store[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      store[key];

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    store.remove(key);
  }
}

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService({this.online = true});
  bool online;
  final _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  Future<bool> get isConnected async => online;

  void emitOnline(bool value) {
    online = value;
    _controller.add(value);
  }
}

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockAttendanceRemoteDataSource extends Mock
    implements AttendanceRemoteDataSource {}

class _MockLocationProvider extends Mock implements LocationProvider {}

class _MockBiometricAuthenticator extends Mock implements BiometricAuthenticator {}

String _fakeJwt(String jti) {
  final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
  final payload = base64Url.encode(utf8.encode('{"jti":"$jti"}'));
  return '$header.$payload.sig';
}

LoginResponseModel _makeLoginResponse(String empId, String orgId, String token) =>
    LoginResponseModel(
      accessToken: token,
      refreshToken: 'ref-$empId',
      expiresIn: 900,
      employee: EmployeeModel(
        id: empId,
        employeeNumber: 'NUM-$empId',
        fullName: 'User $empId',
        status: 'ACTIVE',
        organization: {
          'id': orgId,
          'code': 'org-$orgId',
          'name': 'Org $orgId',
          'timezone': 'UTC',
        },
        branch: {'id': 'br-1', 'code': 'BR-1', 'name': 'Branch 1'},
        workSchedule: {'id': 'sched-1', 'name': 'Standard'},
      ),
    );

Map<String, dynamic> _makeContextResponse(String empId, String orgId, String jti) => {
      'employee': {'id': empId, 'organizationId': orgId},
      'branch': {'id': 'br-1', 'code': 'BR-1', 'name': 'Branch 1'},
      'policy': {
        'policyVersionId': 'pol-1',
        'latitude': 9.0,
        'longitude': 38.7,
        'geofenceRadiusMeters': 150,
        'maxGpsAccuracyMeters': 50,
        'policyHash': 'hash-1',
      },
      'schedule': {'versionId': 'sched-v1'},
      'contextToken': _fakeJwt(jti),
      'expiresAt':
          DateTime.now().toUtc().add(const Duration(hours: 24)).toIso8601String(),
      'serverTime': DateTime.now().toUtc().toIso8601String(),
    };

void main() {
  late AppDatabase db;
  late _InMemorySecureStorage rawStorage;
  late SecureStorageService secureStorage;
  late _FakeConnectivityService connectivity;
  late _MockAuthRemoteDataSource authRemote;
  late _MockAttendanceRemoteDataSource attRemote;
  late AuthRepositoryImpl authRepo;
  late AttendanceRepositoryImpl attRepo;
  late SyncCoordinator syncCoordinator;
  late AuthCubit authCubit;
  late DateTime fakeNow;

  setUp(() {
    fakeNow = DateTime.utc(2026, 11, 30, 8, 0, 0);
    db = AppDatabase(NativeDatabase.memory());
    rawStorage = _InMemorySecureStorage();
    secureStorage = SecureStorageService(rawStorage);
    connectivity = _FakeConnectivityService(online: true);
    authRemote = _MockAuthRemoteDataSource();
    attRemote = _MockAttendanceRemoteDataSource();

    authRepo = AuthRepositoryImpl(
      remoteDataSource: authRemote,
      secureStorage: secureStorage,
    );
    attRepo = AttendanceRepositoryImpl(
      database: db,
      remoteDataSource: attRemote,
      secureStorage: secureStorage,
      connectivityService: connectivity,
      retryPolicy: RetryPolicy(randomNextDouble: () => 0.5), // deterministic 0 jitter
      nowProvider: () => fakeNow,
    );
    syncCoordinator = SyncCoordinator(
      connectivityService: connectivity,
      attendanceRepository: attRepo,
      nowProvider: () => fakeNow,
    );
    authCubit = AuthCubit(
      authRepository: authRepo,
      onBeforeLogout: (empId) async {
        await syncCoordinator.stopAndWait();
        if (empId != null) {
          await attRepo.cleanupSessionContextTokens(empId);
        }
      },
    );

    when(() => authRemote.logout(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    syncCoordinator.dispose();
    await authCubit.close();
    await db.close();
  });

  Future<void> loginAndSeedContext(String empId, {String orgId = 'org-1'}) async {
    when(() => authRemote.login(
          organizationCode: any(named: 'organizationCode'),
          employeeId: any(named: 'employeeId'),
          password: any(named: 'password'),
          deviceInstallationId: any(named: 'deviceInstallationId'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => _makeLoginResponse(empId, orgId, 'acc-$empId'));
    await authCubit.login(
      organizationCode: 'org-$orgId',
      employeeId: empId,
      password: 'Password123!',
    );
    when(() => attRemote.getContext()).thenAnswer(
      (_) async => _makeContextResponse(empId, orgId, 'jti-$empId'),
    );
    await attRepo.ensureContext();
  }

  Future<List<AttendanceEventEntity>> recordEvents(String empId, int count) async {
    final list = <AttendanceEventEntity>[];
    for (var i = 0; i < count; i++) {
      list.add(await attRepo.recordEvent(
        employeeId: empId,
        type: i.isEven ? AttendanceEventType.clockIn : AttendanceEventType.clockOut,
      ));
    }
    return list;
  }

  // ── Batch processing (1–5) ────────────────────────────────────────────────

  group('Batch processing', () {
    test('1. 1 event creates a batch of 1', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 1);

      final batchSizes = <int>[];
      when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
        final payload = inv.positionalArguments.first as List<Map<String, dynamic>>;
        batchSizes.add(payload.length);
        return payload
            .map((e) => {
                  'clientEventId': e['clientEventId'],
                  'outcome': 'ACCEPTED',
                  'eventId': 'srv-${e['deviceSequence']}',
                })
            .toList();
      });

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(batchSizes, equals([1]));
      expect(res.accepted, equals(1));
    });

    test('2. 50 events create a batch of 50', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 50);

      final batchSizes = <int>[];
      when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
        final payload = inv.positionalArguments.first as List<Map<String, dynamic>>;
        batchSizes.add(payload.length);
        return payload
            .map((e) => {
                  'clientEventId': e['clientEventId'],
                  'outcome': 'ACCEPTED',
                  'eventId': 'srv-${e['deviceSequence']}',
                })
            .toList();
      });

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(batchSizes, equals([50]));
      expect(res.accepted, equals(50));
    });

    test('3. 51 events create batches of 50 and 1', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 51);

      final batchSizes = <int>[];
      when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
        final payload = inv.positionalArguments.first as List<Map<String, dynamic>>;
        batchSizes.add(payload.length);
        return payload
            .map((e) => {
                  'clientEventId': e['clientEventId'],
                  'outcome': 'ACCEPTED',
                  'eventId': 'srv-${e['deviceSequence']}',
                })
            .toList();
      });

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(batchSizes, equals([50, 1]));
      expect(res.accepted, equals(51));
    });

    test('4 & 5. 120 events create batches of 50, 50, 20 ordered by deviceSequence', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 120);

      final batchSizes = <int>[];
      final submittedSeqs = <int>[];
      when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
        final payload = inv.positionalArguments.first as List<Map<String, dynamic>>;
        batchSizes.add(payload.length);
        submittedSeqs.addAll(payload.map((e) => e['deviceSequence'] as int));
        return payload
            .map((e) => {
                  'clientEventId': e['clientEventId'],
                  'outcome': 'ACCEPTED',
                  'eventId': 'srv-${e['deviceSequence']}',
                })
            .toList();
      });

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(batchSizes, equals([50, 50, 20]));
      expect(submittedSeqs, equals(List.generate(120, (i) => i + 1)));
      expect(res.accepted, equals(120));
    });
  });

  // ── Retry behavior (6–12) ─────────────────────────────────────────────────

  group('Retry behavior', () {
    test('6 & 7. First temporary failure schedules retry and repeated failures increase delay', () async {
      await loginAndSeedContext('emp-1');
      final events = await recordEvents('emp-1', 1);
      final id = events.first.clientEventId;

      when(() => attRemote.syncEvents(any())).thenThrow(
        const NetworkException(message: 'No internet', code: 'NO_CONNECTION'),
      );

      // Attempt 1 -> delay 2s
      final r1 = await attRepo.syncPendingEvents('emp-1');
      expect(r1.nextRetryAt, equals(fakeNow.add(const Duration(seconds: 2))));

      // Before due time -> skipped
      fakeNow = fakeNow.add(const Duration(seconds: 1));
      final skipped = await attRepo.syncPendingEvents('emp-1');
      expect(skipped.submitted, equals(0));

      // At due time -> Attempt 2 -> delay 4s
      fakeNow = fakeNow.add(const Duration(seconds: 1));
      final r2 = await attRepo.syncPendingEvents('emp-1');
      expect(r2.nextRetryAt, equals(fakeNow.add(const Duration(seconds: 4))));

      // At due time -> Attempt 3 -> delay 8s
      fakeNow = fakeNow.add(const Duration(seconds: 4));
      final r3 = await attRepo.syncPendingEvents('emp-1');
      expect(r3.nextRetryAt, equals(fakeNow.add(const Duration(seconds: 8))));

      final rows = await db.getAllEventsForEmployee('emp-1');
      expect(rows.single.clientEventId, equals(id));
      expect(rows.single.retryCount, equals(3));
      expect(rows.single.localStatus, equals('PENDING'));
    });

    test('8 & 10. Max retry attempts (5) marks RETRY_EXHAUSTED and manual retry resets and syncs', () async {
      await loginAndSeedContext('emp-1');
      final events = await recordEvents('emp-1', 1);
      final origId = events.first.clientEventId;
      final origSeq = events.first.deviceSequence;

      when(() => attRemote.syncEvents(any())).thenThrow(
        const ServerException(message: 'Server down', statusCode: 503),
      );

      for (var attempt = 1; attempt <= 5; attempt++) {
        await attRepo.syncPendingEvents('emp-1');
        if (attempt < 5) {
          final nextAt = await attRepo.getNextScheduledRetryAt('emp-1');
          expect(nextAt, isNotNull);
          fakeNow = nextAt!;
        }
      }

      final afterExhaust = (await db.getAllEventsForEmployee('emp-1')).single;
      expect(afterExhaust.localStatus, equals('RETRY_EXHAUSTED'));
      expect(afterExhaust.retryCount, equals(5));
      expect(afterExhaust.nextRetryAt, isNull);

      // Automatic sync ignores exhausted events
      final autoSkipped = await attRepo.syncPendingEvents('emp-1');
      expect(autoSkipped.submitted, equals(0));

      // Server recovers; employee triggers manual retry on exhausted event
      when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
        final payload = inv.positionalArguments.first as List<Map<String, dynamic>>;
        expect(payload.single['clientEventId'], equals(origId));
        expect(payload.single['deviceSequence'], equals(origSeq));
        return [
          {'clientEventId': origId, 'outcome': 'ACCEPTED', 'eventId': 'srv-ok'},
        ];
      });

      syncCoordinator.start('emp-1');
      final manualRes = await syncCoordinator.retryExhausted('emp-1');
      expect(manualRes.accepted, equals(1));
      final finalRow = (await db.getAllEventsForEmployee('emp-1')).single;
      expect(finalRow.localStatus, equals('SYNCED'));
      expect(finalRow.clientEventId, equals(origId));
      expect(finalRow.deviceSequence, equals(origSeq));
    });

    test('9. Retry metadata survives database restart', () async {
      final tempDir = await Directory.systemTemp.createTemp('fieldops_retry_persist_');
      final dbFile = File('${tempDir.path}/retry_test.db');

      final db1 = AppDatabase(NativeDatabase(dbFile));
      final repo1 = AttendanceRepositoryImpl(
        database: db1,
        remoteDataSource: attRemote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        retryPolicy: RetryPolicy(randomNextDouble: () => 0.5),
        nowProvider: () => fakeNow,
      );

      await loginAndSeedContext('emp-1');
      await repo1.ensureContext();
      await repo1.recordEvent(employeeId: 'emp-1', type: AttendanceEventType.clockIn);

      when(() => attRemote.syncEvents(any())).thenThrow(
        const NetworkException(message: 'Timeout', code: 'TIMEOUT'),
      );
      await repo1.syncPendingEvents('emp-1');
      await db1.close();

      // Reopen DB on the same file
      final db2 = AppDatabase(NativeDatabase(dbFile));
      final repo2 = AttendanceRepositoryImpl(
        database: db2,
        remoteDataSource: attRemote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        retryPolicy: RetryPolicy(randomNextDouble: () => 0.5),
        nowProvider: () => fakeNow,
      );

      final rows = await db2.getAllEventsForEmployee('emp-1');
      expect(rows.single.retryCount, equals(1));
      expect(rows.single.lastSyncError, equals('TIMEOUT'));
      expect(rows.single.lastAttemptAt, isNotNull);
      expect(
        rows.single.nextRetryAt?.toUtc(),
        equals(fakeNow.add(const Duration(seconds: 2))),
      );

      // Immediately after restart, retry is not yet due
      final notDueYet = await repo2.syncPendingEvents('emp-1');
      expect(notDueYet.submitted, equals(0));

      await db2.close();
      await tempDir.delete(recursive: true);
    });

    test('11. Permanent server rejection (HTTP 400) does not enter retry loop', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 1);

      when(() => attRemote.syncEvents(any())).thenThrow(
        const ApiException(
          message: 'Bad payload',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          isRetryable: false,
        ),
      );

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(res.rejected, equals(1));
      final row = (await db.getAllEventsForEmployee('emp-1')).single;
      expect(row.localStatus, equals('REJECTED'));
      expect(row.retryCount, equals(0));
      expect(row.nextRetryAt, isNull);
      expect(row.lastSyncError, equals('VALIDATION_ERROR'));
    });

    test('12. HTTP 429 respects Retry-After header when valid', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 1);

      final dioErr = DioException(
        requestOptions: RequestOptions(path: '/attendance/sync'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/attendance/sync'),
          statusCode: 429,
          headers: Headers.fromMap({
            'retry-after': ['45'],
          }),
          data: {
            'error': {'code': 'RATE_LIMITED', 'message': 'Slow down'}
          },
        ),
      );

      when(() => attRemote.syncEvents(any())).thenThrow(mapDioError(dioErr));

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(res.nextRetryAt, equals(fakeNow.add(const Duration(seconds: 45))));
    });
  });

  // ── Synchronization & Concurrency (13–21) ─────────────────────────────────

  group('Synchronization & Concurrency', () {
    test('13, 14, 15, 16. Connectivity, app resume, and manual sync share single-flight lock', () async {
      await loginAndSeedContext('emp-1');
      final events = await recordEvents('emp-1', 1);

      var activeNetworkCalls = 0;
      var maxConcurrentCalls = 0;
      var totalNetworkCalls = 0;
      final completer = Completer<List<Map<String, dynamic>>>();

      when(() => attRemote.syncEvents(any())).thenAnswer((_) async {
        activeNetworkCalls++;
        totalNetworkCalls++;
        if (activeNetworkCalls > maxConcurrentCalls) {
          maxConcurrentCalls = activeNetworkCalls;
        }
        final res = await completer.future;
        activeNetworkCalls--;
        return res;
      });

      syncCoordinator.start('emp-1');
      // Fire connectivity, app resume, and manual sync simultaneously
      final f1 = syncCoordinator.triggerSync();
      connectivity.emitOnline(true);
      final f2 = syncCoordinator.onAppResumed();
      final f3 = syncCoordinator.syncNow('emp-1');

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(activeNetworkCalls, equals(1));

      completer.complete([
        {
          'clientEventId': events.first.clientEventId,
          'outcome': 'ACCEPTED',
          'eventId': 'srv-1',
        }
      ]);

      await Future.wait([f1, f2, f3]);
      expect(maxConcurrentCalls, equals(1));
      expect(totalNetworkCalls, equals(1));

      // Verify connectivity trigger later when new event arrives
      final more = await recordEvents('emp-1', 1);
      when(() => attRemote.syncEvents(any())).thenAnswer((_) async => [
            {
              'clientEventId': more.first.clientEventId,
              'outcome': 'ACCEPTED',
              'eventId': 'srv-2',
            }
          ]);
      connectivity.emitOnline(true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await attRepo.getPendingCount('emp-1'), equals(0));
    });

    test('17. WAITING_FOR_PREVIOUS_EVENT preserves order and stops later batches', () async {
      await loginAndSeedContext('emp-1');
      final events = await recordEvents('emp-1', 2);

      when(() => attRemote.syncEvents(any())).thenAnswer((_) async => [
            {
              'clientEventId': events[0].clientEventId,
              'outcome': 'REJECTED',
              'reasonCode': 'WAITING_FOR_PREVIOUS_EVENT',
            },
            {
              'clientEventId': events[1].clientEventId,
              'outcome': 'REJECTED',
              'reasonCode': 'WAITING_FOR_PREVIOUS_EVENT',
            },
          ]);

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(res.waitingForPrevious, equals(2));
      expect(res.rejected, equals(0));

      final rows = await db.getAllEventsForEmployee('emp-1');
      expect(rows.every((r) => r.localStatus == 'WAITING_FOR_PREVIOUS'), isTrue);
      expect(rows.every((r) => r.retryCount == 0), isTrue);
    });

    test('18 & 19. Duplicate responses and partial batch failures preserve successful events', () async {
      await loginAndSeedContext('emp-1');
      final events = await recordEvents('emp-1', 3);

      when(() => attRemote.syncEvents(any())).thenAnswer((_) async => [
            {
              'clientEventId': events[0].clientEventId,
              'outcome': 'ACCEPTED',
              'eventId': 'srv-1',
            },
            {
              'clientEventId': events[1].clientEventId,
              'outcome': 'DUPLICATE',
              'eventId': 'srv-2',
            },
            {
              'clientEventId': events[2].clientEventId,
              'outcome': 'REJECTED',
              'reasonCode': 'GEOFENCE_REJECTED',
            },
          ]);

      final res = await attRepo.syncPendingEvents('emp-1');
      expect(res.accepted, equals(1));
      expect(res.duplicate, equals(1));
      expect(res.rejected, equals(1));

      final rows = await db.getAllEventsForEmployee('emp-1');
      expect(rows[0].localStatus, equals('SYNCED'));
      expect(rows[1].localStatus, equals('SYNCED'));
      expect(rows[2].localStatus, equals('REJECTED'));
      expect(rows[2].lastError, equals('GEOFENCE_REJECTED'));
    });

    test('20a. HTTP 401 auth failure pauses sync without consuming retry attempts', () async {
      await loginAndSeedContext('emp-1');
      await recordEvents('emp-1', 1);

      when(() => attRemote.syncEvents(any())).thenThrow(
        const UnauthorizedException(message: 'Token expired', code: 'TOKEN_EXPIRED'),
      );

      syncCoordinator.start('emp-1');
      final res = await syncCoordinator.syncNow('emp-1');
      expect(res.authPaused, isTrue);
      expect(syncCoordinator.isAuthPaused, isTrue);
      expect(syncCoordinator.currentStatus.state, equals(SyncStateKind.pausedAuth));

      final row = (await db.getAllEventsForEmployee('emp-1')).single;
      expect(row.localStatus, equals('PENDING'));
      expect(row.retryCount, equals(0));
    });

    test('20b & 21. Logout during sync and account switch preserve A events and never send A events under B', () async {
      await loginAndSeedContext('emp-A', orgId: 'org-1');
      final eventsA = await recordEvents('emp-A', 1);

      final completer = Completer<List<Map<String, dynamic>>>();
      when(() => attRemote.syncEvents(any())).thenAnswer((_) => completer.future);

      syncCoordinator.start('emp-A');
      final syncFuture = syncCoordinator.syncNow('emp-A');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Cancel in-flight request via logout
      final logoutFuture = authCubit.logout();
      completer.completeError(
        const ApiException(message: 'Cancelled', code: 'CANCELLED', isCancelled: true),
      );
      await Future.wait([syncFuture, logoutFuture]);

      // Pending event for A is still preserved with retryCount == 0
      final rowA = (await db.getAllEventsForEmployee('emp-A')).single;
      expect(rowA.clientEventId, equals(eventsA.first.clientEventId));
      expect(rowA.localStatus, equals('PENDING'));
      expect(rowA.retryCount, equals(0));

      // Employee B logs in
      await loginAndSeedContext('emp-B', orgId: 'org-2');
      syncCoordinator.start('emp-B');

      // Attempting to sync emp-A while emp-B is active does nothing
      final crossSync = await attRepo.syncPendingEvents('emp-A');
      expect(crossSync.submitted, equals(0));

      // AttendanceBloc manual sync for emp-B only sees emp-B's queue (0 events)
      final bloc = AttendanceBloc(
        attendanceRepository: attRepo,
        locationProvider: _MockLocationProvider(),
        biometricAuthenticator: _MockBiometricAuthenticator(),
        authCubit: authCubit,
        syncCoordinator: syncCoordinator,
      );
      bloc.add(const AttendanceSyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await db.getPendingEvents('emp-A'), hasLength(1));
      await bloc.close();
    });
  });
}
