import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:fieldops_mobile/core/connectivity/connectivity_service.dart';
import 'package:fieldops_mobile/core/database/app_database.dart';
import 'package:fieldops_mobile/core/location/location_provider.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/core/sync/sync_coordinator.dart';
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
import 'package:sqlite3/sqlite3.dart' as sqlite;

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

LoginResponseModel _makeLoginResponse({
  required String employeeId,
  required String orgId,
  required String branchId,
  required String accessToken,
  required String refreshToken,
}) =>
    LoginResponseModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: 900,
      employee: EmployeeModel(
        id: employeeId,
        employeeNumber: 'NUM-$employeeId',
        fullName: 'User $employeeId',
        status: 'ACTIVE',
        organization: {
          'id': orgId,
          'code': 'org-$orgId',
          'name': 'Org $orgId',
          'timezone': 'UTC',
        },
        branch: {
          'id': branchId,
          'code': 'BR-$branchId',
          'name': 'Branch $branchId',
        },
        workSchedule: {
          'id': 'sched-1',
          'name': 'Standard',
        },
      ),
    );

Map<String, dynamic> _makeContextResponse({
  required String employeeId,
  required String orgId,
  required String branchId,
  required String jti,
}) =>
    {
      'employee': {'id': employeeId, 'organizationId': orgId},
      'branch': {'id': branchId, 'code': 'BR', 'name': 'Branch $branchId'},
      'policy': {
        'policyVersionId': 'pol-$branchId',
        'latitude': 9.0,
        'longitude': 38.7,
        'geofenceRadiusMeters': 150,
        'maxGpsAccuracyMeters': 50,
        'policyHash': 'hash-$branchId',
      },
      'schedule': {'versionId': 'sched-v1'},
      'contextToken': _fakeJwt(jti),
      'expiresAt': DateTime.now().toUtc().add(const Duration(hours: 12)).toIso8601String(),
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

  setUp(() {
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
    );
    syncCoordinator = SyncCoordinator(
      connectivityService: connectivity,
      attendanceRepository: attRepo,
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

  Future<void> loginAs({
    required String empId,
    required String orgId,
    required String branchId,
    required String token,
  }) async {
    when(() => authRemote.login(
          organizationCode: any(named: 'organizationCode'),
          employeeId: any(named: 'employeeId'),
          password: any(named: 'password'),
          deviceInstallationId: any(named: 'deviceInstallationId'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => _makeLoginResponse(
          employeeId: empId,
          orgId: orgId,
          branchId: branchId,
          accessToken: token,
          refreshToken: 'ref-$empId',
        ));
    await authCubit.login(
      organizationCode: 'org-$orgId',
      employeeId: empId,
      password: 'Password123!',
    );
  }

  test('1 & 7 & 8. Logout with no pending events cleans tokens & preserves installationId', () async {
    await loginAs(empId: 'emp-A', orgId: 'org-1', branchId: 'br-1', token: 'acc-A');
    final installIdBefore = await secureStorage.getInstallationId();
    expect(installIdBefore, isNotNull);

    when(() => attRemote.getContext()).thenAnswer((_) async => _makeContextResponse(
          employeeId: 'emp-A',
          orgId: 'org-1',
          branchId: 'br-1',
          jti: 'jti-A-1',
        ));
    await attRepo.ensureContext();
    expect(await secureStorage.getContextToken('jti-A-1', employeeId: 'emp-A'), isNotNull);

    await authCubit.logout();

    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);
    expect(await secureStorage.getEmployeeJson(), isNull);
    expect(await secureStorage.getContextToken('jti-A-1', employeeId: 'emp-A'), isNull);
    expect(await secureStorage.getInstallationId(), equals(installIdBefore));
  });

  test('2-6. Full multi-user offline scenario preserves A pending events, isolates B, and resumes A sync', () async {
    // 1. Employee A logs in & caches context
    await loginAs(empId: 'emp-A', orgId: 'org-1', branchId: 'br-1', token: 'acc-A');
    when(() => attRemote.getContext()).thenAnswer((_) async => _makeContextResponse(
          employeeId: 'emp-A',
          orgId: 'org-1',
          branchId: 'br-1',
          jti: 'jti-A',
        ));
    await attRepo.ensureContext();

    // 2. Employee A goes offline and records attendance
    connectivity.online = false;
    final eventA = await attRepo.recordEvent(
      employeeId: 'emp-A',
      type: AttendanceEventType.clockIn,
      latitude: 9.0,
      longitude: 38.7,
      accuracyM: 10.0,
    );
    expect(eventA.deviceSequence, equals(1));
    expect(eventA.isPending, isTrue);

    // 3. Employee A logs out while event is pending
    await authCubit.logout();
    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getContextToken('jti-A', employeeId: 'emp-A'), isNotNull);

    // 4. Employee B logs in on the same device (online)
    connectivity.online = true;
    await loginAs(empId: 'emp-B', orgId: 'org-1', branchId: 'br-1', token: 'acc-B');

    // Employee B cannot see Employee A's events
    final bToday = await attRepo.getTodaySession('emp-B', refreshRemote: false);
    expect(bToday.events, isEmpty);
    expect(await attRepo.getPendingCount('emp-B'), equals(0));

    // Employee B cannot synchronize Employee A's events
    final hijackedSync = await attRepo.syncPendingEvents('emp-A');
    expect(hijackedSync.submitted, equals(0));
    verifyNever(() => attRemote.syncEvents(any()));

    // Employee B's own sequence starts independently at 1
    when(() => attRemote.getContext()).thenAnswer((_) async => _makeContextResponse(
          employeeId: 'emp-B',
          orgId: 'org-1',
          branchId: 'br-1',
          jti: 'jti-B',
        ));
    await attRepo.ensureContext();
    connectivity.online = false;
    final eventB = await attRepo.recordEvent(
      employeeId: 'emp-B',
      type: AttendanceEventType.clockIn,
    );
    expect(eventB.deviceSequence, equals(1));

    // 5. Employee B logs out, Employee A logs back in and resumes sync
    await authCubit.logout();
    connectivity.online = true;
    await loginAs(empId: 'emp-A', orgId: 'org-1', branchId: 'br-1', token: 'acc-A-2');

    when(() => attRemote.syncEvents(any())).thenAnswer((inv) async {
      final events = inv.positionalArguments.first as List<Map<String, dynamic>>;
      expect(events.length, equals(1));
      expect(events.first['clientEventId'], equals(eventA.clientEventId));
      return [
        {
          'clientEventId': eventA.clientEventId,
          'outcome': 'ACCEPTED',
          'eventId': 'srv-A-1',
        }
      ];
    });

    final syncResult = await attRepo.syncPendingEvents('emp-A');
    expect(syncResult.accepted, equals(1));
    expect(await attRepo.getPendingCount('emp-A'), equals(0));
    // Once synced, Employee A's unreferenced context token is cleaned up
    expect(await secureStorage.getContextToken('jti-A', employeeId: 'emp-A'), isNull);
    // Employee B's pending event is still preserved untouched
    expect(await db.getPendingEvents('emp-B'), hasLength(1));
  });

  test('9. Logout during in-flight sync waits and prevents stale sync completion emission', () async {
    await loginAs(empId: 'emp-A', orgId: 'org-1', branchId: 'br-1', token: 'acc-A');
    when(() => attRemote.getContext()).thenAnswer((_) async => _makeContextResponse(
          employeeId: 'emp-A',
          orgId: 'org-1',
          branchId: 'br-1',
          jti: 'jti-A-race',
        ));
    await attRepo.ensureContext();

    connectivity.online = false;
    final eventA = await attRepo.recordEvent(
      employeeId: 'emp-A',
      type: AttendanceEventType.clockIn,
    );

    final syncCompleter = Completer<List<Map<String, dynamic>>>();
    when(() => attRemote.syncEvents(any())).thenAnswer((_) => syncCompleter.future);

    var completedEvents = 0;
    final sub = syncCoordinator.onSyncCompleted.listen((count) {
      completedEvents += count;
    });

    connectivity.online = true;
    syncCoordinator.start('emp-A');
    final syncFuture = syncCoordinator.triggerSync();

    // Wait a microtask so syncEvents is in flight
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(syncCoordinator.isSyncing, isTrue);

    // Initiate logout while sync is in flight
    final logoutFuture = authCubit.logout();
    syncCompleter.complete([
      {'clientEventId': eventA.clientEventId, 'outcome': 'ACCEPTED', 'eventId': 'srv-1'}
    ]);

    await Future.wait([syncFuture, logoutFuture]);
    await Future<void>.delayed(Duration.zero);

    expect(completedEvents, equals(0));
    expect(syncCoordinator.activeEmployeeId, isNull);
    await sub.cancel();
  });

  test('10. getTodaySession does not fetch remote session for a non-active employee', () async {
    await loginAs(empId: 'emp-B', orgId: 'org-1', branchId: 'br-1', token: 'acc-B');

    final summary = await attRepo.getTodaySession('emp-A', refreshRemote: true);
    expect(summary.events, isEmpty);
    verifyNever(() => attRemote.getToday());
  });

  test('11. AttendanceBloc manual sync vs logout race suppresses stale emissions and resets state', () async {
    final bloc = AttendanceBloc(
      attendanceRepository: attRepo,
      locationProvider: _MockLocationProvider(),
      biometricAuthenticator: _MockBiometricAuthenticator(),
      authCubit: authCubit,
      syncCoordinator: syncCoordinator,
    );

    await loginAs(empId: 'emp-A', orgId: 'org-1', branchId: 'br-1', token: 'acc-A');
    syncCoordinator.start('emp-A');

    when(() => attRemote.getContext()).thenAnswer((_) async => _makeContextResponse(
          employeeId: 'emp-A',
          orgId: 'org-1',
          branchId: 'br-1',
          jti: 'jti-A-bloc',
        ));
    when(() => attRemote.getToday()).thenAnswer((_) async => {'events': []});
    when(() => attRemote.getHistory(limit: any(named: 'limit')))
        .thenAnswer((_) async => {'sessions': []});

    bloc.add(const LoadAttendance());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state, isA<AttendanceReady>());

    // Record an offline event for emp-A
    await attRepo.ensureContext();
    connectivity.online = false;
    final ev = await attRepo.recordEvent(
      employeeId: 'emp-A',
      type: AttendanceEventType.clockIn,
    );

    // Start manual sync via AttendanceBloc while online, hold response
    connectivity.online = true;
    final syncCompleter = Completer<List<Map<String, dynamic>>>();
    when(() => attRemote.syncEvents(any())).thenAnswer((_) => syncCompleter.future);

    final emitted = <AttendanceState>[];
    final sub = bloc.stream.listen(emitted.add);

    bloc.add(const AttendanceSyncRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(syncCoordinator.isSyncing, isTrue);

    // Clear session & logout mid-manual-sync
    bloc.add(const AttendanceSessionCleared());
    final logoutFuture = authCubit.logout();
    syncCompleter.complete([
      {'clientEventId': ev.clientEventId, 'outcome': 'ACCEPTED', 'eventId': 'srv-bloc-1'}
    ]);
    await logoutFuture;
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state, isA<AttendanceInitial>());
    expect(emitted.whereType<AttendanceActionSaved>(), isEmpty);
    expect(emitted.whereType<AttendanceReady>(), isEmpty);

    await sub.cancel();
    await bloc.close();
  });

  test('12. Drift v1 to v2 migration preserves legacy PENDING/WAITING events, sequence, and sync', () async {
    final tempDir = await Directory.systemTemp.createTemp('fieldops_v1_mig_');
    final dbFile = File('${tempDir.path}/v1_test.db');

    // Create raw v1 SQLite database (no organization_id columns)
    final rawDb = sqlite.sqlite3.open(dbFile.path);
    rawDb.execute('''
      CREATE TABLE cached_employees (
        id TEXT NOT NULL PRIMARY KEY,
        organization_id TEXT NOT NULL,
        organization_code TEXT NOT NULL,
        organization_name TEXT NOT NULL,
        organization_timezone TEXT NOT NULL DEFAULT 'Africa/Addis_Ababa',
        employee_number TEXT NOT NULL,
        full_name TEXT NOT NULL,
        branch_id TEXT NOT NULL,
        branch_code TEXT NOT NULL,
        branch_name TEXT NOT NULL,
        work_schedule_id TEXT NOT NULL,
        work_schedule_name TEXT NOT NULL,
        status TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      );
      CREATE TABLE cached_branch_policies (
        id TEXT NOT NULL PRIMARY KEY,
        branch_id TEXT NOT NULL,
        branch_code TEXT NOT NULL,
        branch_name TEXT NOT NULL,
        version INTEGER NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        radius_m INTEGER NOT NULL,
        max_accuracy_m REAL NOT NULL,
        effective_from TEXT NOT NULL,
        effective_until TEXT NULL,
        policy_hash TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      );
      CREATE TABLE cached_schedule_versions (
        id TEXT NOT NULL PRIMARY KEY,
        schedule_id TEXT NOT NULL,
        schedule_name TEXT NOT NULL,
        version INTEGER NOT NULL,
        late_grace_minutes INTEGER NOT NULL,
        early_leave_grace_minutes INTEGER NOT NULL,
        effective_from TEXT NOT NULL,
        effective_until TEXT NULL,
        days_json TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      );
      CREATE TABLE attendance_events (
        client_event_id TEXT NOT NULL PRIMARY KEY,
        device_id TEXT NOT NULL,
        device_sequence INTEGER NOT NULL,
        employee_id TEXT NOT NULL,
        event_type TEXT NOT NULL,
        occurred_at INTEGER NOT NULL,
        latitude REAL NULL,
        longitude REAL NULL,
        accuracy_m REAL NULL,
        policy_version_id TEXT NOT NULL,
        context_token_jti TEXT NULL,
        local_status TEXT NOT NULL DEFAULT 'PENDING',
        server_event_id TEXT NULL,
        retry_count INTEGER NOT NULL DEFAULT 0,
        last_error TEXT NULL,
        created_at INTEGER NOT NULL
      );
      CREATE TABLE cached_attendance_contexts (
        jti TEXT NOT NULL PRIMARY KEY,
        employee_id TEXT NOT NULL,
        branch_id TEXT NOT NULL,
        policy_version_id TEXT NOT NULL,
        schedule_version_id TEXT NOT NULL,
        expires_at INTEGER NOT NULL,
        server_time_offset_ms INTEGER NOT NULL DEFAULT 0,
        cached_at INTEGER NOT NULL
      );
      CREATE TABLE device_metadata (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      );
      PRAGMA user_version = 1;
    ''');

    final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final expSec = nowSec + 36000;
    rawDb.execute('''
      INSERT INTO attendance_events (
        client_event_id, device_id, device_sequence, employee_id, event_type,
        occurred_at, policy_version_id, context_token_jti, local_status, created_at
      ) VALUES
        ('evt-v1-1', 'dev-1', 1, 'emp-A', 'CLOCK_IN', $nowSec, 'pol-1', 'jti-v1', 'PENDING', $nowSec),
        ('evt-v1-2', 'dev-1', 2, 'emp-A', 'BREAK_START', $nowSec, 'pol-1', 'jti-v1', 'WAITING_FOR_PREVIOUS', $nowSec);
      INSERT INTO cached_attendance_contexts (
        jti, employee_id, branch_id, policy_version_id, schedule_version_id, expires_at, cached_at
      ) VALUES ('jti-v1', 'emp-A', 'br-1', 'pol-1', 'sched-v1', $expSec, $nowSec);
      INSERT INTO device_metadata (key, value) VALUES ('next_device_sequence', '3');
    ''');
    rawDb.close();

    // Open migrated v2 AppDatabase on the existing v1 file
    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    final v2Storage = SecureStorageService(_InMemorySecureStorage());
    // Seed legacy unscoped context_token_<jti>
    await v2Storage.saveContextToken('jti-v1', _fakeJwt('jti-v1'));

    final v2AuthRemote = _MockAuthRemoteDataSource();
    final v2AttRemote = _MockAttendanceRemoteDataSource();
    final v2AuthRepo = AuthRepositoryImpl(
      remoteDataSource: v2AuthRemote,
      secureStorage: v2Storage,
    );
    final v2AttRepo = AttendanceRepositoryImpl(
      database: migratedDb,
      remoteDataSource: v2AttRemote,
      secureStorage: v2Storage,
      connectivityService: connectivity,
    );

    when(() => v2AuthRemote.login(
          organizationCode: any(named: 'organizationCode'),
          employeeId: any(named: 'employeeId'),
          password: any(named: 'password'),
          deviceInstallationId: any(named: 'deviceInstallationId'),
          platform: any(named: 'platform'),
          appVersion: any(named: 'appVersion'),
        )).thenAnswer((_) async => _makeLoginResponse(
          employeeId: 'emp-A',
          orgId: 'org-1',
          branchId: 'br-1',
          accessToken: 'acc-A-v2',
          refreshToken: 'ref-A-v2',
        ));
    await v2AuthRepo.login(
      organizationCode: 'org-1',
      employeeId: 'emp-A',
      password: 'Password123!',
    );

    // 1. Legacy rows are preserved and queryable
    final pending = await migratedDb.getPendingEvents('emp-A', organizationId: 'org-1');
    expect(pending.map((e) => e.clientEventId), equals(['evt-v1-1', 'evt-v1-2']));

    // 2. Next sequence for emp-A continues monotonically at 3 (not 1)
    final nextSeq = await migratedDb.getAndIncrementSequence(
      organizationId: 'org-1',
      employeeId: 'emp-A',
    );
    expect(nextSeq, equals(3));

    // 3. Legacy events sync using legacy context_token_<jti> fallback
    when(() => v2AttRemote.syncEvents(any())).thenAnswer((_) async => [
          {'clientEventId': 'evt-v1-1', 'outcome': 'ACCEPTED', 'eventId': 's1'},
          {'clientEventId': 'evt-v1-2', 'outcome': 'ACCEPTED', 'eventId': 's2'},
        ]);
    final syncRes = await v2AttRepo.syncPendingEvents('emp-A');
    expect(syncRes.accepted, equals(2));
    expect(await v2AttRepo.getPendingCount('emp-A'), equals(0));

    await migratedDb.close();
    await tempDir.delete(recursive: true);
  });
}
