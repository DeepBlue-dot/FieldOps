import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/camera/camera_provider.dart';
import '../../../../core/di/dependencies.dart';
import '../../../../core/location/geofence_calculator.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../../../shared/widgets/timeline_row.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_bloc.dart';
import 'selfie_capture_page.dart';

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

  Future<void> _launchSelfieCapture(AttendanceSelfieRequired state) async {
    if (_openingSelfie || !mounted) return;
    _openingSelfie = true;
    try {
      final camera = widget.cameraProvider ?? getIt<CameraProvider>();
      final storage = widget.evidenceStorage ?? getIt<EvidenceStorageService>();
      final attachment = await Navigator.of(context).push<SelfieEvidenceAttachment?>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => SelfieCapturePage(
            cameraProvider: camera,
            evidenceStorage: storage,
            organizationId: state.organizationId,
            employeeId: state.employeeId,
          ),
        ),
      );
      if (!mounted) return;
      final bloc = context.read<AttendanceBloc>();
      if (attachment != null) {
        bloc.add(ClockInSelfieConfirmed(attachment));
      } else {
        bloc.add(const ClockInSelfieCancelled());
      }
    } finally {
      _openingSelfie = false;
    }
  }
  @override
  void initState() {
    super.initState();
    final bloc = context.read<AttendanceBloc>();
    if (bloc.state is AttendanceInitial) {
      bloc.add(const LoadAttendance());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<AttendanceBloc, AttendanceState>(
        listener: (context, state) {
          if (state is AttendanceActionSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.clockedIn,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          } else if (state is AttendanceFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red[700],
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          } else if (state is AttendanceSelfieRequired) {
            _launchSelfieCapture(state);
          }
        },
        builder: (context, state) {
          if (state is AttendanceLoading || state is AttendanceInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AttendanceLocationChecking) {
            return const _StatusWaitView(
              icon: Icons.gps_fixed_rounded,
              label: 'Acquiring GPS location...',
            );
          }
          if (state is AttendanceBiometricRequired) {
            return const _StatusWaitView(
              icon: Icons.fingerprint_rounded,
              label: 'Waiting for biometric verification...',
            );
          }
          if (state is AttendanceSelfieRequired) {
            return const _StatusWaitView(
              icon: Icons.camera_front_rounded,
              label: 'Opening selfie verification...',
            );
          }
          if (state is AttendanceActionInProgress) {
            return _StatusWaitView(
              icon: Icons.sync_rounded,
              label: state.action,
            );
          }
          if (state is! AttendanceReady) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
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
                    child: Column(
                      children: [
                        _CheckInHeroSection(state: state),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.sm,
                            AppSpacing.md,
                            AppSpacing.xl,
                          ),
                          child: Column(
                            children: [
                              if (state.statusBanner != null) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.amber[400]!,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.amber[900],
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          state.statusBanner!,
                                          style: TextStyle(
                                            color: Colors.amber[900],
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              if (state.syncSnapshot != null &&
                                  (state.syncSnapshot!.totalUnsynced > 0 ||
                                      state.syncSnapshot!.rejectedCount > 0 ||
                                      state.syncSnapshot!.syncedCount > 0 ||
                                      state.syncSnapshot!.lastError != null)) ...[
                                _SyncObservabilityCard(snapshot: state.syncSnapshot!),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              _BranchGeofenceCard(state: state),
                              const SizedBox(height: AppSpacing.md),
                              _TodayTimelineCard(events: state.session.events),
                              const SizedBox(height: AppSpacing.md),
                              _AttendanceReportCard(history: state.history),
                            ],
                          ),
                        ),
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

// -- Wait overlay ------------------------------------------------------------

class _StatusWaitView extends StatelessWidget {
  const _StatusWaitView({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                gradient: AppGradients.brandVertical,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.lg),
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// -- Inspo-style Check-In Hero with overlapping circular fingerprint button --

class _CheckInHeroSection extends StatelessWidget {
  const _CheckInHeroSection({required this.state});
  final AttendanceReady state;

  @override
  Widget build(BuildContext context) {
    final session = state.session;
    final bloc = context.read<AttendanceBloc>();
    final now = DateTime.now();

    final (
      buttonLabel,
      buttonIcon,
      ringColor,
      onTap,
    ) = switch (session.state) {
      AttendanceSessionState.notStarted => (
        'Clock in',
        Icons.fingerprint_rounded,
        AppColors.primary,
        () => bloc.add(const ClockInRequested()),
      ),
      AttendanceSessionState.working => (
        'Clock out',
        Icons.fingerprint_rounded,
        Colors.red[700]!,
        () => bloc.add(const ClockOutRequested()),
      ),
      AttendanceSessionState.onBreak => (
        'End break',
        Icons.play_arrow_rounded,
        AppColors.onBreak,
        () => bloc.add(const BreakEndRequested()),
      ),
      AttendanceSessionState.completed => (
        'Completed',
        Icons.check_rounded,
        AppColors.clockedIn,
        null,
      ),
    };

    final (statusLabel, statusColor, statusIcon) = switch (session.state) {
      AttendanceSessionState.notStarted => (
        'Not Started',
        AppColors.notStarted,
        Icons.radio_button_unchecked_rounded,
      ),
      AttendanceSessionState.working => (
        'Clocked In',
        AppColors.clockedIn,
        Icons.work_outline_rounded,
      ),
      AttendanceSessionState.onBreak => (
        'On Break',
        AppColors.onBreak,
        Icons.coffee_outlined,
      ),
      AttendanceSessionState.completed => (
        'Shift Complete',
        AppColors.completed,
        Icons.check_circle_outline_rounded,
      ),
    };

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Blue hero background
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 84),
              decoration: const BoxDecoration(
                gradient: AppGradients.brandVertical,
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Top bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Attendance',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (session.pendingCount > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                onTap: () => bloc.add(
                                  const AttendanceSyncRequested(),
                                ),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(36),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.sync_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Sync (${session.pendingCount})',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          InkWell(
                            onTap: () => bloc.add(
                              const AttendanceRefreshRequested(),
                            ),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withAlpha(90),
                                ),
                              ),
                              child: const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Big time + date
                    Text(
                      DateFormat('h:mm a').format(now),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, MMMM d, yyyy').format(now),
                      style: TextStyle(
                        color: Colors.white.withAlpha(215),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // White rounded sheet rising from the bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
              ),
            ),

            // Overlapping large circular fingerprint button
            Positioned(
              bottom: 4,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 118,
                  height: 118,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: ringColor, width: 3.5),
                    boxShadow: [
                      BoxShadow(
                        color: ringColor.withAlpha(55),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(buttonIcon, size: 46, color: ringColor),
                      const SizedBox(height: 4),
                      Text(
                        buttonLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: ringColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // Below-hero status + break button + clock times
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          child: Column(
            children: [
              StatusPill(
                label: statusLabel,
                color: statusColor,
                icon: statusIcon,
                compact: true,
              ),
              if (session.state == AttendanceSessionState.working) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: 180,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.onBreak,
                      side: const BorderSide(color: AppColors.onBreak),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () => bloc.add(const BreakStartRequested()),
                    icon: const Icon(Icons.coffee_rounded, size: 18),
                    label: const Text(
                      'Start Break',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              // Clock-in / Clock-out / Worked summary row (inspo bottom row)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEAEFF5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TimeChip(
                      icon: Icons.access_time_rounded,
                      label: 'In Time',
                      value: session.clockInAt != null
                          ? DateFormat('hh:mm a')
                              .format(session.clockInAt!.toLocal())
                          : '--:--',
                    ),
                    Container(height: 24, width: 1, color: Colors.grey[300]),
                    _TimeChip(
                      icon: Icons.access_time_rounded,
                      label: 'Out Time',
                      value: session.clockOutAt != null
                          ? DateFormat('hh:mm a')
                              .format(session.clockOutAt!.toLocal())
                          : '--:--',
                    ),
                    Container(height: 24, width: 1, color: Colors.grey[300]),
                    _TimeChip(
                      icon: Icons.timer_outlined,
                      label: 'Worked',
                      value: _fmtDuration(session.workingDuration),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A2138),
          ),
        ),
      ],
    );
  }
}

// -- Branch geofence card ----------------------------------------------------

class _BranchGeofenceCard extends StatelessWidget {
  const _BranchGeofenceCard({required this.state});
  final AttendanceReady state;

  @override
  Widget build(BuildContext context) {
    final policy = state.policy;
    final loc = state.lastLocation;
    double? dist;
    if (policy != null && loc != null) {
      dist = GeofenceCalculator.haversineDistance(
        loc.latitude,
        loc.longitude,
        policy.latitude,
        policy.longitude,
      );
    }

    final withinRange = dist != null && policy != null
        ? (dist - loc!.accuracyM) <= policy.geofenceRadiusMeters
        : null;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 6),
              const Text(
                'Branch Location',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const Spacer(),
              if (policy != null)
                Icon(
                  policy.isValid
                      ? Icons.verified_user_rounded
                      : Icons.warning_amber_rounded,
                  size: 18,
                  color: policy.isValid ? AppColors.synced : Colors.orange,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (policy == null)
            Text(
              'Branch policy not cached yet. Pull down to refresh.',
              style: TextStyle(color: Colors.grey[600]),
            )
          else ...[
            Text(
              policy.branchName,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 3),
            Text(
              'Radius: ${policy.geofenceRadiusMeters}m  |  Max GPS error: ${policy.maxGpsAccuracyMeters.toInt()}m',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            if (dist != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    withinRange == true
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 16,
                    color:
                        withinRange == true ? AppColors.clockedIn : Colors.red[700],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${dist.toStringAsFixed(0)}m away (±${loc!.accuracyM.toStringAsFixed(0)}m)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: withinRange == true
                          ? AppColors.clockedIn
                          : Colors.red[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (dist / policy.geofenceRadiusMeters).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    withinRange == true ? AppColors.clockedIn : Colors.red[700]!,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

// -- Today's events timeline -------------------------------------------------

class _TodayTimelineCard extends StatelessWidget {
  const _TodayTimelineCard({required this.events});
  final List<AttendanceEventEntity> events;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timeline_rounded, size: 18, color: AppColors.primary),
              SizedBox(width: 6),
              Text(
                "Today's Events",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'No events recorded today.',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          else
            ...events.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              final (badgeText, badgeColor) = switch (e.localStatus) {
                LocalSyncStatus.synced => ('Synced', AppColors.synced),
                LocalSyncStatus.rejected => (
                  e.lastError ?? 'Rejected',
                  AppColors.rejected,
                ),
                LocalSyncStatus.retryExhausted => (
                  'Retry Needed',
                  AppColors.rejected,
                ),
                LocalSyncStatus.waitingForPrevious => (
                  'Waiting',
                  AppColors.pending,
                ),
                LocalSyncStatus.syncing => ('Syncing', AppColors.primary),
                _ => ('Pending', AppColors.pending),
              };
              return TimelineRow(
                dotColor: badgeColor,
                title: e.eventType.label,
                subtitle: DateFormat('HH:mm:ss').format(e.occurredAt.toLocal()),
                isLast: i == events.length - 1,
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: badgeColor.withAlpha(76)),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// -- Inspo-style Attendance Report (Donut + Metrics + Daily Bar Chart) -------

class _AttendanceReportCard extends StatelessWidget {
  const _AttendanceReportCard({required this.history});
  final List<AttendanceHistorySession> history;

  @override
  Widget build(BuildContext context) {
    final totalDays = history.length;
    final completedDays = history
        .where((h) =>
            h.status.toLowerCase().contains('complet') ||
            h.status.toLowerCase().contains('accept'))
        .length;
    final partialDays = history
        .where((h) => h.status.toLowerCase().contains('partial'))
        .length;
    final otherDays = (totalDays - completedDays - partialDays).clamp(0, totalDays);

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.pie_chart_outline_rounded,
                  size: 18, color: AppColors.primary),
              SizedBox(width: 6),
              Text(
                'Attendance Report',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No past sessions recorded yet.',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          else ...[
            // Donut chart (inspo right screen)
            Center(
              child: SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _OverviewDonutPainter(
                    completed: completedDays,
                    partial: partialDays,
                    other: otherDays,
                  ),
                  child: const Center(
                    child: Text(
                      'Overview',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A2138),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            // 3-column metrics with colored underline bars (inspo style)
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
                    lineColor: const Color(0xFF1DE9B6),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _UnderlineMetric(
                    value: '$partialDays',
                    label: 'Partial',
                    lineColor: AppColors.onBreak,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Daily Report',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1A2138),
              ),
            ),
            const SizedBox(height: 12),
            // Daily bar chart
            SizedBox(
              height: 100,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: history.take(7).toList().reversed.map((h) {
                  final hours = (h.workingSeconds / 3600).clamp(0.0, 12.0);
                  final ratio = (hours / 9.0).clamp(0.12, 1.0);
                  final dayLabel = _shortDay(h.workDate);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${hours.toStringAsFixed(1)}h',
                        style: TextStyle(fontSize: 9.5, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 10,
                        height: 62 * ratio,
                        decoration: BoxDecoration(
                          color: hours >= 7.5
                              ? AppColors.primary
                              : AppColors.primary.withAlpha(105),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
      return workDate.length >= 2 ? workDate.substring(workDate.length - 2) : workDate;
    }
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
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A2138),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Container(
          height: 2.5,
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
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 20.0;

    if (total == 0) {
      final paint = Paint()
        ..color = Colors.grey[200]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    final segments = [
      (completed, AppColors.primary),
      (partial, const Color(0xFF1DE9B6)),
      (other, const Color(0xFFFFCA28)),
    ];

    double startAngle = -math.pi / 2;
    for (final (count, color) in segments) {
      if (count <= 0) continue;
      final sweep = (count / total) * 2 * math.pi;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep - 0.04,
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

// -- Sync observability card -------------------------------------------------

class _SyncObservabilityCard extends StatelessWidget {
  const _SyncObservabilityCard({required this.snapshot});
  final SyncSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (snapshot.state) {
      SyncStateKind.syncing => (
        'Synchronizing...',
        AppColors.primary,
        Icons.sync_rounded,
      ),
      SyncStateKind.waitingToSync => (
        'Waiting to synchronize',
        AppColors.onBreak,
        Icons.schedule_send_rounded,
      ),
      SyncStateKind.synced => (
        'Successfully synchronized',
        AppColors.synced,
        Icons.cloud_done_rounded,
      ),
      SyncStateKind.pausedAuth => (
        'Sign in required to sync',
        AppColors.rejected,
        Icons.lock_clock_rounded,
      ),
      SyncStateKind.requiresAttention => (
        'Requires attention',
        AppColors.rejected,
        Icons.warning_amber_rounded,
      ),
      SyncStateKind.idle => (
        'Idle',
        AppColors.notStarted,
        Icons.cloud_queue_rounded,
      ),
    };

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(label: label, color: color, icon: icon, compact: true),
              const Spacer(),
              if (snapshot.retryExhaustedCount > 0)
                TextButton.icon(
                  onPressed: () => context
                      .read<AttendanceBloc>()
                      .add(const AttendanceRetryExhaustedRequested()),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry Failed'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.rejected,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                  ),
                )
              else if (snapshot.pendingCount + snapshot.waitingForPreviousCount >
                  0)
                TextButton.icon(
                  onPressed: () => context
                      .read<AttendanceBloc>()
                      .add(const AttendanceSyncRequested()),
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: const Text('Sync Now'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _CountChip(label: 'Pending', count: snapshot.pendingCount),
              _CountChip(
                label: 'Waiting',
                count: snapshot.waitingForPreviousCount,
              ),
              _CountChip(label: 'Synced', count: snapshot.syncedCount),
              if (snapshot.retryExhaustedCount > 0)
                _CountChip(
                  label: 'Retry Exhausted',
                  count: snapshot.retryExhaustedCount,
                  color: AppColors.rejected,
                ),
              if (snapshot.rejectedCount > 0)
                _CountChip(
                  label: 'Rejected',
                  count: snapshot.rejectedCount,
                  color: AppColors.rejected,
                ),
            ],
          ),
          if (snapshot.lastAttemptAt != null ||
              snapshot.lastSuccessAt != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (snapshot.lastAttemptAt != null)
                  'Last attempt: ${DateFormat('HH:mm:ss').format(snapshot.lastAttemptAt!.toLocal())}',
                if (snapshot.lastSuccessAt != null)
                  'Last synced: ${DateFormat('HH:mm:ss').format(snapshot.lastSuccessAt!.toLocal())}',
              ].join('  |  '),
              style: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
            ),
          ],
          if (snapshot.lastError != null && snapshot.lastError!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Last sync note: ${snapshot.lastError}',
              style: TextStyle(fontSize: 11.5, color: Colors.red[700]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    this.color,
  });

  final String label;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $count',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color ?? Colors.grey[700],
      ),
    );
  }
}

// -- Clean bordered card -----------------------------------------------------

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEFF5)),
        boxShadow: AppShadows.cardSubtle,
      ),
      child: child,
    );
  }
}
