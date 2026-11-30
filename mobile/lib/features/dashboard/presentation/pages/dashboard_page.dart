import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/presentation/bloc/attendance_bloc.dart';
import '../../../auth/domain/entities/employee.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../../shared/widgets/status_pill.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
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
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final employee = switch (authState) {
          AuthAuthenticated(employee: final e) => e,
          AuthOffline(employee: final e) => e,
          _ => null,
        };

        return Scaffold(
          backgroundColor: Colors.white,
          body: employee == null
              ? const Center(child: CircularProgressIndicator())
              : BlocConsumer<AttendanceBloc, AttendanceState>(
                  listener: (context, attState) {
                    if (attState is AttendanceActionSaved) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(attState.message),
                          backgroundColor: AppColors.clockedIn,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    } else if (attState is AttendanceFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(attState.message),
                          backgroundColor: Colors.red[700],
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }
                  },
                  builder: (context, attState) {
                    final pending = attState is AttendanceReady
                        ? attState.session.pendingCount
                        : 0;
                    return Column(
                      children: [
                        _DashboardHeader(
                          employee: employee,
                          onRefresh: () => context
                              .read<AttendanceBloc>()
                              .add(const AttendanceRefreshRequested()),
                        ),
                        OfflineBanner(pendingCount: pending),
                        Expanded(
                          child: _DashboardContent(
                            employee: employee,
                            attendanceState: attState,
                          ),
                        ),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }
}

// -- Inspo-style blue header with avatar, greeting, and refresh button -------

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.employee,
    required this.onRefresh,
  });

  final EmployeeEntity employee;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.brandVertical,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            12,
            AppSpacing.md,
            18,
          ),
          child: Row(
            children: [
              // Circular avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(46),
                  border: Border.all(
                    color: Colors.white.withAlpha(180),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    employee.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Best wishes for your day!',
                      style: TextStyle(
                        color: Colors.white.withAlpha(210),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              // Translucent circle refresh button
              InkWell(
                onTap: onRefresh,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withAlpha(90)),
                    color: Colors.white.withAlpha(20),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -- Main dashboard body -----------------------------------------------------

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.employee,
    required this.attendanceState,
  });

  final EmployeeEntity employee;
  final AttendanceState attendanceState;

  @override
  Widget build(BuildContext context) {
    final ready =
        attendanceState is AttendanceReady ? attendanceState as AttendanceReady : null;
    final session = ready?.session;
    final sessionState = session?.state ?? AttendanceSessionState.notStarted;
    final isBusy = attendanceState is AttendanceLoading ||
        attendanceState is AttendanceLocationChecking ||
        attendanceState is AttendanceBiometricRequired ||
        attendanceState is AttendanceActionInProgress;

    final (statusLabel, statusColor, statusIcon) = switch (sessionState) {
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
        'Completed',
        AppColors.completed,
        Icons.check_circle_outline_rounded,
      ),
    };

    final now = DateTime.now();
    final todayDow = now.weekday;
    final todayRule = employee.workSchedule.activeVersion?.days
        .where((d) => d.dayOfWeek == todayDow)
        .firstOrNull;

    final pendingCount = session?.pendingCount ?? 0;
    final eventCount = session?.events.length ?? 0;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AttendanceBloc>().add(const AttendanceRefreshRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header: Today's Overview + View All
            Row(
              children: [
                const Text(
                  "Today's Overview",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2138),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/attendance'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick status + branch row (3 circular icon metrics like inspo)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniCircleStat(
                  icon: Icons.badge_outlined,
                  value: employee.employeeNumber,
                  label: 'Employee ID',
                ),
                _MiniCircleStat(
                  icon: Icons.location_on_outlined,
                  value: employee.branch.code,
                  label: employee.branch.name,
                ),
                _MiniCircleStat(
                  icon: statusIcon,
                  value: statusLabel,
                  label: 'Status',
                  iconColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Featured Blue Today Card (exact inspo style)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(65),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        DateFormat('d MMM, yyyy').format(now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          DateFormat('h:mm a').format(now),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // White inner split card: Clock In | Clock Out
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Clock in',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                session?.clockInAt != null
                                    ? DateFormat('hh:mm a')
                                        .format(session!.clockInAt!.toLocal())
                                    : '--:-- --',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A2138),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 32,
                          width: 1,
                          color: Colors.grey[300],
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Clock out',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                session?.clockOutAt != null
                                    ? DateFormat('hh:mm a')
                                        .format(session!.clockOutAt!.toLocal())
                                    : '--:-- --',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A2138),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 Summary Stat Grid (inspo style)
            Row(
              children: [
                Expanded(
                  child: _GridStatTile(
                    icon: Icons.timer_outlined,
                    iconColor: AppColors.primary,
                    label: 'Worked Time',
                    value: session != null
                        ? _fmtDuration(session.workingDuration)
                        : '0h 00m',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GridStatTile(
                    icon: Icons.coffee_outlined,
                    iconColor: AppColors.onBreak,
                    label: 'Break Time',
                    value: session != null
                        ? _fmtDuration(session.breakDuration)
                        : '0h 00m',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _GridStatTile(
                    icon: Icons.event_note_outlined,
                    iconColor: AppColors.secondary,
                    label: 'Today Events',
                    value: '$eventCount',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GridStatTile(
                    icon: (ready?.syncSnapshot?.needsAttention ?? false)
                        ? Icons.warning_amber_rounded
                        : pendingCount > 0
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                    iconColor: (ready?.syncSnapshot?.needsAttention ?? false)
                        ? AppColors.rejected
                        : pendingCount > 0
                            ? AppColors.onBreak
                            : AppColors.clockedIn,
                    label: 'Sync Queue',
                    value: (ready?.syncSnapshot?.needsAttention ?? false)
                        ? 'Needs Attention'
                        : pendingCount > 0
                            ? '$pendingCount Pending'
                            : 'Synced',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Action button
            if (isBusy)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              _buildActionButton(context, sessionState),

            const SizedBox(height: 20),

            // Today's Schedule section (clean list style like Upcoming Meeting)
            Row(
              children: [
                const Text(
                  "Today's Schedule",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2138),
                  ),
                ),
                const Spacer(),
                StatusPill(
                  label: employee.workSchedule.name,
                  color: AppColors.primary,
                  icon: Icons.schedule_rounded,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEAEFF5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(22),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.access_time_filled_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          todayRule != null && todayRule.isWorkingDay
                              ? 'Working Shift'
                              : 'Rest / Off Day',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF1A2138),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          todayRule != null
                              ? (todayRule.isWorkingDay
                                  ? '${todayRule.startTime} - ${todayRule.endTime}'
                                  : 'No shift scheduled today')
                              : 'Schedule details unavailable',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    AttendanceSessionState sessionState,
  ) {
    final bloc = context.read<AttendanceBloc>();
    return switch (sessionState) {
      AttendanceSessionState.notStarted => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => bloc.add(const ClockInRequested()),
        icon: const Icon(Icons.fingerprint_rounded),
        label: const Text('Clock In Now'),
      ),
      AttendanceSessionState.working => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => context.go('/attendance'),
        icon: const Icon(Icons.access_time_rounded),
        label: const Text('Manage Shift'),
      ),
      AttendanceSessionState.onBreak => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.onBreak,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => bloc.add(const BreakEndRequested()),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('End Break'),
      ),
      AttendanceSessionState.completed => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => context.go('/attendance'),
        icon: const Icon(Icons.history_rounded),
        label: const Text('View Today Summary'),
      ),
    };
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}

// -- Mini circle stat (inspo top row) ----------------------------------------

class _MiniCircleStat extends StatelessWidget {
  const _MiniCircleStat({
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(22),
                shape: BoxShape.circle,
                border: Border.all(color: iconColor.withAlpha(60)),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: Color(0xFF1A2138),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// -- 2x2 grid stat tile (inspo middle grid) ----------------------------------

class _GridStatTile extends StatelessWidget {
  const _GridStatTile({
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEFF5)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(24),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2138),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
