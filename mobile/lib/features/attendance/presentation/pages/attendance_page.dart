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
                branchLabel:
                    '${state.employee.branch.code} — ${state.employee.branch.name}',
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
    required this.branchLabel,
    required this.onRefresh,
  });

  final String branchLabel;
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
            12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Attendance',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      branchLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRefresh,
                tooltip: 'Refresh attendance',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.textPrimary,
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
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withAlpha(50),
                    width: 1.5,
                  ),
                ),
                child: Icon(icon, size: 32, color: AppColors.primaryDark),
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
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
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.6,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, d MMM yyyy').format(now),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: statusLabel,
                color: statusColor,
                icon: statusIcon,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _CompactShiftCell(
                        icon: Symbols.login,
                        label: 'In Time',
                        value: inLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CompactShiftCell(
                        icon: Symbols.logout,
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
                        label: 'Worked',
                        value: formatShiftDuration(session.workingDuration),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CompactShiftCell(
                        icon: Symbols.coffee,
                        label: 'Break',
                        value: formatShiftDuration(session.breakDuration),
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
            onPressed: () => _dispatchPrimaryAction(context, session.state),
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
                  side: BorderSide(color: AppColors.onBreak.withAlpha(130)),
                  minimumSize: const Size(double.infinity, 46),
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
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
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
          const Row(
            children: [
              Icon(Symbols.donut_large, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Expanded(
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
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.0,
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
                      const SizedBox(height: 6),
                      _LegendRow(
                        color: AppColors.success,
                        label: 'Partial',
                        value: '$partialDays',
                      ),
                      if (otherDays > 0) ...[
                        const SizedBox(height: 6),
                        _LegendRow(
                          color: AppColors.warning,
                          label: 'Other',
                          value: '$otherDays',
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        'Total worked: ${formatShiftDuration(totalWorked)}  •  Break: ${formatShiftDuration(totalBreak)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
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
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 108),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: history.take(7).toList().reversed.map((h) {
                  final hours = (h.workingSeconds / 3600).clamp(0.0, 12.0);
                  final ratio = (hours / 9.0).clamp(0.12, 1.0);
                  final dayLabel = _shortDay(h.workDate);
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
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 12,
                          height: 60 * ratio,
                          decoration: BoxDecoration(
                            color: hours >= 7.5
                                ? AppColors.primary
                                : AppColors.primary.withAlpha(115),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dayLabel,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _shortDay(String workDate) {
    try {
      final dt = DateTime.parse(workDate);
      return DateFormat('E').format(dt).substring(0, 1);
    } catch (_) {
      return workDate.length >= 2
          ? workDate.substring(workDate.length - 2)
          : workDate;
    }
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
          height: 3,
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

    if (total == 0) {
      final paint = Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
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
      final gap = count == total ? 0.0 : 0.05;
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
