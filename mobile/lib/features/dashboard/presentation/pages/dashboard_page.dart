import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/camera/camera_provider.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/attendance_summary_card.dart';
import '../../../../shared/widgets/employee_header.dart';
import '../../../../shared/widgets/metric_card.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../../shared/widgets/schedule_card.dart';
import '../../../../shared/widgets/sync_status_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/presentation/bloc/attendance_bloc.dart';
import '../../../attendance/presentation/utils/selfie_flow_helper.dart';

/// Home Dashboard screen giving employees immediate shift status, today's
/// attendance totals, sync visibility, and schedule details.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.cameraProvider,
    this.evidenceStorage,
  });

  final CameraProvider? cameraProvider;
  final EvidenceStorageService? evidenceStorage;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  AttendanceReady? _lastReady;
  bool _openingSelfie = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<AttendanceBloc>();
    if (bloc.state is AttendanceInitial) {
      bloc.add(const LoadAttendance());
    }
  }

  Future<void> _handleSelfieRequired(AttendanceSelfieRequired state) async {
    if (_openingSelfie || !mounted) return;
    _openingSelfie = true;
    try {
      await launchSelfieVerification(
        context,
        state,
        cameraProvider: widget.cameraProvider,
        evidenceStorage: widget.evidenceStorage,
      );
    } finally {
      _openingSelfie = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final authEmployee = authState is AuthAuthenticated
        ? authState.employee
        : authState is AuthOffline
            ? authState.employee
            : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AttendanceBloc, AttendanceState>(
        listener: (context, state) {
          if (state is AttendanceReady) {
            _lastReady = state;
          } else if (state is AttendanceActionSaved) {
            showAttendanceFeedbackSnackBar(context, message: state.message);
          } else if (state is AttendanceFailure) {
            showAttendanceFeedbackSnackBar(
              context,
              message: state.message,
              isError: true,
            );
          } else if (state is AttendanceSelfieRequired) {
            _handleSelfieRequired(state);
          }
        },
        builder: (context, state) {
          if (state is AttendanceReady) {
            _lastReady = state;
          }
          final ready = state is AttendanceReady ? state : _lastReady;
          final employee = ready?.employee ?? authEmployee;

          if (employee == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final isRefreshing = state is AttendanceLoading && ready != null;
          final (isBusy, busyLabel) = _resolveBusyState(state);

          return Column(
            children: [
              EmployeeHeader(
                employee: employee,
                isRefreshing: isRefreshing,
                onRefresh: () => context
                    .read<AttendanceBloc>()
                    .add(const AttendanceRefreshRequested()),
              ),
              if (ready != null)
                OfflineBanner(pendingCount: ready.session.pendingCount),
              Expanded(
                child: ready == null
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: () async {
                          context
                              .read<AttendanceBloc>()
                              .add(const AttendanceRefreshRequested());
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AttendanceSummaryCard(
                                sessionState: ready.session.state,
                                branchCode: employee.branch.code,
                                clockInAt: ready.session.clockInAt,
                                clockOutAt: ready.session.clockOutAt,
                                isBusy: isBusy,
                                busyLabel: busyLabel,
                                onPrimaryAction: () => _handlePrimaryAction(
                                  context,
                                  ready.session.state,
                                ),
                              ),
                              if (ready.statusBanner != null) ...[
                                const SizedBox(height: 12),
                                _StatusNoticeBanner(message: ready.statusBanner!),
                              ],
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Today's Overview",
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => context.go('/attendance'),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Text(
                                            'View Details',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          SizedBox(width: 2),
                                          Icon(
                                            Symbols.arrow_forward,
                                            size: 14,
                                            color: AppColors.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _DashboardMetricsGrid(
                                session: ready.session,
                                syncSnapshot: ready.syncSnapshot,
                              ),
                              const SizedBox(height: 16),
                              ScheduleCard(schedule: employee.workSchedule),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  static (bool, String?) _resolveBusyState(AttendanceState state) {
    if (state is AttendanceLocationChecking) {
      return (true, 'Checking location...');
    }
    if (state is AttendanceBiometricRequired) {
      return (true, 'Verify biometrics...');
    }
    if (state is AttendanceSelfieRequired) {
      return (true, 'Selfie verification...');
    }
    if (state is AttendanceActionInProgress) {
      return (true, state.action);
    }
    if (state is AttendanceLoading) {
      return (true, 'Updating...');
    }
    return (false, null);
  }

  void _handlePrimaryAction(
    BuildContext context,
    AttendanceSessionState sessionState,
  ) {
    final bloc = context.read<AttendanceBloc>();
    switch (sessionState) {
      case AttendanceSessionState.notStarted:
        bloc.add(const ClockInRequested());
      case AttendanceSessionState.working:
      case AttendanceSessionState.completed:
        context.go('/attendance');
      case AttendanceSessionState.onBreak:
        bloc.add(const BreakEndRequested());
    }
  }
}

class _DashboardMetricsGrid extends StatelessWidget {
  const _DashboardMetricsGrid({
    required this.session,
    required this.syncSnapshot,
  });

  final AttendanceSessionSummary session;
  final SyncSnapshot? syncSnapshot;

  @override
  Widget build(BuildContext context) {
    final eventsSubtitle = session.events.isEmpty
        ? 'No punches yet'
        : 'Latest: ${session.events.last.eventType.label}';

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricCard(
                  icon: Symbols.schedule,
                  iconColor: AppColors.primary,
                  label: 'Worked Time',
                  value: formatShiftDuration(session.workingDuration),
                  subtitle: 'Active shift total',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  icon: Symbols.coffee,
                  iconColor: AppColors.warning,
                  label: 'Break Time',
                  value: formatShiftDuration(session.breakDuration),
                  subtitle: 'Logged breaks',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricCard(
                  icon: Symbols.fact_check,
                  iconColor: AppColors.primaryDark,
                  label: "Today's Events",
                  value: '${session.events.length}',
                  subtitle: eventsSubtitle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SyncStatusIndicator(
                  pendingCount: session.pendingCount,
                  snapshot: syncSnapshot,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusNoticeBanner extends StatelessWidget {
  const _StatusNoticeBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withAlpha(110)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Symbols.warning, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
