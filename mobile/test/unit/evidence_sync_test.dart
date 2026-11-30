import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fieldops_mobile/core/database/app_database.dart';
import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/security/evidence_storage_service.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'package:fieldops_mobile/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mocktail/mocktail.dart';

import '../helpers/test_fakes.dart';

class _MockRemote extends Mock implements AttendanceRemoteDataSource {}

Uint8List _makeLargeSampleImageWithExif() {
  final image = img.Image(width: 1600, height: 1200);
  img.fill(image, color: img.ColorRgb8(80, 140, 210));
  // Embed synthetic EXIF GPS latitude/software tag to verify stripping.
  image.exif.imageIfd.software = 'FakeCameraApp';
  image.exif.gpsIfd.gpsLatitudeRef = 'N';
  return Uint8List.fromList(img.encodeJpg(image, quality: 95));
}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(DateTime.utc(2026));
  });

  late Directory tempDir;
  late Directory dbDir;
  late InMemorySecureStorage rawStorage;
  late SecureStorageService secureStorage;
  late EvidenceStorageService evidenceStorage;
  late FakeConnectivityService connectivity;
  late _MockRemote remote;
  late AppDatabase db;

  Future<void> seedSessionContext({
    required AppDatabase targetDb,
    String empId = 'emp-A',
    String orgId = 'org-1',
  }) async {
    await secureStorage.saveAccessToken('access-$empId');
    await secureStorage.saveRefreshToken('refresh-$empId');
    await secureStorage.saveEmployeeJson(jsonEncode({
      'id': empId,
      'employeeNumber': 'EMP-001',
      'fullName': 'Test User',
      'status': 'ACTIVE',
      'organization': {
        'id': orgId,
        'code': 'org',
        'name': 'Org',
        'timezone': 'Africa/Addis_Ababa',
      },
      'branch': {'id': 'br-1', 'code': 'BOLE', 'name': 'Bole'},
      'workSchedule': {'id': 'sched-1', 'name': 'Weekday'},
    }));
    await secureStorage.saveContextToken('jti-$empId', 'ctx-jwt-$empId', employeeId: empId);
    await targetDb.into(targetDb.cachedAttendanceContexts).insertOnConflictUpdate(
          CachedAttendanceContextsCompanion.insert(
            jti: 'jti-$empId',
            organizationId: Value(orgId),
            employeeId: empId,
            branchId: 'br-1',
            policyVersionId: 'pol-1',
            scheduleVersionId: 'sched-v1',
            expiresAt: DateTime.now().toUtc().add(const Duration(hours: 12)),
            cachedAt: DateTime.now().toUtc(),
          ),
        );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fieldops_evd_storage_');
    dbDir = await Directory.systemTemp.createTemp('fieldops_evd_db_');
    rawStorage = InMemorySecureStorage();
    secureStorage = SecureStorageService(rawStorage);
    evidenceStorage = EvidenceStorageService(
      secureStorage: secureStorage,
      baseDirectoryProvider: () async => tempDir,
    );
    connectivity = FakeConnectivityService(online: true);
    remote = _MockRemote();
    db = AppDatabase(NativeDatabase.memory());
    await seedSessionContext(targetDb: db);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    if (await dbDir.exists()) await dbDir.delete(recursive: true);
  });

  group('Phase F & H — Selfie storage privacy & sync integration', () {
    test('31 & 32. Evidence links to clientEventId, encrypts on disk, resizes, and strips EXIF', () async {
      final rawBytes = _makeLargeSampleImageWithExif();
      final attachment = await evidenceStorage.saveCapturedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        rawImageBytes: rawBytes,
      );

      // On-disk file is ciphertext in private org/emp folder, not plaintext JPEG
      final diskFile = File(attachment.localFilePath);
      expect(await diskFile.exists(), isTrue);
      final encryptedBytes = await diskFile.readAsBytes();
      expect(encryptedBytes.sublist(0, 4), equals([0x46, 0x4F, 0x50, 0x53])); // "FOPS"
      expect(encryptedBytes.sublist(0, 3), isNot(equals([0xff, 0xd8, 0xff])));

      // Decrypted image is valid JPEG, resized <= 960px, and has EXIF stripped
      final decrypted = await evidenceStorage.readDecryptedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        localFilePath: attachment.localFilePath,
      );
      final decoded = img.decodeJpg(decrypted);
      expect(decoded, isNotNull);
      expect(decoded!.width, lessThanOrEqualTo(960));
      expect(decoded.height, lessThanOrEqualTo(960));
      expect(decoded.exif.imageIfd.software, isNull);
      expect(decoded.exif.gpsIfd.gpsLatitudeRef, isNull);

      final repo = AttendanceRepositoryImpl(
        database: db,
        remoteDataSource: remote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        evidenceStorage: evidenceStorage,
      );

      final event = await repo.recordEvent(
        employeeId: 'emp-A',
        type: AttendanceEventType.clockIn,
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 12.0,
        locationTimestamp: DateTime.now().toUtc(),
        locationPlatform: 'ANDROID',
        mockLocationStatus: 'NOT_DETECTED',
        geofenceOutcome: 'ACCEPT',
        verificationStatus: 'PASSED',
        selfieEvidence: attachment,
      );

      expect(event.requiresEvidence, isTrue);
      final storedEvd = await db.getEvidenceForEvent(
        event.clientEventId,
        employeeId: 'emp-A',
        organizationId: 'org-1',
      );
      expect(storedEvd, isNotNull);
      expect(storedEvd!.clientEventId, event.clientEventId);
      expect(storedEvd.sha256Hex, attachment.sha256Hex);
    });

    test('33 & 34. Evidence survives app restart and logout until owner re-authenticates', () async {
      final dbFile = File('${dbDir.path}/restart.db');
      final diskDb1 = AppDatabase(NativeDatabase(dbFile));
      await seedSessionContext(targetDb: diskDb1);

      final attachment = await evidenceStorage.saveCapturedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        rawImageBytes: _makeLargeSampleImageWithExif(),
      );

      final repo1 = AttendanceRepositoryImpl(
        database: diskDb1,
        remoteDataSource: remote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        evidenceStorage: evidenceStorage,
      );

      final event = await repo1.recordEvent(
        employeeId: 'emp-A',
        type: AttendanceEventType.clockIn,
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 10.0,
        selfieEvidence: attachment,
      );

      // Logout clears session tokens & employee JSON, preserving evidence + AES key
      await secureStorage.clearSensitiveData();
      await diskDb1.close();

      // Re-open database (app restart) and log back in as emp-A
      final diskDb2 = AppDatabase(NativeDatabase(dbFile));
      await seedSessionContext(targetDb: diskDb2);

      final pendingEvidence = await diskDb2.getPendingEvidenceForEmployee(
        'emp-A',
        organizationId: 'org-1',
      );
      expect(pendingEvidence, hasLength(1));
      expect(pendingEvidence.single.clientEventId, event.clientEventId);

      // Owner can still decrypt evidence after restart + re-login
      final decrypted = await evidenceStorage.readDecryptedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        localFilePath: pendingEvidence.single.localFilePath,
      );
      expect(decrypted.sublist(0, 3), equals([0xff, 0xd8, 0xff]));

      await diskDb2.close();
    });

    test('35. Another employee cannot access or decrypt emp-A local evidence', () async {
      final attachment = await evidenceStorage.saveCapturedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        rawImageBytes: _makeLargeSampleImageWithExif(),
      );

      await expectLater(
        () => evidenceStorage.readDecryptedSelfie(
          organizationId: 'org-1',
          employeeId: 'emp-B',
          localFilePath: attachment.localFilePath,
        ),
        throwsStateError,
      );

      final repo = AttendanceRepositoryImpl(
        database: db,
        remoteDataSource: remote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        evidenceStorage: evidenceStorage,
      );
      await repo.recordEvent(
        employeeId: 'emp-A',
        type: AttendanceEventType.clockIn,
        selfieEvidence: attachment,
      );

      expect(
        await db.getPendingEvidenceForEmployee('emp-B', organizationId: 'org-1'),
        isEmpty,
      );
    });

    test('36 & 37. Failed upload keeps event AWAITING_EVIDENCE & preserves local file; retry cleans up', () async {
      final attachment = await evidenceStorage.saveCapturedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        rawImageBytes: _makeLargeSampleImageWithExif(),
      );

      final repo = AttendanceRepositoryImpl(
        database: db,
        remoteDataSource: remote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        evidenceStorage: evidenceStorage,
      );

      final event = await repo.recordEvent(
        employeeId: 'emp-A',
        type: AttendanceEventType.clockIn,
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 10.0,
        selfieEvidence: attachment,
      );

      // Event sync succeeds, but evidence upload fails with NetworkException
      when(() => remote.syncEvents(any())).thenAnswer((_) async => [
            {
              'clientEventId': event.clientEventId,
              'deviceSequence': 1,
              'outcome': 'ACCEPTED',
              'eventId': 'srv-1',
            },
          ]);
      when(() => remote.uploadEvidence(
            clientEventId: event.clientEventId,
            imageBytes: any(named: 'imageBytes'),
            mimeType: 'image/jpeg',
            capturedAt: any(named: 'capturedAt'),
          )).thenThrow(const NetworkException(message: 'Upload interrupted'));

      final firstAttempt = await repo.syncPendingEvents('emp-A');
      expect(firstAttempt.accepted, 0);
      expect(await File(attachment.localFilePath).exists(), isTrue);

      final afterFail = await db.getAllEventsForEmployee('emp-A', organizationId: 'org-1');
      expect(afterFail.single.localStatus, 'AWAITING_EVIDENCE');
      final failedEvd = await db.getEvidenceForEvent(
        event.clientEventId,
        employeeId: 'emp-A',
        organizationId: 'org-1',
      );
      expect(failedEvd?.uploadStatus, 'FAILED');
      expect(failedEvd?.retryCount, 1);
      expect(failedEvd?.nextRetryAt, isNotNull);
      expect(failedEvd?.lastError, isNotNull);

      // Advance retry eligibility window by clearing nextRetryAt, then succeed upload
      await (db.update(db.attendanceEventTable)
            ..where((t) => t.clientEventId.equals(event.clientEventId)))
          .write(const AttendanceEventTableCompanion(nextRetryAt: Value(null)));

      when(() => remote.uploadEvidence(
            clientEventId: event.clientEventId,
            imageBytes: any(named: 'imageBytes'),
            mimeType: 'image/jpeg',
            capturedAt: any(named: 'capturedAt'),
          )).thenAnswer((_) async => {
            'evidenceId': 'evd-1',
            'clientEventId': event.clientEventId,
            'duplicate': false,
          });

      final secondAttempt = await repo.syncPendingEvents('emp-A');
      expect(secondAttempt.accepted, 1);
      // Should NOT have re-submitted /attendance/sync a second time
      verify(() => remote.syncEvents(any())).called(1);
      verify(() => remote.uploadEvidence(
            clientEventId: event.clientEventId,
            imageBytes: any(named: 'imageBytes'),
            mimeType: 'image/jpeg',
            capturedAt: any(named: 'capturedAt'),
          )).called(2);

      // Local encrypted evidence cleaned up only after confirmed upload
      expect(await File(attachment.localFilePath).exists(), isFalse);
      final afterSuccess = await db.getAllEventsForEmployee('emp-A', organizationId: 'org-1');
      expect(afterSuccess.single.localStatus, 'SYNCED');
      final uploadedEvd = await db.getEvidenceForEvent(
        event.clientEventId,
        employeeId: 'emp-A',
        organizationId: 'org-1',
      );
      expect(uploadedEvd?.uploadStatus, 'UPLOADED');
      expect(uploadedEvd?.nextRetryAt, isNull);
      expect(uploadedEvd?.lastError, isNull);
    });

    test('Manual retry resets exhausted AWAITING_EVIDENCE events and failed evidence rows', () async {
      final attachment = await evidenceStorage.saveCapturedSelfie(
        organizationId: 'org-1',
        employeeId: 'emp-A',
        rawImageBytes: _makeLargeSampleImageWithExif(),
      );
      final repo = AttendanceRepositoryImpl(
        database: db,
        remoteDataSource: remote,
        secureStorage: secureStorage,
        connectivityService: connectivity,
        evidenceStorage: evidenceStorage,
      );
      final event = await repo.recordEvent(
        employeeId: 'emp-A',
        type: AttendanceEventType.clockIn,
        selfieEvidence: attachment,
      );

      await db.markEventAwaitingEvidence(
        event.clientEventId,
        serverEventId: 'srv-1',
        attemptedAt: DateTime.now().toUtc(),
      );
      await db.scheduleEventRetry(
        event.clientEventId,
        retryCount: 5,
        nextRetryAt: null,
        lastAttemptAt: DateTime.now().toUtc(),
        lastSyncError: 'TIMEOUT',
        status: 'RETRY_EXHAUSTED',
      );
      await db.scheduleEvidenceRetry(
        event.clientEventId,
        retryCount: 5,
        nextRetryAt: null,
        lastError: 'TIMEOUT',
      );

      final resetCount = await repo.resetExhaustedEventsForRetry('emp-A');
      expect(resetCount, 1);

      final resetEvent = (await db.getAllEventsForEmployee('emp-A')).single;
      expect(resetEvent.localStatus, 'AWAITING_EVIDENCE');
      final resetEvd = await db.getEvidenceForEvent(event.clientEventId);
      expect(resetEvd?.uploadStatus, 'PENDING');
      expect(resetEvd?.retryCount, 0);
      expect(resetEvd?.lastError, isNull);
    });
  });
}
