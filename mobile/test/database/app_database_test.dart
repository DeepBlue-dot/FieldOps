import 'dart:io';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fieldops_mobile/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void _createV1Schema(sqlite.Database rawDb) {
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
}

void main() {
  group('AppDatabase', () {
    test('fresh creation supports account-scoped atomic sequences, queries, and retry metadata', () async {
      final db = AppDatabase(NativeDatabase.memory());

      // Atomic sequence generation per (organizationId, employeeId)
      expect(
        await db.getAndIncrementSequence(organizationId: 'org-1', employeeId: 'emp-A'),
        1,
      );
      expect(
        await db.getAndIncrementSequence(organizationId: 'org-1', employeeId: 'emp-A'),
        2,
      );
      expect(
        await db.getAndIncrementSequence(organizationId: 'org-2', employeeId: 'emp-B'),
        1,
      );

      final now = DateTime.utc(2026, 11, 30, 8, 0);
      await db.into(db.attendanceEventTable).insert(
            AttendanceEventTableCompanion.insert(
              clientEventId: 'ev-A',
              deviceId: 'dev-1',
              deviceSequence: 1,
              organizationId: const Value('org-1'),
              employeeId: 'emp-A',
              eventType: 'CLOCK_IN',
              occurredAt: now,
              policyVersionId: 'pol-1',
              contextTokenJti: const Value('jti-A'),
              createdAt: now,
            ),
          );

      // Schedule retry & exhaust
      final nextRetry = now.add(const Duration(seconds: 4));
      await db.scheduleEventRetry(
        'ev-A',
        retryCount: 5,
        nextRetryAt: nextRetry,
        lastAttemptAt: now,
        lastSyncError: 'SERVER_ERROR',
        status: 'RETRY_EXHAUSTED',
      );

      final allA = await db.getAllEventsForEmployee('emp-A', organizationId: 'org-1');
      expect(allA.single.localStatus, 'RETRY_EXHAUSTED');
      expect(allA.single.retryCount, 5);
      expect(allA.single.lastSyncError, 'SERVER_ERROR');

      // Context token JTI retained for RETRY_EXHAUSTED
      expect(await db.getPendingContextJtis('emp-A'), {'jti-A'});

      // Account-scoped isolation
      expect(await db.getAllEventsForEmployee('emp-B', organizationId: 'org-2'), isEmpty);

      // Manual retry reset
      final resetCount = await db.resetExhaustedEventsForManualRetry(
        'emp-A',
        organizationId: 'org-1',
      );
      expect(resetCount, 1);
      final afterReset = await db.getAllEventsForEmployee('emp-A', organizationId: 'org-1');
      expect(afterReset.single.localStatus, 'PENDING');
      expect(afterReset.single.retryCount, 0);
      expect(afterReset.single.nextRetryAt, isNull);

      await db.close();
    });

    test('full v1 -> v3 migration preserves pending rows, sequence, and adds retry columns', () async {
      final tempDir = await Directory.systemTemp.createTemp('fieldops_v1_v3_');
      final dbFile = File('${tempDir.path}/migrate.db');

      final rawDb = sqlite.sqlite3.open(dbFile.path);
      _createV1Schema(rawDb);
      final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute('''
        INSERT INTO attendance_events (
          client_event_id, device_id, device_sequence, employee_id, event_type,
          occurred_at, policy_version_id, context_token_jti, local_status, created_at
        ) VALUES ('legacy-1', 'dev-1', 4, 'emp-A', 'CLOCK_IN', $nowSec, 'pol-1', 'jti-1', 'PENDING', $nowSec);
      ''');
      rawDb.close();

      final db = AppDatabase(NativeDatabase(dbFile));
      final rows = await db.getPendingEvents('emp-A', organizationId: 'org-1');
      expect(rows, hasLength(1));
      expect(rows.single.clientEventId, 'legacy-1');
      expect(rows.single.nextRetryAt, isNull);
      expect(rows.single.lastAttemptAt, isNull);
      expect(rows.single.lastSyncError, isNull);

      final nextSeq = await db.getAndIncrementSequence(
        organizationId: 'org-1',
        employeeId: 'emp-A',
      );
      expect(nextSeq, 5);

      await db.close();
      await tempDir.delete(recursive: true);
    });

    test('v2 -> v3 migration preserves rows and adds retry columns', () async {
      final tempDir = await Directory.systemTemp.createTemp('fieldops_v2_v3_');
      final dbFile = File('${tempDir.path}/migrate_v2.db');

      final rawDb = sqlite.sqlite3.open(dbFile.path);
      _createV1Schema(rawDb);
      rawDb.execute('''
        ALTER TABLE cached_branch_policies ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        ALTER TABLE attendance_events ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        ALTER TABLE cached_attendance_contexts ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        PRAGMA user_version = 2;
      ''');
      final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute('''
        INSERT INTO attendance_events (
          client_event_id, device_id, device_sequence, organization_id, employee_id, event_type,
          occurred_at, policy_version_id, context_token_jti, local_status, created_at
        ) VALUES ('v2-1', 'dev-1', 1, 'org-1', 'emp-A', 'CLOCK_IN', $nowSec, 'pol-1', 'jti-1', 'PENDING', $nowSec);
      ''');
      rawDb.close();

      final db = AppDatabase(NativeDatabase(dbFile));
      final rows = await db.getPendingEvents('emp-A', organizationId: 'org-1');
      expect(rows.single.clientEventId, 'v2-1');
      expect(rows.single.nextRetryAt, isNull);
      expect(rows.single.mockLocationStatus, isNull);
      expect(rows.single.requiresEvidence, isFalse);

      await db.close();
      await tempDir.delete(recursive: true);
    });

    test('v3 -> v4 migration preserves rows and adds location evidence + evidence table', () async {
      final tempDir = await Directory.systemTemp.createTemp('fieldops_v3_v4_');
      final dbFile = File('${tempDir.path}/migrate_v3.db');

      final rawDb = sqlite.sqlite3.open(dbFile.path);
      _createV1Schema(rawDb);
      rawDb.execute('''
        ALTER TABLE cached_branch_policies ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        ALTER TABLE attendance_events ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        ALTER TABLE cached_attendance_contexts ADD COLUMN organization_id TEXT NOT NULL DEFAULT '';
        ALTER TABLE attendance_events ADD COLUMN next_retry_at INTEGER NULL;
        ALTER TABLE attendance_events ADD COLUMN last_attempt_at INTEGER NULL;
        ALTER TABLE attendance_events ADD COLUMN last_sync_error TEXT NULL;
        PRAGMA user_version = 3;
      ''');
      final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      rawDb.execute('''
        INSERT INTO attendance_events (
          client_event_id, device_id, device_sequence, organization_id, employee_id, event_type,
          occurred_at, policy_version_id, context_token_jti, local_status, created_at
        ) VALUES ('v3-1', 'dev-1', 1, 'org-1', 'emp-A', 'CLOCK_IN', $nowSec, 'pol-1', 'jti-1', 'PENDING', $nowSec);
      ''');
      rawDb.close();

      final db = AppDatabase(NativeDatabase(dbFile));
      final rows = await db.getPendingEvents('emp-A', organizationId: 'org-1');
      expect(rows.single.clientEventId, 'v3-1');
      expect(rows.single.requiresEvidence, isFalse);
      expect(await db.getPendingEvidenceForEmployee('emp-A'), isEmpty);

      await db.close();
      await tempDir.delete(recursive: true);
    });
  });
}
