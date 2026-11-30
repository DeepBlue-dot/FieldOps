import 'dart:async';
import '../connectivity/connectivity_service.dart';
import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import 'sync_status.dart';

class SyncCoordinator {
  SyncCoordinator({
    required ConnectivityService connectivityService,
    required AttendanceRepository attendanceRepository,
    DateTime Function()? nowProvider,
  })  : _connectivity = connectivityService,
        _repository = attendanceRepository,
        _now = nowProvider ?? (() => DateTime.now().toUtc());

  final ConnectivityService _connectivity;
  final AttendanceRepository _repository;
  final DateTime Function() _now;

  StreamSubscription<bool>? _sub;
  Timer? _retryTimer;
  String? _activeEmployeeId;
  int _sessionEpoch = 0;
  bool _authPaused = false;
  Future<SyncBatchResult>? _inFlightSync;

  final _syncController = StreamController<int>.broadcast();
  final _statusController = StreamController<SyncSnapshot>.broadcast();
  SyncSnapshot _currentStatus = const SyncSnapshot();

  Stream<int> get onSyncCompleted => _syncController.stream;
  Stream<SyncSnapshot> get statusStream => _statusController.stream;
  SyncSnapshot get currentStatus => _currentStatus;

  String? get activeEmployeeId => _activeEmployeeId;
  bool get isSyncing => _inFlightSync != null;
  bool get isAuthPaused => _authPaused;
  bool get hasScheduledRetry => _retryTimer?.isActive ?? false;

  void start(String employeeId) {
    if (_activeEmployeeId == employeeId && _sub != null) return;
    _sessionEpoch++;
    _activeEmployeeId = employeeId;
    _authPaused = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _sub?.cancel();
    _sub = _connectivity.onConnectivityChanged.listen((isOnline) {
      if (isOnline && _activeEmployeeId != null && !_authPaused) {
        triggerSync();
      }
    });
    // Arm any persisted retry schedule on startup/login
    unawaited(_refreshSnapshotAndArmTimer(employeeId, _sessionEpoch));
  }

  void resumeAfterAuth() {
    if (_activeEmployeeId == null) return;
    _authPaused = false;
    triggerSync();
  }

  /// Called when the application returns to the foreground (AppLifecycleState.resumed).
  Future<void> onAppResumed() async {
    final empId = _activeEmployeeId;
    if (empId == null || _authPaused) return;
    _retryTimer?.cancel();
    _retryTimer = null;

    final nextRetry = await _repository.getNextScheduledRetryAt(empId);
    if (_activeEmployeeId != empId) return;

    final now = _now();
    if (nextRetry == null || !nextRetry.isAfter(now)) {
      await triggerSync();
    } else {
      _armRetryTimer(empId, _sessionEpoch, nextRetry);
      await _refreshSnapshot(empId, _sessionEpoch);
    }
  }

  void stop() {
    _sessionEpoch++;
    _activeEmployeeId = null;
    _authPaused = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _sub?.cancel();
    _sub = null;
    _emitStatus(const SyncSnapshot());
  }

  /// Stops sync and waits for any in-flight sync batch to settle before
  /// credentials are cleared or another user logs in.
  Future<void> stopAndWait() async {
    stop();
    final inflight = _inFlightSync;
    if (inflight != null) {
      try {
        await inflight;
      } catch (_) {
        // Ignore errors from aborted/previous session sync
      }
    }
  }

  Future<void> triggerSync() async {
    final empId = _activeEmployeeId;
    if (empId == null || _inFlightSync != null || _authPaused) return;
    try {
      await syncNow(empId);
    } catch (_) {
      // Retry scheduling is persisted and armed inside _runSync
    }
  }

  /// Resets retry-exhausted events for [employeeId] and immediately triggers sync.
  Future<SyncBatchResult> retryExhausted(String employeeId) async {
    if (_activeEmployeeId != employeeId) {
      return const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
      );
    }
    await _repository.resetExhaustedEventsForRetry(employeeId);
    return syncNow(employeeId);
  }

  /// Single-flight sync entry point used by background, manual, post-record,
  /// timer, and resume triggers so every sync shares [_inFlightSync] & [_sessionEpoch].
  Future<SyncBatchResult> syncNow(String employeeId) async {
    final epoch = _sessionEpoch;
    if (_activeEmployeeId != employeeId) {
      return const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
      );
    }

    final existing = _inFlightSync;
    if (existing != null) {
      await existing.catchError(
        (_) => const SyncBatchResult(
          submitted: 0,
          accepted: 0,
          duplicate: 0,
          rejected: 0,
        ),
      );
      if (_sessionEpoch != epoch || _activeEmployeeId != employeeId) {
        return const SyncBatchResult(
          submitted: 0,
          accepted: 0,
          duplicate: 0,
          rejected: 0,
        );
      }
    }

    if (_authPaused) {
      return const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
        authPaused: true,
      );
    }

    final future = _runSync(employeeId, epoch);
    _inFlightSync = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightSync, future)) {
        _inFlightSync = null;
      }
    }
  }

  Future<SyncBatchResult> _runSync(String empId, int epoch) async {
    if (_sessionEpoch != epoch || _activeEmployeeId != empId) {
      return const SyncBatchResult(
        submitted: 0,
        accepted: 0,
        duplicate: 0,
        rejected: 0,
      );
    }

    _retryTimer?.cancel();
    _retryTimer = null;

    _emitStatus(SyncSnapshot(
      state: SyncStateKind.syncing,
      pendingCount: _currentStatus.pendingCount,
      waitingForPreviousCount: _currentStatus.waitingForPreviousCount,
      syncedCount: _currentStatus.syncedCount,
      rejectedCount: _currentStatus.rejectedCount,
      retryExhaustedCount: _currentStatus.retryExhaustedCount,
      lastAttemptAt: _now(),
      lastSuccessAt: _currentStatus.lastSuccessAt,
      lastError: _currentStatus.lastError,
    ));

    final result = await _repository.syncPendingEvents(empId);
    if (_sessionEpoch != epoch || _activeEmployeeId != empId) {
      return result;
    }

    if (result.authPaused) {
      _authPaused = true;
    }

    await _refreshSnapshotAndArmTimer(empId, epoch);

    if (result.accepted > 0 || result.duplicate > 0) {
      _syncController.add(result.accepted + result.duplicate);
    }
    return result;
  }

  Future<void> _refreshSnapshotAndArmTimer(String empId, int epoch) async {
    if (_sessionEpoch != epoch || _activeEmployeeId != empId) return;
    await _refreshSnapshot(empId, epoch);
    if (_sessionEpoch != epoch || _activeEmployeeId != empId || _authPaused) {
      return;
    }
    final nextRetry = await _repository.getNextScheduledRetryAt(empId);
    if (_sessionEpoch != epoch || _activeEmployeeId != empId) return;
    if (nextRetry != null) {
      _armRetryTimer(empId, epoch, nextRetry);
    }
  }

  Future<void> _refreshSnapshot(String empId, int epoch) async {
    final snap = await _repository.getSyncSnapshot(empId);
    if (_sessionEpoch != epoch || _activeEmployeeId != empId) return;
    final effectiveState = _authPaused ? SyncStateKind.pausedAuth : snap.state;
    _emitStatus(SyncSnapshot(
      state: effectiveState,
      pendingCount: snap.pendingCount,
      waitingForPreviousCount: snap.waitingForPreviousCount,
      syncedCount: snap.syncedCount,
      rejectedCount: snap.rejectedCount,
      retryExhaustedCount: snap.retryExhaustedCount,
      lastAttemptAt: snap.lastAttemptAt,
      lastSuccessAt: snap.lastSuccessAt,
      lastError: _authPaused
          ? 'Session expired. Sign in again to resume sync.'
          : snap.lastError,
      nextRetryAt: snap.nextRetryAt,
    ));
  }

  void _armRetryTimer(String empId, int epoch, DateTime nextRetryAt) {
    _retryTimer?.cancel();
    final diff = nextRetryAt.difference(_now());
    final delay = diff.isNegative ? Duration.zero : diff;
    _retryTimer = Timer(delay, () {
      if (_sessionEpoch == epoch && _activeEmployeeId == empId && !_authPaused) {
        triggerSync();
      }
    });
  }

  void _emitStatus(SyncSnapshot snapshot) {
    _currentStatus = snapshot;
    if (!_statusController.isClosed) {
      _statusController.add(snapshot);
    }
  }

  void dispose() {
    stop();
    _syncController.close();
    _statusController.close();
  }
}
