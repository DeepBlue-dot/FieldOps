// Attendance domain entities

enum AttendanceSessionState {
  notStarted,
  working,
  onBreak,
  completed,
}

enum AttendanceEventType {
  clockIn,
  clockOut,
  breakStart,
  breakEnd,
}

enum LocalSyncStatus {
  pending,
  syncing,
  awaitingEvidence,
  synced,
  rejected,
  requiresReview,
  waitingForPrevious,
  retryExhausted,
}

class SelfieEvidenceAttachment {
  const SelfieEvidenceAttachment({
    required this.localFilePath,
    required this.mimeType,
    required this.byteLength,
    required this.sha256Hex,
    required this.capturedAt,
  });

  final String localFilePath;
  final String mimeType;
  final int byteLength;
  final String sha256Hex;
  final DateTime capturedAt;
}

class AttendanceEventEntity {
  const AttendanceEventEntity({
    required this.clientEventId,
    required this.deviceId,
    required this.deviceSequence,
    required this.employeeId,
    required this.eventType,
    required this.occurredAt,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.locationTimestamp,
    this.locationPlatform,
    this.mockLocationStatus,
    this.geofenceOutcome,
    this.verificationStatus,
    this.requiresEvidence = false,
    required this.policyVersionId,
    this.contextTokenJti,
    required this.localStatus,
    this.serverEventId,
    required this.retryCount,
    this.nextRetryAt,
    this.lastAttemptAt,
    this.lastSyncError,
    this.lastError,
    required this.createdAt,
  });

  final String clientEventId;
  final String deviceId;
  final int deviceSequence;
  final String employeeId;
  final AttendanceEventType eventType;
  final DateTime occurredAt;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final DateTime? locationTimestamp;
  final String? locationPlatform;
  final String? mockLocationStatus;
  final String? geofenceOutcome;
  final String? verificationStatus;
  final bool requiresEvidence;
  final String policyVersionId;
  final String? contextTokenJti;
  final LocalSyncStatus localStatus;
  final String? serverEventId;
  final int retryCount;
  final DateTime? nextRetryAt;
  final DateTime? lastAttemptAt;
  final String? lastSyncError;
  final String? lastError;
  final DateTime createdAt;

  bool get isPending => localStatus == LocalSyncStatus.pending;
  bool get isAwaitingEvidence =>
      localStatus == LocalSyncStatus.awaitingEvidence;
  bool get isSynced => localStatus == LocalSyncStatus.synced;
  bool get isRejected => localStatus == LocalSyncStatus.rejected;
  bool get isRetryExhausted => localStatus == LocalSyncStatus.retryExhausted;
  bool get isWaitingForPrevious =>
      localStatus == LocalSyncStatus.waitingForPrevious;
}

class AttendanceSessionSummary {
  const AttendanceSessionSummary({
    required this.state,
    this.clockInAt,
    this.clockOutAt,
    required this.workingDuration,
    required this.breakDuration,
    required this.events,
    required this.pendingCount,
    required this.rejectedCount,
  });

  final AttendanceSessionState state;
  final DateTime? clockInAt;
  final DateTime? clockOutAt;
  final Duration workingDuration;
  final Duration breakDuration;
  final List<AttendanceEventEntity> events;
  final int pendingCount;
  final int rejectedCount;

  bool get hasRejected => rejectedCount > 0;
  bool get hasPending => pendingCount > 0;
}

class BranchPolicyEntity {
  const BranchPolicyEntity({
    required this.policyVersionId,
    required this.branchId,
    required this.branchName,
    required this.latitude,
    required this.longitude,
    required this.geofenceRadiusMeters,
    required this.maxGpsAccuracyMeters,
    required this.policyHash,
    required this.expiresAt,
    this.scheduleVersionId,
    this.requireSelfie = false,
  });

  final String policyVersionId;
  final String branchId;
  final String branchName;
  final double latitude;
  final double longitude;
  final int geofenceRadiusMeters;
  final double maxGpsAccuracyMeters;
  final String policyHash;
  final DateTime expiresAt;
  final String? scheduleVersionId;
  final bool requireSelfie;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isExpired;
}

extension AttendanceEventTypeX on AttendanceEventType {
  String get apiValue => switch (this) {
        AttendanceEventType.clockIn => 'CLOCK_IN',
        AttendanceEventType.clockOut => 'CLOCK_OUT',
        AttendanceEventType.breakStart => 'BREAK_START',
        AttendanceEventType.breakEnd => 'BREAK_END',
      };

  String get label => switch (this) {
        AttendanceEventType.clockIn => 'Clock In',
        AttendanceEventType.clockOut => 'Clock Out',
        AttendanceEventType.breakStart => 'Start Break',
        AttendanceEventType.breakEnd => 'End Break',
      };

  static AttendanceEventType fromApiValue(String value) => switch (value) {
        'CLOCK_IN' => AttendanceEventType.clockIn,
        'CLOCK_OUT' => AttendanceEventType.clockOut,
        'BREAK_START' => AttendanceEventType.breakStart,
        'BREAK_END' => AttendanceEventType.breakEnd,
        _ => AttendanceEventType.clockIn,
      };
}

class SyncBatchResult {
  const SyncBatchResult({
    required this.submitted,
    required this.accepted,
    required this.duplicate,
    required this.rejected,
    this.waitingForPrevious = 0,
    this.authPaused = false,
    this.exhausted = 0,
    this.nextRetryAt,
    this.lastError,
  });

  final int submitted;
  final int accepted;
  final int duplicate;
  final int rejected;
  final int waitingForPrevious;
  final bool authPaused;
  final int exhausted;
  final DateTime? nextRetryAt;
  final String? lastError;
}

class AttendanceHistorySession {
  const AttendanceHistorySession({
    required this.id,
    required this.workDate,
    required this.status,
    this.clockInAt,
    this.clockOutAt,
    required this.workingSeconds,
    required this.breakSeconds,
    required this.eventCount,
  });

  final String id;
  final String workDate;
  final String status;
  final DateTime? clockInAt;
  final DateTime? clockOutAt;
  final int workingSeconds;
  final int breakSeconds;
  final int eventCount;
}
