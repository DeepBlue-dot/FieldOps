import '../../../../core/sync/sync_status.dart';
import '../entities/attendance_entities.dart';

abstract interface class AttendanceRepository {
  /// Ensures a valid branch policy + context token is cached (fetching if online).
  Future<BranchPolicyEntity> ensureContext({bool forceRefresh = false});

  /// Returns cached branch policy if available.
  Future<BranchPolicyEntity?> getCachedPolicy(String branchId);

  /// Returns today's attendance session summary (merged local pending + server state).
  Future<AttendanceSessionSummary> getTodaySession(
    String employeeId, {
    bool refreshRemote = true,
  });

  /// Persists an attendance event (and optional selfie evidence) locally first.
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
  });

  /// Synchronizes all eligible pending local events in batches of [AppConfig.syncBatchSize]
  /// in ascending deviceSequence order.
  Future<SyncBatchResult> syncPendingEvents(String employeeId);

  /// Resets retry-exhausted events for [employeeId] back to PENDING for manual retry.
  Future<int> resetExhaustedEventsForRetry(String employeeId);

  /// Returns the earliest scheduled retry timestamp for [employeeId], if any.
  Future<DateTime?> getNextScheduledRetryAt(String employeeId);

  /// Returns current sync observability snapshot for [employeeId].
  Future<SyncSnapshot> getSyncSnapshot(String employeeId);

  /// Fetches recent attendance history from server (or empty list if offline).
  Future<List<AttendanceHistorySession>> getHistory({
    int limit = 20,
    String? cursor,
  });

  /// Returns count of unsynced local events.
  Future<int> getPendingCount(String employeeId);

  /// Cleans up cached context tokens for [employeeId] that are not referenced
  /// by any pending offline attendance events.
  Future<void> cleanupSessionContextTokens(String employeeId);
}
