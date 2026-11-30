import 'package:equatable/equatable.dart';

enum SyncStateKind {
  idle,
  waitingToSync,
  syncing,
  synced,
  pausedAuth,
  requiresAttention,
}

class SyncSnapshot extends Equatable {
  const SyncSnapshot({
    this.state = SyncStateKind.idle,
    this.pendingCount = 0,
    this.waitingForPreviousCount = 0,
    this.syncedCount = 0,
    this.rejectedCount = 0,
    this.retryExhaustedCount = 0,
    this.lastAttemptAt,
    this.lastSuccessAt,
    this.lastError,
    this.nextRetryAt,
  });

  final SyncStateKind state;
  final int pendingCount;
  final int waitingForPreviousCount;
  final int syncedCount;
  final int rejectedCount;
  final int retryExhaustedCount;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String? lastError;
  final DateTime? nextRetryAt;

  bool get needsAttention =>
      retryExhaustedCount > 0 ||
      rejectedCount > 0 ||
      state == SyncStateKind.pausedAuth ||
      state == SyncStateKind.requiresAttention;

  int get totalUnsynced =>
      pendingCount + waitingForPreviousCount + retryExhaustedCount;

  @override
  List<Object?> get props => [
        state,
        pendingCount,
        waitingForPreviousCount,
        syncedCount,
        rejectedCount,
        retryExhaustedCount,
        lastAttemptAt,
        lastSuccessAt,
        lastError,
        nextRetryAt,
      ];
}
