import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ── Tables ────────────────────────────────────────────────────────────────────

class CachedEmployees extends Table {
  TextColumn get id => text()();
  TextColumn get organizationId => text()();
  TextColumn get organizationCode => text()();
  TextColumn get organizationName => text()();
  TextColumn get organizationTimezone => text().withDefault(const Constant('Africa/Addis_Ababa'))();
  TextColumn get employeeNumber => text()();
  TextColumn get fullName => text()();
  TextColumn get branchId => text()();
  TextColumn get branchCode => text()();
  TextColumn get branchName => text()();
  TextColumn get workScheduleId => text()();
  TextColumn get workScheduleName => text()();
  TextColumn get status => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedBranchPolicies extends Table {
  TextColumn get id => text()();  // policyVersionId
  TextColumn get organizationId => text().withDefault(const Constant(''))();
  TextColumn get branchId => text()();
  TextColumn get branchCode => text()();
  TextColumn get branchName => text()();
  IntColumn get version => integer()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  IntColumn get radiusM => integer()();
  RealColumn get maxAccuracyM => real()();
  BoolColumn get requireSelfie => boolean().withDefault(const Constant(false))();
  TextColumn get effectiveFrom => text()();  // ISO8601
  TextColumn get effectiveUntil => text().nullable()();
  TextColumn get policyHash => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedScheduleVersions extends Table {
  TextColumn get id => text()();  // scheduleVersionId
  TextColumn get scheduleId => text()();
  TextColumn get scheduleName => text()();
  IntColumn get version => integer()();
  IntColumn get lateGraceMinutes => integer()();
  IntColumn get earlyLeaveGraceMinutes => integer()();
  TextColumn get effectiveFrom => text()();
  TextColumn get effectiveUntil => text().nullable()();
  TextColumn get daysJson => text()();  // JSON array of WorkScheduleDay
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class AttendanceEventTable extends Table {
  @override
  String get tableName => 'attendance_events';

  TextColumn get clientEventId => text()();  // UUID
  TextColumn get deviceId => text()();
  IntColumn get deviceSequence => integer()();
  TextColumn get organizationId => text().withDefault(const Constant(''))();
  TextColumn get employeeId => text()();
  TextColumn get eventType => text()();  // CLOCK_IN | CLOCK_OUT | BREAK_START | BREAK_END
  DateTimeColumn get occurredAt => dateTime()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracyM => real().nullable()();
  DateTimeColumn get locationTimestamp => dateTime().nullable()();
  TextColumn get locationPlatform => text().nullable()();
  TextColumn get mockLocationStatus => text().nullable()();
  TextColumn get geofenceOutcome => text().nullable()();
  TextColumn get verificationStatus => text().nullable()();
  BoolColumn get requiresEvidence => boolean().withDefault(const Constant(false))();
  TextColumn get policyVersionId => text()();
  TextColumn get contextTokenJti => text().nullable()();
  TextColumn get localStatus => text().withDefault(const Constant('PENDING'))();
  TextColumn get serverEventId => text().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get lastSyncError => text().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {clientEventId};
}

class CachedAttendanceContexts extends Table {
  TextColumn get jti => text()();  // context token identifier
  TextColumn get organizationId => text().withDefault(const Constant(''))();
  TextColumn get employeeId => text()();
  TextColumn get branchId => text()();
  TextColumn get policyVersionId => text()();
  TextColumn get scheduleVersionId => text()();
  DateTimeColumn get expiresAt => dateTime()();
  IntColumn get serverTimeOffsetMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {jti};
}

class DeviceMetadataTable extends Table {
  @override
  String get tableName => 'device_metadata';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class AttendanceEvidenceTable extends Table {
  @override
  String get tableName => 'attendance_evidence';

  TextColumn get clientEventId => text()();
  TextColumn get organizationId => text().withDefault(const Constant(''))();
  TextColumn get employeeId => text()();
  TextColumn get localFilePath => text()();
  TextColumn get mimeType => text().withDefault(const Constant('image/jpeg'))();
  IntColumn get byteLength => integer()();
  TextColumn get sha256Hex => text()();
  TextColumn get uploadStatus => text().withDefault(const Constant('PENDING'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get capturedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {clientEventId};
}

// ── Database ──────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [
  CachedEmployees,
  CachedBranchPolicies,
  CachedScheduleVersions,
  AttendanceEventTable,
  CachedAttendanceContexts,
  DeviceMetadataTable,
  AttendanceEvidenceTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.organizationId,
        );
        await m.addColumn(
          cachedAttendanceContexts,
          cachedAttendanceContexts.organizationId,
        );
        await m.addColumn(
          cachedBranchPolicies,
          cachedBranchPolicies.organizationId,
        );
      }
      if (from < 3) {
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.nextRetryAt,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.lastAttemptAt,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.lastSyncError,
        );
      }
      if (from < 4) {
        await m.addColumn(
          cachedBranchPolicies,
          cachedBranchPolicies.requireSelfie,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.locationTimestamp,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.locationPlatform,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.mockLocationStatus,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.geofenceOutcome,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.verificationStatus,
        );
        await m.addColumn(
          attendanceEventTable,
          attendanceEventTable.requiresEvidence,
        );
        await m.createTable(attendanceEvidenceTable);
      }
    },
  );

  // ── Device sequence (transactional, account-scoped) ───────────────────────
  static String _sequenceKey(String organizationId, String employeeId) =>
      'next_device_sequence_${organizationId}_$employeeId';

  Future<int> getAndIncrementSequence({
    required String organizationId,
    required String employeeId,
  }) =>
      transaction(() async {
        final key = _sequenceKey(organizationId, employeeId);
        final row = await (select(deviceMetadataTable)
              ..where((t) => t.key.equals(key)))
            .getSingleOrNull();

        int current;
        if (row != null) {
          current = int.tryParse(row.value) ?? 1;
        } else {
          // Migrate monotonically from any pre-v2 events for this employee
          final existingEvents = await (select(attendanceEventTable)
                ..where((t) =>
                    t.employeeId.equals(employeeId) &
                    (t.organizationId.equals(organizationId) |
                        t.organizationId.equals('')))
                ..orderBy([(t) => OrderingTerm.desc(t.deviceSequence)])
                ..limit(1))
              .get();
          current = existingEvents.isNotEmpty
              ? existingEvents.first.deviceSequence + 1
              : 1;
        }

        final next = current + 1;

        await into(deviceMetadataTable).insertOnConflictUpdate(
          DeviceMetadataTableCompanion(
            key: Value(key),
            value: Value(next.toString()),
          ),
        );

        return current;
      });

  // ── Attendance events ─────────────────────────────────────────────────────
  Expression<bool> _matchesOrg(
    GeneratedColumn<String> col,
    String? organizationId,
  ) {
    if (organizationId == null || organizationId.isEmpty) {
      return const Constant(true);
    }
    return col.equals(organizationId) | col.equals('');
  }

  Future<List<AttendanceEventTableData>> getPendingEvents(
    String employeeId, {
    String? organizationId,
  }) =>
      (select(attendanceEventTable)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId) &
                t.localStatus.isIn([
                  'PENDING',
                  'WAITING_FOR_PREVIOUS',
                  'AWAITING_EVIDENCE',
                  'RETRY_EXHAUSTED',
                ]))
            ..orderBy([(t) => OrderingTerm.asc(t.deviceSequence)]))
          .get();

  Future<List<AttendanceEventTableData>> getEligiblePendingEvents(
    String employeeId, {
    String? organizationId,
    required DateTime now,
    required int limit,
  }) =>
      (select(attendanceEventTable)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId) &
                t.localStatus.isIn([
                  'PENDING',
                  'WAITING_FOR_PREVIOUS',
                  'AWAITING_EVIDENCE',
                ]) &
                (t.nextRetryAt.isNull() | t.nextRetryAt.isSmallerOrEqualValue(now)))
            ..orderBy([(t) => OrderingTerm.asc(t.deviceSequence)])
            ..limit(limit))
          .get();

  Future<DateTime?> getNextScheduledRetryAt(
    String employeeId, {
    String? organizationId,
  }) async {
    final rows = await (select(attendanceEventTable)
          ..where((t) =>
              t.employeeId.equals(employeeId) &
              _matchesOrg(t.organizationId, organizationId) &
              t.localStatus.isIn([
                'PENDING',
                'WAITING_FOR_PREVIOUS',
                'AWAITING_EVIDENCE',
              ]) &
              t.nextRetryAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.asc(t.nextRetryAt)])
          ..limit(1))
        .get();
    return rows.firstOrNull?.nextRetryAt;
  }

  Future<List<AttendanceEventTableData>> getAllEventsForEmployee(
    String employeeId, {
    String? organizationId,
  }) =>
      (select(attendanceEventTable)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId))
            ..orderBy([(t) => OrderingTerm.asc(t.deviceSequence)]))
          .get();

  Future<int> resetExhaustedEventsForManualRetry(
    String employeeId, {
    String? organizationId,
  }) =>
      transaction(() async {
        final resetEvents = await (update(attendanceEventTable)
              ..where((t) =>
                  t.employeeId.equals(employeeId) &
                  _matchesOrg(t.organizationId, organizationId) &
                  t.localStatus.equals('RETRY_EXHAUSTED') &
                  (t.requiresEvidence.equals(false) | t.serverEventId.isNull())))
            .write(const AttendanceEventTableCompanion(
          localStatus: Value('PENDING'),
          retryCount: Value(0),
          nextRetryAt: Value(null),
          lastSyncError: Value(null),
          lastError: Value(null),
        ));

        final resetAwaiting = await (update(attendanceEventTable)
              ..where((t) =>
                  t.employeeId.equals(employeeId) &
                  _matchesOrg(t.organizationId, organizationId) &
                  t.localStatus.equals('RETRY_EXHAUSTED') &
                  t.requiresEvidence.equals(true) &
                  t.serverEventId.isNotNull()))
            .write(const AttendanceEventTableCompanion(
          localStatus: Value('AWAITING_EVIDENCE'),
          retryCount: Value(0),
          nextRetryAt: Value(null),
          lastSyncError: Value(null),
        ));

        await (update(attendanceEvidenceTable)
              ..where((t) =>
                  t.employeeId.equals(employeeId) &
                  _matchesOrg(t.organizationId, organizationId) &
                  t.uploadStatus.equals('FAILED')))
            .write(const AttendanceEvidenceTableCompanion(
          uploadStatus: Value('PENDING'),
          retryCount: Value(0),
          nextRetryAt: Value(null),
          lastError: Value(null),
        ));

        return resetEvents + resetAwaiting;
      });

  Future<void> scheduleEventRetry(
    String clientEventId, {
    required int retryCount,
    required DateTime? nextRetryAt,
    required DateTime lastAttemptAt,
    required String lastSyncError,
    String? status,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        retryCount: Value(retryCount),
        nextRetryAt: Value(nextRetryAt),
        lastAttemptAt: Value(lastAttemptAt),
        lastSyncError: Value(lastSyncError),
        lastError: Value(lastSyncError),
        localStatus: status != null ? Value(status) : const Value.absent(),
      ));

  Future<void> markEventSynced(
    String clientEventId, {
    String? serverEventId,
    String? reasonCode,
    required DateTime attemptedAt,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        localStatus: const Value('SYNCED'),
        serverEventId:
            serverEventId != null ? Value(serverEventId) : const Value.absent(),
        lastError: Value(reasonCode),
        lastSyncError: const Value(null),
        lastAttemptAt: Value(attemptedAt),
        nextRetryAt: const Value(null),
      ));

  Future<void> markEventRejected(
    String clientEventId, {
    required String reasonCode,
    required DateTime attemptedAt,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        localStatus: const Value('REJECTED'),
        lastError: Value(reasonCode),
        lastSyncError: Value(reasonCode),
        lastAttemptAt: Value(attemptedAt),
        nextRetryAt: const Value(null),
      ));

  Future<void> markEventWaitingForPrevious(
    String clientEventId, {
    required String reasonCode,
    required DateTime attemptedAt,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        localStatus: const Value('WAITING_FOR_PREVIOUS'),
        lastError: Value(reasonCode),
        lastSyncError: Value(reasonCode),
        lastAttemptAt: Value(attemptedAt),
      ));

  Future<List<AttendanceEventTableData>> getTodayEvents(
    String employeeId,
    DateTime workDateStart,
    DateTime workDateEnd, {
    String? organizationId,
  }) =>
      (select(attendanceEventTable)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId) &
                t.occurredAt.isBiggerOrEqualValue(workDateStart) &
                t.occurredAt.isSmallerOrEqualValue(workDateEnd))
            ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
          .get();

  Future<Set<String>> getPendingContextJtis(
    String employeeId, {
    String? organizationId,
  }) async {
    final pending = await getPendingEvents(
      employeeId,
      organizationId: organizationId,
    );
    return pending
        .map((e) => e.contextTokenJti)
        .whereType<String>()
        .toSet();
  }

  Future<void> updateEventStatus(
    String clientEventId, {
    required String status,
    String? serverEventId,
    String? lastError,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        localStatus: Value(status),
        serverEventId:
            serverEventId != null ? Value(serverEventId) : const Value.absent(),
        lastError:
            lastError != null ? Value(lastError) : const Value.absent(),
      ));

  Future<void> incrementRetryCount(
    String clientEventId, {
    String? lastError,
  }) async {
    final existing = await (select(attendanceEventTable)
          ..where((t) => t.clientEventId.equals(clientEventId)))
        .getSingleOrNull();
    if (existing == null) return;
    await (update(attendanceEventTable)
          ..where((t) => t.clientEventId.equals(clientEventId)))
        .write(AttendanceEventTableCompanion(
      retryCount: Value(existing.retryCount + 1),
      lastError: lastError != null ? Value(lastError) : const Value.absent(),
    ));
  }

  // ── Cached employee ───────────────────────────────────────────────────────
  Future<CachedEmployee?> getCachedEmployee(String employeeId) =>
      (select(cachedEmployees)..where((t) => t.id.equals(employeeId)))
          .getSingleOrNull();

  // ── Cached policy ─────────────────────────────────────────────────────────
  Future<CachedBranchPolicy?> getActivePolicyForBranch(
    String branchId, {
    String? organizationId,
  }) =>
      (select(cachedBranchPolicies)
            ..where((t) =>
                t.branchId.equals(branchId) &
                _matchesOrg(t.organizationId, organizationId))
            ..orderBy([(t) => OrderingTerm.desc(t.version)])
            ..limit(1))
          .getSingleOrNull();

  // ── Context ───────────────────────────────────────────────────────────────
  Future<CachedAttendanceContext?> getLatestContext(
    String employeeId, {
    String? organizationId,
  }) =>
      (select(cachedAttendanceContexts)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId))
            ..orderBy([(t) => OrderingTerm.desc(t.cachedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<String>> getContextJtisForEmployee(String employeeId) async {
    final rows = await (select(cachedAttendanceContexts)
          ..where((t) => t.employeeId.equals(employeeId)))
        .get();
    return rows.map((r) => r.jti).toList();
  }

  Future<void> markEventAwaitingEvidence(
    String clientEventId, {
    String? serverEventId,
    String? reasonCode,
    required DateTime attemptedAt,
  }) =>
      (update(attendanceEventTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEventTableCompanion(
        localStatus: const Value('AWAITING_EVIDENCE'),
        serverEventId:
            serverEventId != null ? Value(serverEventId) : const Value.absent(),
        lastError: reasonCode != null ? Value(reasonCode) : const Value.absent(),
        lastSyncError: const Value(null),
        lastAttemptAt: Value(attemptedAt),
        nextRetryAt: const Value(null),
      ));

  Future<AttendanceEvidenceTableData?> getEvidenceForEvent(
    String clientEventId, {
    String? employeeId,
    String? organizationId,
  }) =>
      (select(attendanceEvidenceTable)
            ..where((t) =>
                t.clientEventId.equals(clientEventId) &
                (employeeId != null
                    ? t.employeeId.equals(employeeId)
                    : const Constant(true)) &
                (organizationId != null && organizationId.isNotEmpty
                    ? (t.organizationId.equals(organizationId) |
                        t.organizationId.equals(''))
                    : const Constant(true))))
          .getSingleOrNull();

  Future<List<AttendanceEvidenceTableData>> getPendingEvidenceForEmployee(
    String employeeId, {
    String? organizationId,
  }) =>
      (select(attendanceEvidenceTable)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                _matchesOrg(t.organizationId, organizationId) &
                t.uploadStatus.isIn(['PENDING', 'FAILED'])))
          .get();

  Future<void> scheduleEvidenceRetry(
    String clientEventId, {
    required int retryCount,
    required DateTime? nextRetryAt,
    required String lastError,
    String uploadStatus = 'FAILED',
  }) =>
      (update(attendanceEvidenceTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(AttendanceEvidenceTableCompanion(
        uploadStatus: Value(uploadStatus),
        retryCount: Value(retryCount),
        nextRetryAt: Value(nextRetryAt),
        lastError: Value(lastError),
      ));

  Future<void> markEvidenceUploaded(String clientEventId) =>
      (update(attendanceEvidenceTable)
            ..where((t) => t.clientEventId.equals(clientEventId)))
          .write(const AttendanceEvidenceTableCompanion(
        uploadStatus: Value('UPLOADED'),
        nextRetryAt: Value(null),
        lastError: Value(null),
      ));

  Future<void> deleteUnreferencedContexts(
    String employeeId, {
    Set<String> keepJtis = const {},
  }) =>
      (delete(cachedAttendanceContexts)
            ..where((t) =>
                t.employeeId.equals(employeeId) &
                (keepJtis.isEmpty
                    ? const Constant(true)
                    : t.jti.isNotIn(keepJtis))))
          .go();
}

LazyDatabase _openConnection() => LazyDatabase(() async {
  return driftDatabase(name: 'fieldops.db');
});
