import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/dependencies.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../../auth/domain/entities/employee.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.loadInstallationId});

  final Future<String?> Function()? loadInstallationId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final isOffline = state is AuthOffline;
          final employee = switch (state) {
            AuthAuthenticated(employee: final e) => e,
            AuthOffline(employee: final e) => e,
            _ => null,
          };

          if (employee == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return CustomScrollView(
            slivers: [
              _ProfileSliverHeader(employee: employee, isOffline: isOffline),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _QuickOverviewCard(
                        employee: employee,
                        isOffline: isOffline,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const _SectionLabel(label: 'Work Information'),
                      const SizedBox(height: AppSpacing.sm),
                      _WorkInfoCard(employee: employee),
                      if (employee.workSchedule.activeVersion != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        const _SectionLabel(label: 'Weekly Schedule'),
                        const SizedBox(height: AppSpacing.sm),
                        _WeeklyScheduleCard(
                          schedule: employee.workSchedule,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      const _SectionLabel(label: 'Device & Connection'),
                      const SizedBox(height: AppSpacing.sm),
                      _DeviceInfoCard(loadInstallationId: loadInstallationId),
                      const SizedBox(height: AppSpacing.xl),
                      _SignOutButton(
                        onConfirmed: () => context.read<AuthCubit>().logout(),
                      ),
                    ],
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

// -- Sliver header with decorative backdrop and collapsible title --------------

class _ProfileSliverHeader extends StatelessWidget {
  const _ProfileSliverHeader({
    required this.employee,
    required this.isOffline,
  });

  final EmployeeEntity employee;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 230,
      pinned: true,
      backgroundColor: AppColors.primaryDark,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topPadding = MediaQuery.of(context).padding.top;
          final collapsedHeight = kToolbarHeight + topPadding;
          final isCollapsed = constraints.maxHeight <= collapsedHeight + 24;

          return FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            title: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: isCollapsed ? 1.0 : 0.0,
              child: Text(
                employee.fullName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            titlePadding: const EdgeInsetsDirectional.only(
              start: 16,
              bottom: 16,
            ),
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.brandVertical,
              ),
              child: Stack(
                children: [
                  // Subtle decorative circles for visual depth
                  Positioned(
                    top: -30,
                    right: -20,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(18),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: -40,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(14),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Avatar with online/offline dot indicator
                            Stack(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withAlpha(140),
                                      width: 3,
                                    ),
                                    color: Colors.white.withAlpha(46),
                                  ),
                                  child: Center(
                                    child: Text(
                                      employee.initials,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 2,
                                  bottom: 2,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: isOffline
                                          ? AppColors.onBreak
                                          : AppColors.synced,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.primaryDark,
                                        width: 2.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              employee.fullName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(32),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withAlpha(50),
                                ),
                              ),
                              child: Text(
                                '${employee.employeeNumber}  |  ${employee.branch.name}',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(235),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// -- Quick overview strip ----------------------------------------------------

class _QuickOverviewCard extends StatelessWidget {
  const _QuickOverviewCard({
    required this.employee,
    required this.isOffline,
  });

  final EmployeeEntity employee;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final isActive = employee.status.toUpperCase() == 'ACTIVE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: _OverviewItem(
              label: 'Account',
              child: StatusPill(
                label: isActive ? 'Active' : employee.status,
                color: isActive ? AppColors.clockedIn : AppColors.notStarted,
                icon: isActive
                    ? Icons.verified_rounded
                    : Icons.info_outline_rounded,
                compact: true,
              ),
            ),
          ),
          Container(height: 36, width: 1, color: Colors.grey[200]),
          Expanded(
            child: _OverviewItem(
              label: 'Session',
              child: StatusPill(
                label: isOffline ? 'Offline' : 'Online',
                color: isOffline ? AppColors.onBreak : AppColors.primary,
                icon: isOffline ? Icons.wifi_off_rounded : Icons.cloud_done_rounded,
                compact: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  const _OverviewItem({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.grey[500],
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

// -- Work information card ---------------------------------------------------

class _WorkInfoCard extends StatelessWidget {
  const _WorkInfoCard({required this.employee});

  final EmployeeEntity employee;

  @override
  Widget build(BuildContext context) {
    final version = employee.workSchedule.activeVersion;
    final graceText = version != null
        ? 'Late grace: ${version.lateGraceMinutes}m  |  Early leave: ${version.earlyLeaveGraceMinutes}m'
        : null;

    return _InfoCard(
      items: [
        _InfoItem(
          icon: Icons.domain_rounded,
          title: 'Organization',
          subtitle: '${employee.organization.name} (${employee.organization.code})',
          extra: 'Timezone: ${employee.organization.timezone}',
        ),
        _InfoItem(
          icon: Icons.location_city_rounded,
          title: 'Assigned Branch',
          subtitle: '${employee.branch.name} (${employee.branch.code})',
          extra: employee.branch.address,
        ),
        _InfoItem(
          icon: Icons.schedule_rounded,
          title: 'Work Schedule',
          subtitle: employee.workSchedule.name,
          extra: graceText,
        ),
      ],
    );
  }
}

// -- Weekly schedule card ----------------------------------------------------

class _WeeklyScheduleCard extends StatelessWidget {
  const _WeeklyScheduleCard({required this.schedule});

  final WorkScheduleEntity schedule;

  static const _dayNames = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  @override
  Widget build(BuildContext context) {
    final days = [...?schedule.activeVersion?.days]
      ..sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
    final todayDow = DateTime.now().weekday;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: days.asMap().entries.map((entry) {
          final i = entry.key;
          final day = entry.value;
          final isToday = day.dayOfWeek == todayDow;
          final dayName = _dayNames[day.dayOfWeek] ?? 'Day ${day.dayOfWeek}';

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.primary.withAlpha(18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              dayName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    isToday ? FontWeight.bold : FontWeight.w500,
                                color: isToday
                                    ? AppColors.primary
                                    : Colors.grey[800],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isToday) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (day.isWorkingDay)
                      Text(
                        '${day.startTime} - ${day.endTime}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday ? AppColors.primary : Colors.grey[700],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Off Day',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (i < days.length - 1)
                Divider(height: 1, color: Colors.grey[100]),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// -- Device & connection card ------------------------------------------------

class _DeviceInfoCard extends StatelessWidget {
  const _DeviceInfoCard({this.loadInstallationId});

  final Future<String?> Function()? loadInstallationId;

  Future<String?> _resolveInstallationId() {
    if (loadInstallationId != null) return loadInstallationId!();
    if (getIt.isRegistered<SecureStorageService>()) {
      return getIt<SecureStorageService>().getInstallationId();
    }
    return Future.value(null);
  }

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      items: [
        _InfoItem(
          icon: Icons.dns_outlined,
          title: 'API Server',
          subtitle: AppConfig.devBaseUrl,
        ),
      ],
      trailing: FutureBuilder<String?>(
        future: _resolveInstallationId(),
        builder: (context, snap) {
          final id = snap.data;
          return _InfoItem(
            icon: Icons.smartphone_rounded,
            title: 'Device Installation ID',
            subtitle: id ?? (snap.connectionState == ConnectionState.waiting
                ? 'Loading...'
                : 'Unavailable'),
            subtitleSmall: true,
            action: id == null
                ? null
                : IconButton(
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    tooltip: 'Copy Installation ID',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: id));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Installation ID copied'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

// -- Sign out button with confirmation ---------------------------------------

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onConfirmed});

  final VoidCallback onConfirmed;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out? Any unsynced attendance events will remain safely stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              minimumSize: const Size(100, 42),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red[700],
        side: BorderSide(color: Colors.red[700]!),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: () => _confirmSignOut(context),
      icon: const Icon(Icons.logout_rounded),
      label: const Text(
        'Sign Out',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    );
  }
}

// -- Shared helpers ----------------------------------------------------------

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey[500],
        letterSpacing: 0.8,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.items, this.trailing});
  final List<_InfoItem> items;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final allItems = [...items, if (trailing != null) trailing!];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: allItems.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              item,
              if (i < allItems.length - 1)
                const Divider(height: 1, indent: 56, endIndent: 0),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.extra,
    this.subtitleSmall = false,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? extra;
  final bool subtitleSmall;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 19, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: subtitleSmall ? 11 : 13,
                    color: Colors.grey[700],
                  ),
                ),
                if (extra != null && extra!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    extra!,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
