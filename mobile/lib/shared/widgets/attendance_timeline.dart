import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../theme/app_theme.dart';
import 'metric_card.dart';

/// Chronological today's attendance events timeline differentiating event types,
/// timestamps, location/mock indicators, and sync statuses.
class AttendanceTimeline extends StatelessWidget {
  const AttendanceTimeline({
    super.key,
    required this.events,
  });

  final List<AttendanceEventEntity> events;

  @override
  Widget build(BuildContext context) {
    final sorted = [...events]
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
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
                  Symbols.timeline,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  "Today's Events",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (sorted.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${sorted.length}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (sorted.isEmpty)
            const EmptyStateWidget(
              icon: Symbols.event_available,
              message: 'No events recorded today.',
              detail: 'Your clock-in, breaks, and clock-out will appear here.',
            )
          else
            ...sorted.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              final isLast = i == sorted.length - 1;
              return _TimelineEventRow(event: e, isLast: isLast);
            }),
        ],
      ),
    );
  }
}

class _TimelineEventRow extends StatelessWidget {
  const _TimelineEventRow({
    required this.event,
    required this.isLast,
  });

  final AttendanceEventEntity event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final (eventIcon, eventColor) = switch (event.eventType) {
      AttendanceEventType.clockIn => (Symbols.login, AppColors.success),
      AttendanceEventType.breakStart => (Symbols.coffee, AppColors.warning),
      AttendanceEventType.breakEnd => (Symbols.play_arrow, AppColors.primary),
      AttendanceEventType.clockOut => (Symbols.logout, AppColors.error),
    };

    final (badgeText, badgeColor) = switch (event.localStatus) {
      LocalSyncStatus.synced => ('Synced', AppColors.synced),
      LocalSyncStatus.awaitingEvidence => ('Awaiting Selfie', AppColors.warning),
      LocalSyncStatus.requiresReview => ('Needs Review', AppColors.warning),
      LocalSyncStatus.rejected => (
        event.lastError ?? 'Rejected',
        AppColors.rejected,
      ),
      LocalSyncStatus.retryExhausted => ('Retry Needed', AppColors.rejected),
      LocalSyncStatus.waitingForPrevious => ('Waiting', AppColors.warning),
      LocalSyncStatus.syncing => ('Syncing', AppColors.primary),
      LocalSyncStatus.pending => ('Pending', AppColors.warning),
    };

    final metaParts = <String>[
      DateFormat('HH:mm:ss').format(event.occurredAt.toLocal()),
      if (event.accuracyM != null) '±${event.accuracyM!.toStringAsFixed(0)}m GPS',
      if (event.mockLocationStatus == 'DETECTED') 'Mock flagged',
      if (event.requiresEvidence && event.localStatus == LocalSyncStatus.synced)
        'Selfie verified',
    ];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: eventColor.withAlpha(24),
                    shape: BoxShape.circle,
                    border: Border.all(color: eventColor.withAlpha(80)),
                  ),
                  child: Icon(eventIcon, size: 15, color: eventColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.eventType.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            metaParts.join('  •  '),
                            maxLines: 2,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withAlpha(22),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: badgeColor.withAlpha(72)),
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
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
