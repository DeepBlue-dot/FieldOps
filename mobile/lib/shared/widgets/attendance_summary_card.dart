import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../theme/app_theme.dart';

/// Primary dashboard summary card displaying today's attendance state,
/// clock-in/clock-out timestamps, and the primary state-driven action.
class AttendanceSummaryCard extends StatelessWidget {
  const AttendanceSummaryCard({
    super.key,
    required this.sessionState,
    required this.branchCode,
    required this.isBusy,
    required this.onPrimaryAction,
    this.clockInAt,
    this.clockOutAt,
    this.busyLabel,
    this.nowOverride,
  });

  final AttendanceSessionState sessionState;
  final String branchCode;
  final DateTime? clockInAt;
  final DateTime? clockOutAt;
  final bool isBusy;
  final String? busyLabel;
  final VoidCallback onPrimaryAction;
  final DateTime? nowOverride;

  @override
  Widget build(BuildContext context) {
    final now = nowOverride ?? DateTime.now();

    final (statusLabel, statusColor, statusIcon) = switch (sessionState) {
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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.heroBrand,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.cardElevated,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              top: -36,
              right: -24,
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
              bottom: -48,
              left: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(12),
                ),
              ),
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
                              DateFormat('EEEE, d MMM yyyy').format(now),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withAlpha(242),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(30),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white.withAlpha(40),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Symbols.location_on,
                                    size: 13,
                                    color: Colors.white.withAlpha(230),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Branch: $branchCode',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withAlpha(235),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppShadows.cardSubtle,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 15, color: statusColor),
                            const SizedBox(width: 5),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppShadows.cardSubtle,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TimeSlot(
                            label: 'Clock in',
                            time: clockInAt != null
                                ? DateFormat('hh:mm a')
                                    .format(clockInAt!.toLocal())
                                : '--:-- --',
                            icon: Symbols.login,
                            iconColor: AppColors.success,
                          ),
                        ),
                        Container(
                          height: 36,
                          width: 1,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: _TimeSlot(
                            label: 'Clock out',
                            time: clockOutAt != null
                                ? DateFormat('hh:mm a')
                                    .format(clockOutAt!.toLocal())
                                : '--:-- --',
                            icon: Symbols.logout,
                            iconColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AttendanceActionButton(
                    sessionState: sessionState,
                    isBusy: isBusy,
                    busyLabel: busyLabel,
                    onPressed: onPrimaryAction,
                    variant: AttendanceButtonVariant.onBrandCard,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSlot extends StatelessWidget {
  const _TimeSlot({
    required this.label,
    required this.time,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String time;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(22),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum AttendanceButtonVariant { onBrandCard, standard }

/// State-driven primary attendance action CTA shared cleanly across screens.
class AttendanceActionButton extends StatelessWidget {
  const AttendanceActionButton({
    super.key,
    required this.sessionState,
    required this.isBusy,
    required this.onPressed,
    this.busyLabel,
    this.variant = AttendanceButtonVariant.standard,
  });

  final AttendanceSessionState sessionState;
  final bool isBusy;
  final String? busyLabel;
  final VoidCallback onPressed;
  final AttendanceButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    if (isBusy) {
      final fg = variant == AttendanceButtonVariant.onBrandCard
          ? AppColors.primaryDark
          : Colors.white;
      final bg = variant == AttendanceButtonVariant.onBrandCard
          ? Colors.white.withAlpha(235)
          : AppColors.primary.withAlpha(180);
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            disabledBackgroundColor: bg,
            disabledForegroundColor: fg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          ),
          label: Text(busyLabel ?? 'Processing...'),
        ),
      );
    }

    if (variant == AttendanceButtonVariant.onBrandCard) {
      final (label, icon, fgColor) = switch (sessionState) {
        AttendanceSessionState.notStarted => (
          'Clock In Now',
          Symbols.fingerprint,
          AppColors.primaryDark,
        ),
        AttendanceSessionState.working => (
          'Manage Shift',
          Symbols.schedule,
          AppColors.primaryDark,
        ),
        AttendanceSessionState.onBreak => (
          'Resume Work',
          Symbols.play_arrow,
          AppColors.onBreak,
        ),
        AttendanceSessionState.completed => (
          'View Today Summary',
          Symbols.history,
          AppColors.primaryDark,
        ),
      };

      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: Colors.white,
            foregroundColor: fgColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: Icon(icon, size: 20),
          label: Text(label),
        ),
      );
    }

    final (label, icon, bgColor, enabled) = switch (sessionState) {
      AttendanceSessionState.notStarted => (
        'Clock In',
        Symbols.fingerprint,
        AppColors.primary,
        true,
      ),
      AttendanceSessionState.working => (
        'Clock Out',
        Symbols.fingerprint,
        AppColors.error,
        true,
      ),
      AttendanceSessionState.onBreak => (
        'Resume Work',
        Symbols.play_arrow,
        AppColors.onBreak,
        true,
      ),
      AttendanceSessionState.completed => (
        'Completed',
        Symbols.check_circle,
        AppColors.success,
        false,
      ),
    };

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          backgroundColor: bgColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primaryContainer,
          disabledForegroundColor: AppColors.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: Icon(icon, size: 21),
        label: Text(label),
      ),
    );
  }
}
