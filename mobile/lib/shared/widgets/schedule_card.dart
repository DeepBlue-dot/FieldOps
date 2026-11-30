import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../features/auth/domain/entities/employee.dart';
import '../theme/app_theme.dart';

/// Displays the employee's work schedule, active working days, today's shift hours
/// or rest-day state without fabricating missing schedule or break fields.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    this.nowOverride,
  });

  final WorkScheduleEntity schedule;
  final DateTime? nowOverride;

  static const _dayShort = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final now = nowOverride ?? DateTime.now();
    final todayDow = now.weekday;
    final version = schedule.activeVersion;
    final todayRule =
        version?.days.where((d) => d.dayOfWeek == todayDow).firstOrNull;
    final isWorkingToday = todayRule?.isWorkingDay ?? false;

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
              const Icon(
                Symbols.calendar_month,
                size: 19,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Today's Schedule",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    schedule.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (version == null || todayRule == null)
            const Text(
              'Schedule details unavailable.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            )
          else ...[
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isWorkingToday
                        ? AppColors.primaryContainer
                        : AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isWorkingToday
                          ? AppColors.primary.withAlpha(45)
                          : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    isWorkingToday ? Symbols.schedule : Symbols.weekend,
                    size: 20,
                    color: isWorkingToday
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWorkingToday ? 'Working Shift' : 'Rest / Off Day',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isWorkingToday
                            ? '${todayRule.startTime} – ${todayRule.endTime}'
                            : 'No shift scheduled for today',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isWorkingToday && version.lateGraceMinutes > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${version.lateGraceMinutes}m grace',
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (idx) {
                final dow = idx + 1;
                final rule = version.days
                    .where((d) => d.dayOfWeek == dow)
                    .firstOrNull;
                final working = rule?.isWorkingDay ?? false;
                final isToday = dow == todayDow;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: idx == 6 ? 0 : 6),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 30),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: isToday
                            ? (working
                                ? AppColors.primary
                                : AppColors.textSecondary)
                            : (working
                                ? AppColors.primaryContainer
                                : AppColors.surfaceSubtle),
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? null
                            : Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          _dayShort[idx],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isToday
                                ? Colors.white
                                : (working
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
