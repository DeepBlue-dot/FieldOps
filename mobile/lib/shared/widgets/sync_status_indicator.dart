import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/sync/sync_status.dart';
import '../theme/app_theme.dart';
import 'metric_card.dart';
import 'status_pill.dart';

/// Compact synchronization tile used on the Home Dashboard.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    super.key,
    required this.pendingCount,
    this.snapshot,
  });

  final int pendingCount;
  final SyncSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final effectivePending = snapshot != null
        ? snapshot!.pendingCount + snapshot!.waitingForPreviousCount
        : pendingCount;

    final (label, subtitle, color, icon) =
        _resolveCompact(snapshot, effectivePending);

    return MetricCard(
      icon: icon,
      iconColor: color,
      label: 'Sync Status',
      value: label,
      subtitle: subtitle,
    );
  }

  static (String, String, Color, IconData) _resolveCompact(
    SyncSnapshot? snapshot,
    int pending,
  ) {
    if (snapshot?.state == SyncStateKind.syncing) {
      return ('Synchronizing', 'Uploading records...', AppColors.primary, Symbols.sync);
    }
    if (snapshot?.needsAttention == true ||
        snapshot?.state == SyncStateKind.requiresAttention) {
      return ('Needs Attention', 'Review in Attendance', AppColors.error, Symbols.warning);
    }
    if (snapshot?.state == SyncStateKind.pausedAuth) {
      return ('Sign In Needed', 'Session expired', AppColors.error, Symbols.lock_clock);
    }
    if (pending > 0 || snapshot?.state == SyncStateKind.waitingToSync) {
      final count = pending > 0 ? pending : 1;
      return ('$count Pending', 'Queued for sync', AppColors.warning, Symbols.cloud_upload);
    }
    return ('Synced', 'All events backed up', AppColors.success, Symbols.cloud_done);
  }
}

/// Detailed synchronization diagnostics & manual sync/retry card on AttendancePage.
class SyncObservabilityCard extends StatelessWidget {
  const SyncObservabilityCard({
    super.key,
    required this.snapshot,
    this.onSyncNow,
    this.onRetryFailed,
  });

  final SyncSnapshot snapshot;
  final VoidCallback? onSyncNow;
  final VoidCallback? onRetryFailed;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (snapshot.state) {
      SyncStateKind.syncing => (
        'Synchronizing...',
        AppColors.primary,
        Symbols.sync,
      ),
      SyncStateKind.waitingToSync => (
        'Waiting to synchronize',
        AppColors.warning,
        Symbols.schedule_send,
      ),
      SyncStateKind.synced => (
        'Successfully synchronized',
        AppColors.success,
        Symbols.cloud_done,
      ),
      SyncStateKind.pausedAuth => (
        'Sign in required to sync',
        AppColors.error,
        Symbols.lock_clock,
      ),
      SyncStateKind.requiresAttention => (
        'Requires attention',
        AppColors.error,
        Symbols.warning,
      ),
      SyncStateKind.idle => (
        'Idle',
        AppColors.notStarted,
        Symbols.cloud_queue,
      ),
    };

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
              Flexible(
                child: StatusPill(
                  label: label,
                  color: color,
                  icon: icon,
                  compact: true,
                ),
              ),
              const SizedBox(width: 8),
              if (snapshot.retryExhaustedCount > 0 && onRetryFailed != null)
                TextButton.icon(
                  onPressed: onRetryFailed,
                  icon: const Icon(Symbols.refresh, size: 16),
                  label: const Text('Retry Failed'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                  ),
                )
              else if (snapshot.pendingCount + snapshot.waitingForPreviousCount >
                      0 &&
                  onSyncNow != null)
                TextButton.icon(
                  onPressed: onSyncNow,
                  icon: const Icon(Symbols.sync, size: 16),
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
                  color: AppColors.error,
                ),
              if (snapshot.rejectedCount > 0)
                _CountChip(
                  label: 'Rejected',
                  count: snapshot.rejectedCount,
                  color: AppColors.error,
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
              ].join('  •  '),
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (snapshot.lastError != null && snapshot.lastError!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Last sync note: ${snapshot.lastError}',
              style: const TextStyle(fontSize: 11.5, color: AppColors.error),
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
        color: color ?? AppColors.textSecondary,
      ),
    );
  }
}
