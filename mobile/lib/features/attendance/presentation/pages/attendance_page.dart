import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/camera/camera_provider.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/attendance_summary_card.dart';
import '../../../../shared/widgets/attendance_timeline.dart';
import '../../../../shared/widgets/branch_verification_card.dart';
import '../../../../shared/widgets/metric_card.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../../../shared/widgets/sync_status_indicator.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_bloc.dart';
import '../utils/selfie_flow_helper.dart';

/// Employee Attendance workspace for punching in/out, managing breaks,
/// inspecting branch/GPS geofence verification, monitoring sync, and
/// reviewing attendance history.
class AttendancePage extends StatefulWidget {
  const AttendancePage({
    super.key,
    this.cameraProvider,
    this.evidenceStorage,
  });

  final CameraProvider? cameraProvider;
  final EvidenceStorageService? evidenceStorage;

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  bool _openingSelfie = false;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<AttendanceBloc>();
    if (bloc.state is AttendanceInitial) {
      bloc.add(const LoadAttendance());
    }
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AttendanceBloc, AttendanceState>(
        listener: (context, state) {
          if (state is AttendanceActionSaved) {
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
          if (state is AttendanceLoading || state is AttendanceInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AttendanceLocationChecking) {
            return const _StatusWaitView(
              icon: Symbols.gps_fixed,
              label: 'Acquiring GPS location...',
            );
          }
          if (state is AttendanceBiometricRequired) {
            return const _StatusWaitView(
              icon: Symbols.fingerprint,
              label: 'Waiting for biometric verification...',
            );
          }
          if (state is AttendanceSelfieRequired) {
            return const _StatusWaitView(
              icon: Symbols.photo_camera_front,
              label: 'Opening selfie verification...',
            );
          }
          if (state is AttendanceActionInProgress) {
            return _StatusWaitView(
              icon: Symbols.sync,
              label: state.action,
            );
          }
          if (state is! AttendanceReady) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              _AttendanceHeader(
                branchCode: state.employee.branch.code,
                branchName: state.employee.branch.name,
                onRefresh: () => context
                    .read<AttendanceBloc>()
                    .add(const AttendanceRefreshRequested()),
              ),
              OfflineBanner(pendingCount: state.session.pendingCount),
              Expanded(
                child: RefreshIndicator(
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
                      children: [
                        _AttendanceActionCard(
                          state: state,
                          now: _now,
                        ),
                        if (state.statusBanner != null) ...[
                          const SizedBox(height: 14),
                          _StatusNoticeCard(message: state.statusBanner!),
                        ],
                        if (state.syncSnapshot != null &&
                            (state.syncSnapshot!.totalUnsynced > 0 ||
                                state.syncSnapshot!.rejectedCount > 0 ||
                                state.syncSnapshot!.syncedCount > 0 ||
                                state.syncSnapshot!.lastError != null)) ...[
                          const SizedBox(height: 14),
                          SyncObservabilityCard(
                            snapshot: state.syncSnapshot!,
                            onSyncNow: () => context
                                .read<AttendanceBloc>()
                                .add(const AttendanceSyncRequested()),
                            onRetryFailed: () => context
                                .read<AttendanceBloc>()
                                .add(const AttendanceRetryExhaustedRequested()),
                          ),
                        ],
                        const SizedBox(height: 14),
                        BranchVerificationCard(
                          policy: state.policy,
                          location: state.lastLocation,
                          onRefresh: () => context
                              .read<AttendanceBloc>()
                              .add(const AttendanceRefreshRequested()),
                        ),
                        const SizedBox(height: 14),
                        AttendanceTimeline(events: state.session.events),
                        const SizedBox(height: 14),
                        _AttendanceReportCard(history: state.history),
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
}

class _AttendanceHeader extends StatelessWidget {
  const _AttendanceHeader({
    required this.branchCode,
    required this.branchName,
    required this.onRefresh,
  });

  final String branchCode;
  final String branchName;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            12,
            AppSpacing.md,
            13,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(42),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Symbols.fact_check,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Attendance',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.primary.withAlpha(35),
                            ),
                          ),
                          child: Text(
                            branchCode,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        Text(
                          branchName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRefresh,
                tooltip: 'Refresh attendance',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceSubtle,
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Symbols.refresh, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusWaitView extends StatelessWidget {
  const _StatusWaitView({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withAlpha(140),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withAlpha(60),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(icon, size: 30, color: AppColors.primaryDark),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.8),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceActionCard extends StatelessWidget {
  const _AttendanceActionCard({
    required this.state,
    required this.now,
  });

  final AttendanceReady state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final session = state.session;
    final (statusLabel, statusColor, statusIcon) = switch (session.state) {
      AttendanceSessionState.notStarted => (
        'Not Started',
        AppColors.notStarted,
        Symbols.radio_button_unchecked,
      ),
      AttendanceSessionState.working => (
        'Clocked In',
        AppColors.clockedIn,
        Symbols.work,
      ),
      AttendanceSessionState.onBreak => (
        'On Break',
        AppColors.onBreak,
        Symbols.coffee,
      ),
      AttendanceSessionState.completed => (
        'Completed',
        AppColors.completed,
        Symbols.check_circle,
      ),
    };

    final timeFormat = DateFormat('HH:mm');
    final inLabel = session.clockInAt != null
        ? timeFormat.format(session.clockInAt!.toLocal())
        : '--:--';
    final outLabel = session.clockOutAt != null
        ? timeFormat.format(session.clockOutAt!.toLocal())
        : '--:--';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 4,
              width: double.infinity,
              color: statusColor,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('HH:mm').format(now),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.7,
                                height: 1.05,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              DateFormat('EEEE, d MMM yyyy').format(now),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          StatusPill(
                            label: statusLabel,
                            color: statusColor,
                            icon: statusIcon,
                          ),
                          if (state.policy?.requireSelfie == true) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Symbols.photo_camera_front,
                                    size: 12,
                                    color: AppColors.primaryDark,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Selfie required',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _CompactShiftCell(
                                icon: Symbols.login,
                                iconColor: AppColors.success,
                                label: 'In Time',
                                value: inLabel,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactShiftCell(
                                icon: Symbols.logout,
                                iconColor: AppColors.primary,
                                label: 'Out Time',
                                value: outLabel,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _CompactShiftCell(
                                icon: Symbols.schedule,
                                iconColor: AppColors.primaryDark,
                                label: 'Worked',
                                value:
                                    formatShiftDuration(session.workingDuration),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactShiftCell(
                                icon: Symbols.coffee,
                                iconColor: AppColors.warning,
                                label: 'Break',
                                value:
                                    formatShiftDuration(session.breakDuration),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AttendanceActionButton(
                    sessionState: session.state,
                    isBusy: false,
                    onPressed: () =>
                        _dispatchPrimaryAction(context, session.state),
                  ),
                  if (session.state == AttendanceSessionState.working) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context
                            .read<AttendanceBloc>()
                            .add(const BreakStartRequested()),
                        icon: const Icon(Symbols.coffee, size: 19),
                        label: const Text('Start Break'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.onBreak,
                          backgroundColor: AppColors.onBreak.withAlpha(14),
                          side: BorderSide(
                            color: AppColors.onBreak.withAlpha(130),
                          ),
                          minimumSize: const Size(double.infinity, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _dispatchPrimaryAction(
    BuildContext context,
    AttendanceSessionState sessionState,
  ) {
    final bloc = context.read<AttendanceBloc>();
    switch (sessionState) {
      case AttendanceSessionState.notStarted:
        bloc.add(const ClockInRequested());
      case AttendanceSessionState.working:
        bloc.add(const ClockOutRequested());
      case AttendanceSessionState.onBreak:
        bloc.add(const BreakEndRequested());
      case AttendanceSessionState.completed:
        break;
    }
  }
}

class _CompactShiftCell extends StatelessWidget {
  const _CompactShiftCell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withAlpha(22),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusNoticeCard extends StatelessWidget {
  const _StatusNoticeCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withAlpha(110)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Symbols.warning, size: 19, color: AppColors.warning),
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

class _AttendanceReportCard extends StatelessWidget {
  const _AttendanceReportCard({required this.history});
  final List<AttendanceHistorySession> history;

  @override
  Widget build(BuildContext context) {
    final totalDays = history.length;
    final completedDays = history
        .where(
          (h) =>
              h.status.toLowerCase().contains('complet') ||
              h.status.toLowerCase().contains('accept'),
        )
        .length;
    final partialDays =
        history.where((h) => h.status.toLowerCase().contains('partial')).length;
    final otherDays =
        (totalDays - completedDays - partialDays).clamp(0, totalDays);

    final totalWorked = Duration(
      seconds: history.fold<int>(0, (sum, h) => sum + h.workingSeconds),
    );
    final totalBreak = Duration(
      seconds: history.fold<int>(0, (sum, h) => sum + h.breakSeconds),
    );

    final recentSessions = history.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.cardSubtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Symbols.donut_large,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Attendance Report',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (history.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '$totalDays ${totalDays == 1 ? 'session' : 'sessions'}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (history.isEmpty)
            const EmptyStateWidget(
              icon: Symbols.bar_chart,
              message: 'No past sessions recorded yet.',
              detail: 'Completed shifts will summarize here.',
            )
          else ...[
            Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: CustomPaint(
                    painter: _OverviewDonutPainter(
                      completed: completedDays,
                      partial: partialDays,
                      other: otherDays,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$totalDays',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.0,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Overview',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LegendRow(
                        color: AppColors.primary,
                        label: 'Completed',
                        value: '$completedDays',
                      ),
                      const SizedBox(height: 7),
                      _LegendRow(
                        color: AppColors.success,
                        label: 'Partial',
                        value: '$partialDays',
                      ),
                      if (otherDays > 0) ...[
                        const SizedBox(height: 7),
                        _LegendRow(
                          color: AppColors.warning,
                          label: 'Other',
                          value: '$otherDays',
                        ),
                      ],
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'Worked: ${formatShiftDuration(totalWorked)} • Break: ${formatShiftDuration(totalBreak)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _UnderlineMetric(
                    value: '$totalDays',
                    label: 'Working Days',
                    lineColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _UnderlineMetric(
                    value: '$completedDays',
                    label: 'Completed',
                    lineColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _UnderlineMetric(
                    value: '$partialDays',
                    label: 'Partial',
                    lineColor: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Daily Report',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: history.take(7).toList().reversed.map((h) {
                  final hours = (h.workingSeconds / 3600).clamp(0.0, 12.0);
                  final ratio = (hours / 9.0).clamp(0.08, 1.0);
                  final (dayLabel, dateNum) = _dayAndNum(h.workDate);
                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${hours.toStringAsFixed(1)}h',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 14,
                          height: 64,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: AppColors.border.withAlpha(90),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Container(
                            width: 14,
                            height: 64 * ratio,
                            decoration: BoxDecoration(
                              gradient: hours >= 7.5
                                  ? AppGradients.brandVertical
                                  : null,
                              color: hours >= 7.5
                                  ? null
                                  : AppColors.primary.withAlpha(135),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dayLabel,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (dateNum.isNotEmpty)
                          Text(
                            dateNum,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            if (recentSessions.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Recent Shifts',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ...recentSessions.map((s) => _RecentShiftRow(session: s)),
            ],
          ],
        ],
      ),
    );
  }

  (String, String) _dayAndNum(String workDate) {
    try {
      final dt = DateTime.parse(workDate);
      return (DateFormat('E').format(dt).substring(0, 1), '${dt.day}');
    } catch (_) {
      final fallback = workDate.length >= 2
          ? workDate.substring(workDate.length - 2)
          : workDate;
      return (fallback, '');
    }
  }
}

class _RecentShiftRow extends StatelessWidget {
  const _RecentShiftRow({required this.session});
  final AttendanceHistorySession session;

  @override
  Widget build(BuildContext context) {
    final normalized = session.status.toUpperCase();
    final (label, color) = switch (normalized) {
      'COMPLETED' || 'ACCEPTED' => ('Completed', AppColors.success),
      'IN_PROGRESS' => ('In Progress', AppColors.primary),
      'PARTIAL' => ('Partial', AppColors.warning),
      _ => (session.status, AppColors.textSecondary),
    };

    String dateTitle = session.workDate;
    try {
      final dt = DateTime.parse(session.workDate);
      dateTitle = DateFormat('EEE, d MMM').format(dt);
    } catch (_) {}

    final timeFormat = DateFormat('HH:mm');
    final windowText = (session.clockInAt != null || session.clockOutAt != null)
        ? '${session.clockInAt != null ? timeFormat.format(session.clockInAt!.toLocal()) : '--:--'} – ${session.clockOutAt != null ? timeFormat.format(session.clockOutAt!.toLocal()) : '--:--'}'
        : '${session.eventCount} punches';

    final workedText = formatShiftDuration(
      Duration(seconds: session.workingSeconds),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  windowText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                workedText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _UnderlineMetric extends StatelessWidget {
  const _UnderlineMetric({
    required this.value,
    required this.label,
    required this.lineColor,
  });

  final String value;
  final String label;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 3.5,
          decoration: BoxDecoration(
            color: lineColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _OverviewDonutPainter extends CustomPainter {
  const _OverviewDonutPainter({
    required this.completed,
    required this.partial,
    required this.other,
  });

  final int completed;
  final int partial;
  final int other;

  @override
  void paint(Canvas canvas, Size size) {
    final total = completed + partial + other;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = AppColors.border.withAlpha(115)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (total == 0) {
      return;
    }

    final segments = [
      (completed, AppColors.primary),
      (partial, AppColors.success),
      (other, AppColors.warning),
    ];

    var startAngle = -math.pi / 2;
    for (final (count, color) in segments) {
      if (count <= 0) continue;
      final sweep = (count / total) * 2 * math.pi;
      final gap = count == total ? 0.0 : 0.06;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        math.max(0.02, sweep - gap),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _OverviewDonutPainter oldDelegate) =>
      oldDelegate.completed != completed ||
      oldDelegate.partial != partial ||
      oldDelegate.other != other;
}
