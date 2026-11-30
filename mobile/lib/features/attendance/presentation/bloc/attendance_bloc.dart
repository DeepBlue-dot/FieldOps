import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/location/location_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/security/biometric_authenticator.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../auth/domain/entities/employee.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/usecases/clock_in_usecase.dart';
import '../../domain/usecases/clock_out_usecase.dart';
import '../../domain/usecases/end_break_usecase.dart';
import '../../domain/usecases/get_attendance_history_usecase.dart';
import '../../domain/usecases/start_break_usecase.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadAttendance extends AttendanceEvent {
  const LoadAttendance();
}

class ClockInRequested extends AttendanceEvent {
  const ClockInRequested();
}

class ClockOutRequested extends AttendanceEvent {
  const ClockOutRequested();
}

class BreakStartRequested extends AttendanceEvent {
  const BreakStartRequested();
}

class BreakEndRequested extends AttendanceEvent {
  const BreakEndRequested();
}

class AttendanceRefreshRequested extends AttendanceEvent {
  const AttendanceRefreshRequested();
}

class AttendanceSyncRequested extends AttendanceEvent {
  const AttendanceSyncRequested();
}

class AttendanceRetryExhaustedRequested extends AttendanceEvent {
  const AttendanceRetryExhaustedRequested();
}

class ClockInSelfieConfirmed extends AttendanceEvent {
  const ClockInSelfieConfirmed(this.attachment);
  final SelfieEvidenceAttachment attachment;

  @override
  List<Object?> get props => [attachment.localFilePath, attachment.sha256Hex];
}

class ClockInSelfieCancelled extends AttendanceEvent {
  const ClockInSelfieCancelled();
}

class AttendanceSessionCleared extends AttendanceEvent {
  const AttendanceSessionCleared();
}

// ── States ────────────────────────────────────────────────────────────────────

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

class AttendanceReady extends AttendanceState {
  const AttendanceReady({
    required this.employee,
    required this.session,
    this.policy,
    this.history = const [],
    this.lastLocation,
    this.statusBanner,
    this.syncSnapshot,
  });

  final EmployeeEntity employee;
  final AttendanceSessionSummary session;
  final BranchPolicyEntity? policy;
  final List<AttendanceHistorySession> history;
  final LocationResult? lastLocation;
  final String? statusBanner;
  final SyncSnapshot? syncSnapshot;

  @override
  List<Object?> get props => [
        employee.id,
        session.state,
        session.events.length,
        session.pendingCount,
        session.rejectedCount,
        policy?.policyVersionId,
        history.length,
        statusBanner,
        syncSnapshot,
      ];
}

class AttendanceActionInProgress extends AttendanceState {
  const AttendanceActionInProgress({required this.action});
  final String action;

  @override
  List<Object?> get props => [action];
}

class AttendanceLocationChecking extends AttendanceState {
  const AttendanceLocationChecking();
}

class AttendanceBiometricRequired extends AttendanceState {
  const AttendanceBiometricRequired();
}

class AttendanceSelfieRequired extends AttendanceState {
  const AttendanceSelfieRequired({
    required this.organizationId,
    required this.employeeId,
  });

  final String organizationId;
  final String employeeId;

  @override
  List<Object?> get props => [organizationId, employeeId];
}

class AttendanceActionSaved extends AttendanceState {
  const AttendanceActionSaved({required this.message, required this.session});
  final String message;
  final AttendanceSessionSummary session;

  @override
  List<Object?> get props => [message, session.state, session.events.length];
}

class AttendanceFailure extends AttendanceState {
  const AttendanceFailure({
    required this.message,
    this.code,
    this.previousSession,
  });

  final String message;
  final String? code;
  final AttendanceSessionSummary? previousSession;

  @override
  List<Object?> get props => [message, code];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc({
    required AttendanceRepository attendanceRepository,
    required LocationProvider locationProvider,
    required BiometricAuthenticator biometricAuthenticator,
    required AuthCubit authCubit,
    required SyncCoordinator syncCoordinator,
    ClockInUseCase? clockInUseCase,
    ClockOutUseCase? clockOutUseCase,
    StartBreakUseCase? startBreakUseCase,
    EndBreakUseCase? endBreakUseCase,
    GetAttendanceHistoryUseCase? getAttendanceHistoryUseCase,
    EvidenceStorageService? evidenceStorage,
  })  : _repo = attendanceRepository,
        _authCubit = authCubit,
        _syncCoordinator = syncCoordinator,
        _evidenceStorage = evidenceStorage,
        _clockInUseCase = clockInUseCase ??
            ClockInUseCase(
              repository: attendanceRepository,
              locationProvider: locationProvider,
              biometricAuthenticator: biometricAuthenticator,
            ),
        _clockOutUseCase = clockOutUseCase ??
            ClockOutUseCase(
              repository: attendanceRepository,
              locationProvider: locationProvider,
              biometricAuthenticator: biometricAuthenticator,
            ),
        _startBreakUseCase = startBreakUseCase ??
            StartBreakUseCase(
              repository: attendanceRepository,
              locationProvider: locationProvider,
            ),
        _endBreakUseCase = endBreakUseCase ??
            EndBreakUseCase(
              repository: attendanceRepository,
              locationProvider: locationProvider,
            ),
        _getHistoryUseCase = getAttendanceHistoryUseCase ??
            GetAttendanceHistoryUseCase(attendanceRepository),
        super(const AttendanceInitial()) {
    on<LoadAttendance>(_onLoad);
    on<AttendanceRefreshRequested>(_onRefresh);
    on<ClockInRequested>(_onClockIn);
    on<BreakStartRequested>(_onBreakStart);
    on<BreakEndRequested>(_onBreakEnd);
    on<ClockOutRequested>(_onClockOut);
    on<AttendanceSyncRequested>(_onSync);
    on<AttendanceRetryExhaustedRequested>(_onRetryExhausted);
    on<ClockInSelfieConfirmed>(_onSelfieConfirmed);
    on<ClockInSelfieCancelled>(_onSelfieCancelled);
    on<AttendanceSessionCleared>(_onSessionCleared);

    _syncSub = _syncCoordinator.onSyncCompleted.listen((_) {
      add(const AttendanceRefreshRequested());
    });
  }

  final AttendanceRepository _repo;
  final AuthCubit _authCubit;
  final SyncCoordinator _syncCoordinator;
  final ClockInUseCase _clockInUseCase;
  final ClockOutUseCase _clockOutUseCase;
  final StartBreakUseCase _startBreakUseCase;
  final EndBreakUseCase _endBreakUseCase;
  final GetAttendanceHistoryUseCase _getHistoryUseCase;
  final EvidenceStorageService? _evidenceStorage;
  StreamSubscription<int>? _syncSub;
  int _sessionEpoch = 0;
  String? _activeEmployeeId;
  ({
    int epoch,
    String employeeId,
    ClockInPreparedData prepared,
    AttendanceSessionSummary? previousSession,
  })? _pendingClockIn;

  bool _isSameSession(int epoch, String employeeId) =>
      _sessionEpoch == epoch && _currentEmployee?.id == employeeId;

  EmployeeEntity? get _currentEmployee {
    final s = _authCubit.state;
    if (s is AuthAuthenticated) return s.employee;
    if (s is AuthOffline) return s.employee;
    return null;
  }

  Future<void> _onLoad(LoadAttendance event, Emitter<AttendanceState> emit) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    if (_activeEmployeeId != employee.id) {
      _sessionEpoch++;
      _activeEmployeeId = employee.id;
    }
    final epoch = _sessionEpoch;

    emit(const AttendanceLoading());
    await _loadAndEmitReady(employee, emit, epoch: epoch);
  }

  Future<void> _onRefresh(
    AttendanceRefreshRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    await _loadAndEmitReady(employee, emit, epoch: _sessionEpoch);
  }

  Future<void> _loadAndEmitReady(
    EmployeeEntity employee,
    Emitter<AttendanceState> emit, {
    int? epoch,
    LocationResult? lastLocation,
    String? banner,
  }) async {
    final targetEpoch = epoch ?? _sessionEpoch;
    BranchPolicyEntity? policy;
    try {
      policy = await _repo.ensureContext();
    } catch (_) {
      policy = await _repo.getCachedPolicy(employee.branch.id);
    }
    if (!_isSameSession(targetEpoch, employee.id)) return;

    final session = await _repo.getTodaySession(employee.id);
    if (!_isSameSession(targetEpoch, employee.id)) return;

    SyncSnapshot? syncSnapshot;
    try {
      syncSnapshot = await _repo.getSyncSnapshot(employee.id);
    } catch (_) {
      // Fallback to coordinator snapshot
    }
    if (!_isSameSession(targetEpoch, employee.id)) return;

    List<AttendanceHistorySession> history = const [];
    try {
      history = await _getHistoryUseCase(limit: 15);
    } catch (_) {
      // Offline or history unavailable
    }
    if (!_isSameSession(targetEpoch, employee.id)) return;

    emit(AttendanceReady(
      employee: employee,
      session: session,
      policy: policy,
      history: history,
      lastLocation: lastLocation,
      statusBanner: banner,
      syncSnapshot: syncSnapshot,
    ));
  }

  Future<void> _onClockIn(ClockInRequested event, Emitter<AttendanceState> emit) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = _sessionEpoch;

    final previousSession = await _safeTodaySession(employee.id);
    if (!_isSameSession(epoch, employee.id)) return;

    final currentState =
        previousSession?.state ?? AttendanceSessionState.notStarted;

    try {
      final prepared = await _clockInUseCase.verifyBeforeRecording(
        employeeId: employee.id,
        currentState: currentState,
        onStep: (step) {
          if (!_isSameSession(epoch, employee.id)) return;
          switch (step) {
            case ClockInStep.checkingBiometrics:
              emit(const AttendanceBiometricRequired());
            case ClockInStep.acquiringLocation:
              emit(const AttendanceLocationChecking());
            case ClockInStep.recording:
              emit(const AttendanceActionInProgress(action: 'Clocking in...'));
          }
        },
      );
      if (!_isSameSession(epoch, employee.id)) return;

      if (prepared.policy.requireSelfie) {
        _pendingClockIn = (
          epoch: epoch,
          employeeId: employee.id,
          prepared: prepared,
          previousSession: previousSession,
        );
        emit(AttendanceSelfieRequired(
          organizationId: employee.organization.id,
          employeeId: employee.id,
        ));
        return;
      }

      await _finalizeClockIn(
        employee: employee,
        epoch: epoch,
        prepared: prepared,
        emit: emit,
      );
    } on BiometricException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on LocationException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on AttendanceException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on ApiException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: 'Failed to clock in: $e',
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    }
  }

  Future<void> _onBreakStart(
    BreakStartRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    await _runTransitionAction(
      emit: emit,
      progressLabel: 'Starting break...',
      successMessage: 'Break started.',
      action: (empId, currentState) => _startBreakUseCase(
        employeeId: empId,
        currentState: currentState,
      ),
    );
  }

  Future<void> _onBreakEnd(
    BreakEndRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    await _runTransitionAction(
      emit: emit,
      progressLabel: 'Ending break...',
      successMessage: 'Welcome back! Break ended.',
      action: (empId, currentState) => _endBreakUseCase(
        employeeId: empId,
        currentState: currentState,
      ),
    );
  }

  Future<void> _onClockOut(
    ClockOutRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = _sessionEpoch;
    final previousSession = await _safeTodaySession(employee.id);
    if (!_isSameSession(epoch, employee.id)) return;
    final currentState =
        previousSession?.state ?? AttendanceSessionState.notStarted;

    try {
      final res = await _clockOutUseCase(
        employeeId: employee.id,
        currentState: currentState,
        onStep: (step) {
          if (!_isSameSession(epoch, employee.id)) return;
          if (step == ClockOutStep.checkingBiometrics) {
            emit(const AttendanceBiometricRequired());
          } else {
            emit(const AttendanceActionInProgress(action: 'Clocking out...'));
          }
        },
      );
      if (!_isSameSession(epoch, employee.id)) return;
      await _finishAction(
        employee: employee,
        epoch: epoch,
        eventId: res.event.clientEventId,
        location: res.location,
        successMessage: 'Clocked out for today.',
        emit: emit,
      );
    } on BiometricException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on AttendanceException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on ApiException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: 'Action failed: $e',
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    }
  }

  Future<void> _runTransitionAction({
    required Emitter<AttendanceState> emit,
    required String progressLabel,
    required String successMessage,
    required Future<BreakEventResult> Function(
      String employeeId,
      AttendanceSessionState currentState,
    ) action,
  }) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = _sessionEpoch;
    final previousSession = await _safeTodaySession(employee.id);
    if (!_isSameSession(epoch, employee.id)) return;
    final currentState =
        previousSession?.state ?? AttendanceSessionState.notStarted;

    try {
      emit(AttendanceActionInProgress(action: progressLabel));
      final res = await action(employee.id, currentState);
      if (!_isSameSession(epoch, employee.id)) return;
      await _finishAction(
        employee: employee,
        epoch: epoch,
        eventId: res.event.clientEventId,
        location: res.location,
        successMessage: successMessage,
        emit: emit,
      );
    } on AttendanceException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on ApiException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: e.message,
        code: e.code,
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(
        message: 'Action failed: $e',
        previousSession: previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    }
  }

  Future<void> _finishAction({
    required EmployeeEntity employee,
    required int epoch,
    required String eventId,
    required LocationResult? location,
    required String successMessage,
    required Emitter<AttendanceState> emit,
  }) async {
    try {
      await _syncCoordinator.syncNow(employee.id);
    } catch (_) {
      // Keep PENDING for sync coordinator retry
    }
    if (!_isSameSession(epoch, employee.id)) return;

    final updatedSession =
        await _repo.getTodaySession(employee.id, refreshRemote: false);
    if (!_isSameSession(epoch, employee.id)) return;
    final synced = updatedSession.events.any(
      (e) => e.clientEventId == eventId && e.isSynced,
    );
    final msg = synced ? successMessage : '$successMessage (queued for sync)';
    emit(AttendanceActionSaved(message: msg, session: updatedSession));
    await _loadAndEmitReady(
      employee,
      emit,
      epoch: epoch,
      lastLocation: location,
    );
  }

  Future<void> _onSync(
    AttendanceSyncRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = _sessionEpoch;

    emit(const AttendanceActionInProgress(action: 'Syncing pending events...'));
    try {
      final result = await _syncCoordinator.syncNow(employee.id);
      if (!_isSameSession(epoch, employee.id)) return;
      final updatedSession = await _repo.getTodaySession(employee.id);
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceActionSaved(
        message: 'Sync complete: ${result.accepted + result.duplicate} synced, ${result.rejected} rejected.',
        session: updatedSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } on ApiException catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(message: e.message, code: e.code));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(message: 'Sync failed: $e'));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    }
  }

  Future<void> _onRetryExhausted(
    AttendanceRetryExhaustedRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = _sessionEpoch;

    emit(const AttendanceActionInProgress(action: 'Retrying failed events...'));
    try {
      final result = await _syncCoordinator.retryExhausted(employee.id);
      if (!_isSameSession(epoch, employee.id)) return;
      final updatedSession = await _repo.getTodaySession(employee.id);
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceActionSaved(
        message: 'Retry complete: ${result.accepted + result.duplicate} synced, ${result.rejected} rejected.',
        session: updatedSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    } catch (e) {
      if (!_isSameSession(epoch, employee.id)) return;
      emit(AttendanceFailure(message: 'Manual retry failed: $e'));
      await _loadAndEmitReady(employee, emit, epoch: epoch);
    }
  }

  Future<void> _finalizeClockIn({
    required EmployeeEntity employee,
    required int epoch,
    required ClockInPreparedData prepared,
    required Emitter<AttendanceState> emit,
    SelfieEvidenceAttachment? selfieEvidence,
  }) async {
    emit(const AttendanceActionInProgress(action: 'Clocking in...'));
    final result = await _clockInUseCase.recordVerified(
      employeeId: employee.id,
      prepared: prepared,
      selfieEvidence: selfieEvidence,
    );
    if (!_isSameSession(epoch, employee.id)) return;

    try {
      await _syncCoordinator.syncNow(employee.id);
    } catch (_) {
      // Keep PENDING / AWAITING_EVIDENCE for sync coordinator retry
    }
    if (!_isSameSession(epoch, employee.id)) return;

    final updatedSession =
        await _repo.getTodaySession(employee.id, refreshRemote: false);
    if (!_isSameSession(epoch, employee.id)) return;
    final synced = updatedSession.events.any(
      (e) => e.clientEventId == result.event.clientEventId && e.isSynced,
    );

    final String msg;
    if (!result.verification.canAutoApprove &&
        result.verification.userMessage != null) {
      msg = result.verification.userMessage!;
    } else if (synced) {
      msg = 'Clocked in successfully!';
    } else {
      msg = 'Clock-in saved locally (will sync automatically).';
    }

    emit(AttendanceActionSaved(message: msg, session: updatedSession));
    await _loadAndEmitReady(
      employee,
      emit,
      epoch: epoch,
      lastLocation: result.location,
      banner: !result.verification.canAutoApprove
          ? result.verification.userMessage
          : null,
    );
  }

  Future<void> _onSelfieConfirmed(
    ClockInSelfieConfirmed event,
    Emitter<AttendanceState> emit,
  ) async {
    final pending = _pendingClockIn;
    _pendingClockIn = null;
    final employee = _currentEmployee;
    if (pending == null ||
        employee == null ||
        !_isSameSession(pending.epoch, pending.employeeId)) {
      await _evidenceStorage?.deleteLocalEvidence(
        event.attachment.localFilePath,
      );
      return;
    }

    try {
      await _finalizeClockIn(
        employee: employee,
        epoch: pending.epoch,
        prepared: pending.prepared,
        selfieEvidence: event.attachment,
        emit: emit,
      );
    } catch (e) {
      await _evidenceStorage?.deleteLocalEvidence(
        event.attachment.localFilePath,
      );
      if (!_isSameSession(pending.epoch, pending.employeeId)) return;
      emit(AttendanceFailure(
        message: 'Failed to save clock-in with selfie evidence: $e',
        previousSession: pending.previousSession,
      ));
      await _loadAndEmitReady(employee, emit, epoch: pending.epoch);
    }
  }

  Future<void> _onSelfieCancelled(
    ClockInSelfieCancelled event,
    Emitter<AttendanceState> emit,
  ) async {
    final pending = _pendingClockIn;
    _pendingClockIn = null;
    final employee = _currentEmployee;
    if (employee == null) return;
    final epoch = pending?.epoch ?? _sessionEpoch;
    if (!_isSameSession(epoch, employee.id)) return;

    emit(AttendanceFailure(
      message: 'Selfie capture was cancelled. Clock-in was not recorded.',
      code: 'SELFIE_CANCELLED',
      previousSession: pending?.previousSession,
    ));
    await _loadAndEmitReady(employee, emit, epoch: epoch);
  }

  Future<void> _onSessionCleared(
    AttendanceSessionCleared event,
    Emitter<AttendanceState> emit,
  ) async {
    _sessionEpoch++;
    _activeEmployeeId = null;
    _pendingClockIn = null;
    emit(const AttendanceInitial());
  }

  Future<AttendanceSessionSummary?> _safeTodaySession(String employeeId) async {
    try {
      return await _repo.getTodaySession(employeeId, refreshRemote: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> close() {
    _syncSub?.cancel();
    return super.close();
  }
}
