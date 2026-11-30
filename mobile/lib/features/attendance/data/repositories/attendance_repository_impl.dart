import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/sync/retry_policy.dart';
import '../../../../core/sync/sync_status.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/services/attendance_state_machine.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl({
    required AppDatabase database,
    required AttendanceRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
    required ConnectivityService connectivityService,
    EvidenceStorageService? evidenceStorage,
    RetryPolicy? retryPolicy,
    DateTime Function()? nowProvider,
    int batchSize = AppConfig.syncBatchSize,
    Uuid? uuid,
  })  : _db = database,
        _remote = remoteDataSource,
        _storage = secureStorage,
        _connectivity = connectivityService,
        _evidenceStorage = evidenceStorage ??
            EvidenceStorageService(secureStorage: secureStorage),
        _retryPolicy = retryPolicy ?? RetryPolicy(),
        _now = nowProvider ?? (() => DateTime.now().toUtc()),
        _batchSize = batchSize,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final AttendanceRemoteDataSource _remote;
  final SecureStorageService _storage;
  final ConnectivityService _connectivity;
  final EvidenceStorageService _evidenceStorage;
  final RetryPolicy _retryPolicy;
  final DateTime Function() _now;
  final int _batchSize;
  final Uuid _uuid;

  @override
  Future<BranchPolicyEntity> ensureContext({bool forceRefresh = false}) async {
    final identity = await _getCurrentIdentity();
    final cachedEmployee = identity?.employeeId;
    final cachedOrg = identity?.organizationId;

    if (!forceRefresh && cachedEmployee != null) {
      final ctx = await _db.getLatestContext(
        cachedEmployee,
        organizationId: cachedOrg,
      );
      if (ctx != null && DateTime.now().isBefore(ctx.expiresAt)) {
        final policy = await _db.getActivePolicyForBranch(
          ctx.branchId,
          organizationId: cachedOrg,
        );
        final token = await _storage.getContextToken(
          ctx.jti,
          employeeId: cachedEmployee,
        );
        if (policy != null && token != null) {
          return _mapPolicy(policy, ctx.expiresAt, ctx.scheduleVersionId);
        }
      }
    }

    final connected = await _connectivity.isConnected;
    if (!connected) {
      if (cachedEmployee != null) {
        final ctx = await _db.getLatestContext(
          cachedEmployee,
          organizationId: cachedOrg,
        );
        if (ctx != null && DateTime.now().isBefore(ctx.expiresAt)) {
          final policy = await _db.getActivePolicyForBranch(
            ctx.branchId,
            organizationId: cachedOrg,
          );
          final token = await _storage.getContextToken(
            ctx.jti,
            employeeId: cachedEmployee,
          );
          if (policy != null && token != null) {
            return _mapPolicy(policy, ctx.expiresAt, ctx.scheduleVersionId);
          }
        }
      }
      throw const AttendanceException(
        message: 'No cached branch policy available while offline. Connect to internet first.',
        code: 'NO_OFFLINE_CONTEXT',
      );
    }

    final data = await _remote.getContext();
    final empMap = data['employee'] as Map<String, dynamic>;
    final branchMap = data['branch'] as Map<String, dynamic>;
    final policyMap = data['policy'] as Map<String, dynamic>;
    final scheduleMap = data['schedule'] as Map<String, dynamic>;

    final employeeId = empMap['id'] as String;
    final organizationId =
        (empMap['organizationId'] as String?) ?? cachedOrg ?? '';
    final branchId = branchMap['id'] as String;
    final policyVersionId = policyMap['policyVersionId'] as String;
    final scheduleVersionId = scheduleMap['versionId'] as String;
    final contextToken = data['contextToken'] as String;
    final expiresAt = DateTime.parse(data['expiresAt'] as String);
    final serverTime = DateTime.parse(data['serverTime'] as String);
    final offsetMs = serverTime.difference(DateTime.now().toUtc()).inMilliseconds;

    final claims = _decodeJwtPayload(contextToken);
    final jti = (claims['jti'] as String?) ?? '${policyVersionId}_${expiresAt.millisecondsSinceEpoch}';

    await _storage.saveContextToken(
      jti,
      contextToken,
      employeeId: employeeId,
    );

    await _db.into(_db.cachedBranchPolicies).insertOnConflictUpdate(
          CachedBranchPoliciesCompanion.insert(
            id: policyVersionId,
            organizationId: Value(organizationId),
            branchId: branchId,
            branchCode: branchMap['code'] as String,
            branchName: branchMap['name'] as String,
            version: 1,
            latitude: (policyMap['latitude'] as num).toDouble(),
            longitude: (policyMap['longitude'] as num).toDouble(),
            radiusM: (policyMap['geofenceRadiusMeters'] as num).toInt(),
            maxAccuracyM: (policyMap['maxGpsAccuracyMeters'] as num).toDouble(),
            requireSelfie: Value((policyMap['requireSelfie'] as bool?) ?? false),
            effectiveFrom: serverTime.toIso8601String(),
            policyHash: policyMap['policyHash'] as String,
            cachedAt: DateTime.now().toUtc(),
          ),
        );

    await _db.into(_db.cachedAttendanceContexts).insertOnConflictUpdate(
          CachedAttendanceContextsCompanion.insert(
            jti: jti,
            organizationId: Value(organizationId),
            employeeId: employeeId,
            branchId: branchId,
            policyVersionId: policyVersionId,
            scheduleVersionId: scheduleVersionId,
            expiresAt: expiresAt,
            serverTimeOffsetMs: Value(offsetMs),
            cachedAt: DateTime.now().toUtc(),
          ),
        );

    return BranchPolicyEntity(
      policyVersionId: policyVersionId,
      branchId: branchId,
      branchName: branchMap['name'] as String,
      latitude: (policyMap['latitude'] as num).toDouble(),
      longitude: (policyMap['longitude'] as num).toDouble(),
      geofenceRadiusMeters: (policyMap['geofenceRadiusMeters'] as num).toInt(),
      maxGpsAccuracyMeters: (policyMap['maxGpsAccuracyMeters'] as num).toDouble(),
      policyHash: policyMap['policyHash'] as String,
      expiresAt: expiresAt,
      scheduleVersionId: scheduleVersionId,
      requireSelfie: (policyMap['requireSelfie'] as bool?) ?? false,
    );
  }

  @override
  Future<BranchPolicyEntity?> getCachedPolicy(String branchId) async {
    final identity = await _getCurrentIdentity();
    final policy = await _db.getActivePolicyForBranch(
      branchId,
      organizationId: identity?.organizationId,
    );
    if (policy == null) return null;
    final ctx = identity != null
        ? await _db.getLatestContext(
            identity.employeeId,
            organizationId: identity.organizationId,
          )
        : null;
    return _mapPolicy(
      policy,
      ctx?.expiresAt ?? DateTime.now().add(const Duration(hours: 24)),
      ctx?.scheduleVersionId,
    );
  }

  @override
  Future<AttendanceSessionSummary> getTodaySession(
    String employeeId, {
    bool refreshRemote = true,
  }) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity?.organizationId
        : null;

    final nowLocal = DateTime.now();
    final dayStart = DateTime(nowLocal.year, nowLocal.month, nowLocal.day).toUtc();
    final dayEnd = dayStart.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));

    var localRows = await _db.getTodayEvents(
      employeeId,
      dayStart,
      dayEnd,
      organizationId: orgId,
    );
    final localEvents = localRows.map(_mapRow).toList();

    Map<String, dynamic>? remoteToday;
    final isCurrentUser = identity?.employeeId == employeeId;
    if (isCurrentUser && refreshRemote && await _connectivity.isConnected) {
      try {
        remoteToday = await _remote.getToday();
      } catch (_) {
        // Fall back gracefully to local data
      }
    }

    // If local DB has no events for today but server has synced events, show server summary merged with local
    final pendingCount = localEvents
        .where((e) =>
            e.localStatus == LocalSyncStatus.pending ||
            e.localStatus == LocalSyncStatus.waitingForPrevious ||
            e.localStatus == LocalSyncStatus.awaitingEvidence)
        .length;
    final rejectedCount = localEvents.where((e) => e.localStatus == LocalSyncStatus.rejected).length;

    if (localEvents.isEmpty && remoteToday != null) {
      final serverEvents = (remoteToday['events'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map((e) => AttendanceEventEntity(
                clientEventId: e['id'] as String,
                deviceId: '',
                deviceSequence: 0,
                employeeId: employeeId,
                eventType: AttendanceEventTypeX.fromApiValue(e['eventType'] as String),
                occurredAt: DateTime.parse(e['occurredAt'] as String),
                policyVersionId: '',
                localStatus: (e['outcome'] == 'REJECTED')
                    ? LocalSyncStatus.rejected
                    : LocalSyncStatus.synced,
                serverEventId: e['id'] as String,
                retryCount: 0,
                lastError: e['reasonCode'] as String?,
                createdAt: DateTime.parse(e['occurredAt'] as String),
              ))
          .toList();

      return AttendanceSessionSummary(
        state: _parseState(remoteToday['currentState'] as String?),
        clockInAt: remoteToday['clockInAt'] != null
            ? DateTime.parse(remoteToday['clockInAt'] as String)
            : null,
        clockOutAt: remoteToday['clockOutAt'] != null
            ? DateTime.parse(remoteToday['clockOutAt'] as String)
            : null,
        workingDuration: Duration(seconds: (remoteToday['workingSeconds'] as num?)?.toInt() ?? 0),
        breakDuration: Duration(seconds: (remoteToday['breakSeconds'] as num?)?.toInt() ?? 0),
        events: serverEvents,
        pendingCount: 0,
        rejectedCount: serverEvents.where((e) => e.isRejected).length,
      );
    }

    final activeLocal = localEvents.where((e) => !e.isRejected).toList();
    final state = _deriveState(activeLocal);
    final clockInAt = activeLocal
        .where((e) => e.eventType == AttendanceEventType.clockIn)
        .map((e) => e.occurredAt)
        .firstOrNull;
    final clockOutAt = activeLocal
        .where((e) => e.eventType == AttendanceEventType.clockOut)
        .map((e) => e.occurredAt)
        .lastOrNull;
    final durations = _computeDurations(activeLocal);

    return AttendanceSessionSummary(
      state: state,
      clockInAt: clockInAt,
      clockOutAt: clockOutAt,
      workingDuration: durations.working,
      breakDuration: durations.breaks,
      events: localEvents,
      pendingCount: pendingCount,
      rejectedCount: rejectedCount,
    );
  }

  @override
  Future<AttendanceEventEntity> recordEvent({
    required String employeeId,
    required AttendanceEventType type,
    double? latitude,
    double? longitude,
    double? accuracyM,
    DateTime? locationTimestamp,
    String? locationPlatform,
    String? mockLocationStatus,
    String? geofenceOutcome,
    String? verificationStatus,
    String? securityReasonCode,
    SelfieEvidenceAttachment? selfieEvidence,
  }) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity!.organizationId
        : '';

    var ctx = await _db.getLatestContext(employeeId, organizationId: orgId);
    if (ctx == null || DateTime.now().isAfter(ctx.expiresAt)) {
      await ensureContext(forceRefresh: true);
      ctx = await _db.getLatestContext(employeeId, organizationId: orgId);
    }
    if (ctx == null) {
      throw const AttendanceException(
        message: 'Unable to obtain attendance context.',
        code: 'NO_CONTEXT',
      );
    }

    final resolvedOrgId =
        ctx.organizationId.isNotEmpty ? ctx.organizationId : orgId;
    final deviceId = await _storage.getOrCreateInstallationId();
    final clientEventId = _uuid.v4();
    final nowUtc = DateTime.now().toUtc();
    final adjustedOccurredAt = nowUtc.add(Duration(milliseconds: ctx.serverTimeOffsetMs));

    await _db.transaction(() async {
      final seq = await _db.getAndIncrementSequence(
        organizationId: resolvedOrgId,
        employeeId: employeeId,
      );

      await _db.into(_db.attendanceEventTable).insert(
            AttendanceEventTableCompanion.insert(
              clientEventId: clientEventId,
              deviceId: deviceId,
              deviceSequence: seq,
              organizationId: Value(resolvedOrgId),
              employeeId: employeeId,
              eventType: type.apiValue,
              occurredAt: adjustedOccurredAt,
              latitude: Value(latitude),
              longitude: Value(longitude),
              accuracyM: Value(accuracyM),
              locationTimestamp: Value(locationTimestamp?.toUtc()),
              locationPlatform: Value(locationPlatform),
              mockLocationStatus: Value(mockLocationStatus),
              geofenceOutcome: Value(geofenceOutcome),
              verificationStatus: Value(verificationStatus),
              requiresEvidence: Value(selfieEvidence != null),
              policyVersionId: ctx!.policyVersionId,
              contextTokenJti: Value(ctx.jti),
              localStatus: const Value('PENDING'),
              lastError: Value(securityReasonCode),
              createdAt: nowUtc,
            ),
          );

      if (selfieEvidence != null) {
        await _db.into(_db.attendanceEvidenceTable).insert(
              AttendanceEvidenceTableCompanion.insert(
                clientEventId: clientEventId,
                organizationId: Value(resolvedOrgId),
                employeeId: employeeId,
                localFilePath: selfieEvidence.localFilePath,
                mimeType: Value(selfieEvidence.mimeType),
                byteLength: selfieEvidence.byteLength,
                sha256Hex: selfieEvidence.sha256Hex,
                uploadStatus: const Value('PENDING'),
                capturedAt: selfieEvidence.capturedAt.toUtc(),
                createdAt: nowUtc,
              ),
            );
      }
    });

    final row = await (_db.select(_db.attendanceEventTable)
          ..where((t) => t.clientEventId.equals(clientEventId)))
        .getSingle();
    return _mapRow(row);
  }

  @override
  Future<SyncBatchResult> syncPendingEvents(String employeeId) async {
    if (!await _connectivity.isConnected) {
      return const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
      );
    }

    var totalSubmitted = 0;
    var totalAccepted = 0;
    var totalDuplicate = 0;
    var totalRejected = 0;
    var totalWaiting = 0;
    var totalExhausted = 0;
    var authPaused = false;
    DateTime? earliestNextRetryAt;
    String? lastError;

    while (true) {
      final activeIdentity = await _getCurrentIdentity();
      final accessToken = await _storage.getAccessToken();
      if (activeIdentity == null ||
          activeIdentity.employeeId != employeeId ||
          accessToken == null) {
        break;
      }

      final now = _now();
      final batch = await _db.getEligiblePendingEvents(
        employeeId,
        organizationId: activeIdentity.organizationId,
        now: now,
        limit: _batchSize,
      );
      if (batch.isEmpty) {
        break;
      }

      final payload = <Map<String, dynamic>>[];
      final submittedRows = <AttendanceEventTableData>[];
      final evidenceQueue = <AttendanceEventTableData>[];
      final duplicateIds = <String>{};

      for (final row in batch) {
        if (row.localStatus == 'AWAITING_EVIDENCE') {
          evidenceQueue.add(row);
          continue;
        }
        final jti = row.contextTokenJti;
        final token = jti != null
            ? await _storage.getContextToken(jti, employeeId: employeeId)
            : null;
        if (token == null) {
          totalRejected++;
          await _db.markEventRejected(
            row.clientEventId,
            reasonCode: 'MISSING_CONTEXT_TOKEN',
            attemptedAt: now,
          );
          continue;
        }
        submittedRows.add(row);
        payload.add({
          'clientEventId': row.clientEventId,
          'deviceSequence': row.deviceSequence,
          'eventType': row.eventType,
          'occurredAt': row.occurredAt.toUtc().toIso8601String(),
          if (row.latitude != null) 'latitude': row.latitude,
          if (row.longitude != null) 'longitude': row.longitude,
          if (row.accuracyM != null) 'accuracyM': row.accuracyM,
          if (row.locationTimestamp != null)
            'locationTimestamp': row.locationTimestamp!.toUtc().toIso8601String(),
          if (row.locationPlatform != null) 'platform': row.locationPlatform,
          if (row.mockLocationStatus != null)
            'mockLocationStatus': row.mockLocationStatus,
          if (row.geofenceOutcome != null)
            'geofenceOutcome': row.geofenceOutcome,
          if (row.verificationStatus != null)
            'verificationStatus': row.verificationStatus,
          'contextToken': token,
        });
      }

      final attemptTime = _now();
      var blockedByPrevious = false;
      var stopSyncLoop = false;

      if (payload.isNotEmpty) {
        // Re-verify session ownership right before network submission to prevent
        // submitting one employee's events with another employee's credentials.
        final recheckIdentity = await _getCurrentIdentity();
        final recheckToken = await _storage.getAccessToken();
        if (recheckIdentity == null ||
            recheckIdentity.employeeId != employeeId ||
            recheckToken == null) {
          break;
        }

        totalSubmitted += payload.length;
        final submittedById = {
          for (final r in submittedRows) r.clientEventId: r,
        };

        try {
          final results = await _remote.syncEvents(payload);

          for (final res in results) {
            final clientEventId = res['clientEventId'] as String;
            final outcome = res['outcome'] as String;
            final reasonCode = res['reasonCode'] as String?;
            final eventId = res['eventId'] as String?;
            final submittedRow = submittedById[clientEventId];

            if (outcome == 'ACCEPTED' ||
                outcome == 'LOCATION_UNCERTAIN' ||
                outcome == 'DUPLICATE') {
              if (submittedRow?.requiresEvidence == true) {
                if (outcome == 'DUPLICATE') {
                  duplicateIds.add(clientEventId);
                }
                final preservedReason = outcome == 'LOCATION_UNCERTAIN'
                    ? (reasonCode ?? 'LOCATION_UNCERTAIN')
                    : (outcome == 'DUPLICATE' ? submittedRow?.lastError : reasonCode);
                await _db.markEventAwaitingEvidence(
                  clientEventId,
                  serverEventId: eventId,
                  reasonCode: preservedReason,
                  attemptedAt: attemptTime,
                );
                final updatedRow = await (_db.select(_db.attendanceEventTable)
                      ..where((t) => t.clientEventId.equals(clientEventId)))
                    .getSingleOrNull();
                if (updatedRow != null) {
                  evidenceQueue.add(updatedRow);
                }
              } else if (outcome == 'DUPLICATE') {
                totalDuplicate++;
                await _db.markEventSynced(
                  clientEventId,
                  serverEventId: eventId,
                  attemptedAt: attemptTime,
                );
              } else {
                totalAccepted++;
                await _db.markEventSynced(
                  clientEventId,
                  serverEventId: eventId,
                  reasonCode: outcome == 'LOCATION_UNCERTAIN'
                      ? (reasonCode ?? 'LOCATION_UNCERTAIN')
                      : reasonCode,
                  attemptedAt: attemptTime,
                );
              }
            } else if (reasonCode == 'WAITING_FOR_PREVIOUS_EVENT') {
              totalWaiting++;
              blockedByPrevious = true;
              await _db.markEventWaitingForPrevious(
                clientEventId,
                reasonCode: reasonCode!,
                attemptedAt: attemptTime,
              );
            } else {
              totalRejected++;
              await _db.markEventRejected(
                clientEventId,
                reasonCode: reasonCode ?? outcome,
                attemptedAt: attemptTime,
              );
            }
          }

          await cleanupSessionContextTokens(employeeId);
        } on ApiException catch (e) {
          if (e.isCancelled) {
            break;
          }
          if (e is UnauthorizedException) {
            authPaused = true;
            lastError = e.message;
            break;
          }
          if (e.isRetryable) {
            lastError = e.message;
            for (final row in submittedRows) {
              final retryOutcome = await _recordRetryFailure(
                row,
                errorLabel: e.code ?? e.message,
                attemptTime: attemptTime,
                retryAfter: e.retryAfter,
                statusOverride: row.localStatus,
              );
              if (retryOutcome.exhausted) totalExhausted++;
              if (retryOutcome.nextRetryAt != null &&
                  (earliestNextRetryAt == null ||
                      retryOutcome.nextRetryAt!.isBefore(earliestNextRetryAt))) {
                earliestNextRetryAt = retryOutcome.nextRetryAt;
              }
            }
            break;
          }
          // Permanent 4xx validation/client failure
          lastError = e.message;
          for (final row in submittedRows) {
            totalRejected++;
            await _db.markEventRejected(
              row.clientEventId,
              reasonCode: e.code ?? e.message,
              attemptedAt: attemptTime,
            );
          }
          await cleanupSessionContextTokens(employeeId);
          stopSyncLoop = true;
        } catch (e) {
          lastError = e.toString();
          for (final row in submittedRows) {
            final retryOutcome = await _recordRetryFailure(
              row,
              errorLabel: lastError,
              attemptTime: attemptTime,
              statusOverride: row.localStatus,
            );
            if (retryOutcome.exhausted) totalExhausted++;
            if (retryOutcome.nextRetryAt != null &&
                (earliestNextRetryAt == null ||
                    retryOutcome.nextRetryAt!.isBefore(earliestNextRetryAt))) {
              earliestNextRetryAt = retryOutcome.nextRetryAt;
            }
          }
          break;
        }
      }

      // Phase 2: Upload encrypted selfie evidence before marking evidence-backed events SYNCED.
      for (final row in evidenceQueue) {
        final uploadIdentity = await _getCurrentIdentity();
        final uploadToken = await _storage.getAccessToken();
        if (uploadIdentity == null ||
            uploadIdentity.employeeId != employeeId ||
            uploadToken == null) {
          stopSyncLoop = true;
          break;
        }

        final effectiveOrgId = uploadIdentity.organizationId.isNotEmpty
            ? uploadIdentity.organizationId
            : row.organizationId;

        final evidenceRow = await _db.getEvidenceForEvent(
          row.clientEventId,
          employeeId: employeeId,
          organizationId: effectiveOrgId,
        );
        if (evidenceRow == null) {
          totalRejected++;
          await _db.markEventRejected(
            row.clientEventId,
            reasonCode: 'MISSING_EVIDENCE',
            attemptedAt: attemptTime,
          );
          continue;
        }

        if (evidenceRow.uploadStatus == 'UPLOADED') {
          await _evidenceStorage.deleteLocalEvidence(evidenceRow.localFilePath);
          if (duplicateIds.contains(row.clientEventId)) {
            totalDuplicate++;
          } else {
            totalAccepted++;
          }
          await _db.markEventSynced(
            row.clientEventId,
            serverEventId: row.serverEventId,
            reasonCode: row.lastError,
            attemptedAt: attemptTime,
          );
          continue;
        }

        if (row.localStatus == 'AWAITING_EVIDENCE') {
          totalSubmitted++;
        }

        try {
          final decryptedBytes = await _evidenceStorage.readDecryptedSelfie(
            organizationId: effectiveOrgId,
            employeeId: employeeId,
            localFilePath: evidenceRow.localFilePath,
          );
          await _remote.uploadEvidence(
            clientEventId: row.clientEventId,
            imageBytes: decryptedBytes,
            mimeType: evidenceRow.mimeType,
            capturedAt: evidenceRow.capturedAt,
          );
          // Delete local encrypted image ONLY after server confirms storage.
          await _evidenceStorage.deleteLocalEvidence(evidenceRow.localFilePath);
          await _db.markEvidenceUploaded(row.clientEventId);
          if (duplicateIds.contains(row.clientEventId)) {
            totalDuplicate++;
          } else {
            totalAccepted++;
          }
          await _db.markEventSynced(
            row.clientEventId,
            serverEventId: row.serverEventId,
            reasonCode: row.lastError,
            attemptedAt: attemptTime,
          );
        } on ApiException catch (e) {
          if (e.isCancelled) {
            stopSyncLoop = true;
            break;
          }
          if (e is UnauthorizedException) {
            authPaused = true;
            lastError = e.message;
            stopSyncLoop = true;
            break;
          }
          if (e.isRetryable) {
            lastError = e.message;
            final retryOutcome = await _recordRetryFailure(
              row,
              errorLabel: e.code ?? e.message,
              attemptTime: attemptTime,
              retryAfter: e.retryAfter,
              statusOverride: 'AWAITING_EVIDENCE',
            );
            await _db.scheduleEvidenceRetry(
              row.clientEventId,
              retryCount: evidenceRow.retryCount + 1,
              nextRetryAt: retryOutcome.nextRetryAt,
              lastError: e.code ?? e.message,
              uploadStatus: 'FAILED',
            );
            if (retryOutcome.exhausted) totalExhausted++;
            if (retryOutcome.nextRetryAt != null &&
                (earliestNextRetryAt == null ||
                    retryOutcome.nextRetryAt!.isBefore(earliestNextRetryAt))) {
              earliestNextRetryAt = retryOutcome.nextRetryAt;
            }
            stopSyncLoop = true;
            break;
          }
          // Preserve local evidence even on permanent 4xx rejection; do not mark synced.
          lastError = e.message;
          totalRejected++;
          await _db.scheduleEvidenceRetry(
            row.clientEventId,
            retryCount: evidenceRow.retryCount + 1,
            nextRetryAt: null,
            lastError: e.code ?? e.message,
            uploadStatus: 'FAILED',
          );
          await _db.markEventRejected(
            row.clientEventId,
            reasonCode: e.code ?? e.message,
            attemptedAt: attemptTime,
          );
          stopSyncLoop = true;
          break;
        } catch (e) {
          lastError = e.toString();
          final retryOutcome = await _recordRetryFailure(
            row,
            errorLabel: lastError,
            attemptTime: attemptTime,
            statusOverride: 'AWAITING_EVIDENCE',
          );
          await _db.scheduleEvidenceRetry(
            row.clientEventId,
            retryCount: evidenceRow.retryCount + 1,
            nextRetryAt: retryOutcome.nextRetryAt,
            lastError: lastError,
            uploadStatus: 'FAILED',
          );
          if (retryOutcome.exhausted) totalExhausted++;
          if (retryOutcome.nextRetryAt != null &&
              (earliestNextRetryAt == null ||
                  retryOutcome.nextRetryAt!.isBefore(earliestNextRetryAt))) {
            earliestNextRetryAt = retryOutcome.nextRetryAt;
          }
          stopSyncLoop = true;
          break;
        }
      }

      if (stopSyncLoop || blockedByPrevious || batch.length < _batchSize) {
        break;
      }
    }

    return SyncBatchResult(
      submitted: totalSubmitted,
      accepted: totalAccepted,
      duplicate: totalDuplicate,
      rejected: totalRejected,
      waitingForPrevious: totalWaiting,
      authPaused: authPaused,
      exhausted: totalExhausted,
      nextRetryAt: earliestNextRetryAt,
      lastError: lastError,
    );
  }

  @override
  Future<int> resetExhaustedEventsForRetry(String employeeId) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity?.organizationId
        : null;
    return _db.resetExhaustedEventsForManualRetry(
      employeeId,
      organizationId: orgId,
    );
  }

  @override
  Future<DateTime?> getNextScheduledRetryAt(String employeeId) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity?.organizationId
        : null;
    return _db.getNextScheduledRetryAt(employeeId, organizationId: orgId);
  }

  @override
  Future<SyncSnapshot> getSyncSnapshot(String employeeId) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity?.organizationId
        : null;
    final rows = await _db.getAllEventsForEmployee(
      employeeId,
      organizationId: orgId,
    );

    var pendingCount = 0;
    var waitingCount = 0;
    var syncedCount = 0;
    var rejectedCount = 0;
    var exhaustedCount = 0;
    DateTime? lastAttemptAt;
    DateTime? lastSuccessAt;
    DateTime? nextRetryAt;
    String? lastError;

    for (final r in rows) {
      switch (r.localStatus) {
        case 'PENDING':
        case 'AWAITING_EVIDENCE':
          pendingCount++;
        case 'WAITING_FOR_PREVIOUS':
          waitingCount++;
        case 'SYNCED':
          syncedCount++;
          if (r.lastAttemptAt != null &&
              (lastSuccessAt == null || r.lastAttemptAt!.isAfter(lastSuccessAt))) {
            lastSuccessAt = r.lastAttemptAt;
          }
        case 'REJECTED':
          rejectedCount++;
        case 'RETRY_EXHAUSTED':
          exhaustedCount++;
      }

      if (r.lastAttemptAt != null &&
          (lastAttemptAt == null || r.lastAttemptAt!.isAfter(lastAttemptAt))) {
        lastAttemptAt = r.lastAttemptAt;
        if (r.lastSyncError != null) {
          lastError = r.lastSyncError;
        }
      }
      if ((r.localStatus == 'PENDING' ||
              r.localStatus == 'WAITING_FOR_PREVIOUS' ||
              r.localStatus == 'AWAITING_EVIDENCE') &&
          r.nextRetryAt != null &&
          (nextRetryAt == null || r.nextRetryAt!.isBefore(nextRetryAt))) {
        nextRetryAt = r.nextRetryAt;
      }
    }

    final SyncStateKind kind;
    if (exhaustedCount > 0 || rejectedCount > 0) {
      kind = SyncStateKind.requiresAttention;
    } else if (pendingCount > 0 || waitingCount > 0) {
      kind = SyncStateKind.waitingToSync;
    } else if (syncedCount > 0) {
      kind = SyncStateKind.synced;
    } else {
      kind = SyncStateKind.idle;
    }

    return SyncSnapshot(
      state: kind,
      pendingCount: pendingCount,
      waitingForPreviousCount: waitingCount,
      syncedCount: syncedCount,
      rejectedCount: rejectedCount,
      retryExhaustedCount: exhaustedCount,
      lastAttemptAt: lastAttemptAt,
      lastSuccessAt: lastSuccessAt,
      lastError: lastError,
      nextRetryAt: nextRetryAt,
    );
  }

  @override
  Future<List<AttendanceHistorySession>> getHistory({
    int limit = 20,
    String? cursor,
  }) async {
    if (!await _connectivity.isConnected) return [];
    final data = await _remote.getHistory(limit: limit, cursor: cursor);
    final list = (data['sessions'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return list
        .map((s) => AttendanceHistorySession(
              id: s['id'] as String,
              workDate: s['workDate'] as String,
              status: s['status'] as String,
              clockInAt: s['clockInAt'] != null ? DateTime.parse(s['clockInAt'] as String) : null,
              clockOutAt: s['clockOutAt'] != null ? DateTime.parse(s['clockOutAt'] as String) : null,
              workingSeconds: (s['workingSeconds'] as num?)?.toInt() ?? 0,
              breakSeconds: (s['breakSeconds'] as num?)?.toInt() ?? 0,
              eventCount: (s['eventCount'] as num?)?.toInt() ?? 0,
            ))
        .toList();
  }

  @override
  Future<int> getPendingCount(String employeeId) async {
    final identity = await _getCurrentIdentity();
    final orgId = identity?.employeeId == employeeId
        ? identity?.organizationId
        : null;
    final pending = await _db.getPendingEvents(
      employeeId,
      organizationId: orgId,
    );
    return pending.length;
  }

  @override
  Future<void> cleanupSessionContextTokens(String employeeId) async {
    final keepJtis = await _db.getPendingContextJtis(employeeId);
    final allJtis = await _db.getContextJtisForEmployee(employeeId);
    for (final jti in allJtis) {
      if (!keepJtis.contains(jti)) {
        await _storage.deleteContextToken(jti, employeeId: employeeId);
      }
    }
    await _db.deleteUnreferencedContexts(employeeId, keepJtis: keepJtis);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Future<({bool exhausted, DateTime? nextRetryAt})> _recordRetryFailure(
    AttendanceEventTableData row, {
    required String errorLabel,
    required DateTime attemptTime,
    Duration? retryAfter,
    required String statusOverride,
  }) async {
    final nextCount = row.retryCount + 1;
    if (_retryPolicy.isExhausted(nextCount)) {
      await _db.scheduleEventRetry(
        row.clientEventId,
        retryCount: nextCount,
        nextRetryAt: null,
        lastAttemptAt: attemptTime,
        lastSyncError: errorLabel,
        status: 'RETRY_EXHAUSTED',
      );
      return (exhausted: true, nextRetryAt: null);
    }
    final delay = _retryPolicy.computeDelay(nextCount, retryAfter: retryAfter);
    final nextAt = attemptTime.add(delay);
    await _db.scheduleEventRetry(
      row.clientEventId,
      retryCount: nextCount,
      nextRetryAt: nextAt,
      lastAttemptAt: attemptTime,
      lastSyncError: errorLabel,
      status: statusOverride,
    );
    return (exhausted: false, nextRetryAt: nextAt);
  }

  Future<({String employeeId, String organizationId})?> _getCurrentIdentity() async {
    final raw = await _storage.getEmployeeJson();
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final empId = decoded['id'] as String?;
      if (empId == null) return null;
      final org = decoded['organization'] as Map<String, dynamic>?;
      final orgId = (org?['id'] as String?) ?? '';
      return (employeeId: empId, organizationId: orgId);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _decodeJwtPayload(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return {};
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return jsonDecode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  BranchPolicyEntity _mapPolicy(
    CachedBranchPolicy p,
    DateTime expiresAt,
    String? scheduleVersionId,
  ) =>
      BranchPolicyEntity(
        policyVersionId: p.id,
        branchId: p.branchId,
        branchName: p.branchName,
        latitude: p.latitude,
        longitude: p.longitude,
        geofenceRadiusMeters: p.radiusM,
        maxGpsAccuracyMeters: p.maxAccuracyM,
        policyHash: p.policyHash,
        expiresAt: expiresAt,
        scheduleVersionId: scheduleVersionId,
        requireSelfie: p.requireSelfie,
      );

  AttendanceEventEntity _mapRow(AttendanceEventTableData row) => AttendanceEventEntity(
        clientEventId: row.clientEventId,
        deviceId: row.deviceId,
        deviceSequence: row.deviceSequence,
        employeeId: row.employeeId,
        eventType: AttendanceEventTypeX.fromApiValue(row.eventType),
        occurredAt: row.occurredAt,
        latitude: row.latitude,
        longitude: row.longitude,
        accuracyM: row.accuracyM,
        locationTimestamp: row.locationTimestamp,
        locationPlatform: row.locationPlatform,
        mockLocationStatus: row.mockLocationStatus,
        geofenceOutcome: row.geofenceOutcome,
        verificationStatus: row.verificationStatus,
        requiresEvidence: row.requiresEvidence,
        policyVersionId: row.policyVersionId,
        contextTokenJti: row.contextTokenJti,
        localStatus: _parseLocalStatus(row.localStatus),
        serverEventId: row.serverEventId,
        retryCount: row.retryCount,
        nextRetryAt: row.nextRetryAt,
        lastAttemptAt: row.lastAttemptAt,
        lastSyncError: row.lastSyncError,
        lastError: row.lastError,
        createdAt: row.createdAt,
      );

  LocalSyncStatus _parseLocalStatus(String status) => switch (status) {
        'SYNCING' => LocalSyncStatus.syncing,
        'AWAITING_EVIDENCE' => LocalSyncStatus.awaitingEvidence,
        'SYNCED' => LocalSyncStatus.synced,
        'REJECTED' => LocalSyncStatus.rejected,
        'REQUIRES_REVIEW' => LocalSyncStatus.requiresReview,
        'WAITING_FOR_PREVIOUS' => LocalSyncStatus.waitingForPrevious,
        'RETRY_EXHAUSTED' => LocalSyncStatus.retryExhausted,
        _ => LocalSyncStatus.pending,
      };

  AttendanceSessionState _parseState(String? state) => switch (state) {
        'WORKING' => AttendanceSessionState.working,
        'ON_BREAK' => AttendanceSessionState.onBreak,
        'COMPLETED' => AttendanceSessionState.completed,
        _ => AttendanceSessionState.notStarted,
      };

  AttendanceSessionState _deriveState(List<AttendanceEventEntity> events) =>
      AttendanceStateMachine.deriveState(events);

  ({Duration working, Duration breaks}) _computeDurations(
    List<AttendanceEventEntity> events,
  ) =>
      AttendanceStateMachine.computeDurations(events);
}
