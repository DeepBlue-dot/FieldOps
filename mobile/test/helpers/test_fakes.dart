import 'dart:async';
import 'dart:convert';
import 'package:fieldops_mobile/core/connectivity/connectivity_service.dart';
import 'package:fieldops_mobile/core/location/location_provider.dart';
import 'package:fieldops_mobile/core/location/location_service.dart';
import 'package:fieldops_mobile/core/security/biometric_authenticator.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/auth/data/models/auth_models.dart';
import 'package:fieldops_mobile/features/auth/domain/entities/employee.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

class FakeLocationProvider implements LocationProvider {
  LocationResult? nextLocation;
  Object? errorToThrow;
  bool serviceEnabled = true;
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;

  @override
  Future<LocationResult> acquireLocation() async {
    if (errorToThrow != null) throw errorToThrow!;
    return nextLocation ??
        LocationResult(
          latitude: 9.0,
          longitude: 38.75,
          accuracyM: 12.0,
          timestamp: DateTime.now().toUtc(),
          mockStatus: MockLocationStatus.notDetected,
          platform: 'ANDROID',
        );
  }

  @override
  Future<bool> isServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permissionStatus;
}

class FakeBiometricAuthenticator implements BiometricAuthenticator {
  bool available = true;
  BiometricAuthResult nextResult = const BiometricAuthResult(
    outcome: BiometricAuthOutcome.authenticated,
  );
  int callCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<BiometricAuthResult> authenticate(String reason) async {
    callCount++;
    return nextResult;
  }
}

class InMemorySecureStorage extends Mock implements FlutterSecureStorage {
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

class FakeConnectivityService extends ConnectivityService {
  FakeConnectivityService({this.online = true});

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

EmployeeEntity makeTestEmployee({
  String id = 'emp-1',
  String orgId = 'org-1',
  String branchId = 'br-1',
  String name = 'Abebe Bikila',
  String number = 'EMP-001',
}) =>
    EmployeeEntity(
      id: id,
      employeeNumber: number,
      fullName: name,
      status: 'ACTIVE',
      organization: OrganizationEntity(
        id: orgId,
        code: 'fieldops-demo',
        name: 'FieldOps Demo',
        timezone: 'Africa/Addis_Ababa',
      ),
      branch: BranchEntity(
        id: branchId,
        code: 'BOLE',
        name: 'Bole Branch',
        address: 'Bole Road, Addis Ababa',
      ),
      workSchedule: WorkScheduleEntity(
        id: 'sched-1',
        name: 'Standard Weekday',
        activeVersion: WorkScheduleVersionEntity(
          id: 'sched-v1',
          version: 1,
          lateGraceMinutes: 15,
          earlyLeaveGraceMinutes: 10,
          days: List.generate(
            7,
            (i) => WorkScheduleDayEntity(
              dayOfWeek: i + 1,
              startTime: '08:30',
              endTime: '17:30',
              isWorkingDay: i < 5,
            ),
          ),
        ),
      ),
    );

BranchPolicyEntity makeTestPolicy({
  String policyVersionId = 'pol-1',
  String branchId = 'br-1',
  double latitude = 9.0,
  double longitude = 38.75,
  int radiusMeters = 150,
  double maxAccuracyMeters = 50,
}) =>
    BranchPolicyEntity(
      policyVersionId: policyVersionId,
      branchId: branchId,
      branchName: 'Bole Branch',
      latitude: latitude,
      longitude: longitude,
      geofenceRadiusMeters: radiusMeters,
      maxGpsAccuracyMeters: maxAccuracyMeters,
      policyHash: 'hash-1',
      expiresAt: DateTime.utc(2099, 1, 1),
      scheduleVersionId: 'sched-v1',
    );

AttendanceEventEntity makeTestEvent({
  String id = 'evt-1',
  String employeeId = 'emp-1',
  AttendanceEventType type = AttendanceEventType.clockIn,
  LocalSyncStatus status = LocalSyncStatus.synced,
  DateTime? occurredAt,
  int seq = 1,
  String? lastError,
}) =>
    AttendanceEventEntity(
      clientEventId: id,
      deviceId: 'dev-1',
      deviceSequence: seq,
      employeeId: employeeId,
      eventType: type,
      occurredAt: occurredAt ?? DateTime.utc(2026, 11, 30, 8, 30),
      policyVersionId: 'pol-1',
      localStatus: status,
      retryCount: 0,
      lastError: lastError,
      createdAt: DateTime.utc(2026, 11, 30, 8, 30),
    );

String makeFakeJwt(String jti) {
  final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
  final payload = base64Url.encode(utf8.encode('{"jti":"$jti"}'));
  return '$header.$payload.sig';
}

LoginResponseModel makeTestLoginResponse({
  String empId = 'emp-1',
  String orgId = 'org-1',
  String branchId = 'br-1',
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
}) =>
    LoginResponseModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: 900,
      employee: EmployeeModel(
        id: empId,
        employeeNumber: 'EMP-001',
        fullName: 'Abebe Bikila',
        status: 'ACTIVE',
        organization: {
          'id': orgId,
          'code': 'fieldops-demo',
          'name': 'FieldOps Demo',
          'timezone': 'Africa/Addis_Ababa',
        },
        branch: {
          'id': branchId,
          'code': 'BOLE',
          'name': 'Bole Branch',
          'address': 'Bole Road',
        },
        workSchedule: {
          'id': 'sched-1',
          'name': 'Standard Weekday',
        },
      ),
    );

LoginResponseEntity makeTestLoginEntity({
  String empId = 'emp-1',
  String orgId = 'org-1',
  String branchId = 'br-1',
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
}) =>
    LoginResponseEntity(
      tokens: AuthTokensEntity(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresIn: 900,
      ),
      employee: makeTestEmployee(id: empId, orgId: orgId, branchId: branchId),
    );
