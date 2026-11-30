import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/location/geofence_calculator.dart';
import '../../core/location/location_service.dart';
import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../theme/app_theme.dart';
import 'metric_card.dart';

enum BranchVerificationStatus {
  insideArea,
  outsideArea,
  uncertain,
  gpsUnavailable,
  mockDetected,
}

class BranchVerificationEvaluation {
  const BranchVerificationEvaluation({
    required this.status,
    required this.headline,
    required this.explanation,
    this.distanceMeters,
    this.geofenceVerdict,
  });

  final BranchVerificationStatus status;
  final String headline;
  final String explanation;
  final double? distanceMeters;
  final GeofenceVerdict? geofenceVerdict;
}

/// Evaluates display verification status strictly from [BranchPolicyEntity],
/// [LocationResult], mock-location signal, and [GeofenceCalculator.evaluate].
BranchVerificationEvaluation evaluateBranchVerification({
  required BranchPolicyEntity? policy,
  required LocationResult? location,
}) {
  if (policy == null || location == null) {
    return const BranchVerificationEvaluation(
      status: BranchVerificationStatus.gpsUnavailable,
      headline: 'GPS Not Checked Yet',
      explanation:
          'A fresh GPS fix is acquired automatically when you clock in or refresh.',
    );
  }

  final dist = GeofenceCalculator.haversineDistance(
    location.latitude,
    location.longitude,
    policy.latitude,
    policy.longitude,
  );
  final geo = GeofenceCalculator.evaluate(
    userLat: location.latitude,
    userLon: location.longitude,
    branchLat: policy.latitude,
    branchLon: policy.longitude,
    accuracyM: location.accuracyM,
    radiusM: policy.geofenceRadiusMeters.toDouble(),
  );

  if (location.mockStatus == MockLocationStatus.detected) {
    return BranchVerificationEvaluation(
      status: BranchVerificationStatus.mockDetected,
      headline: 'Mock Location Detected',
      explanation:
          'A mock-location signal was detected on this device. This reading cannot be automatically approved and will be flagged for review.',
      distanceMeters: dist,
      geofenceVerdict: geo.verdict,
    );
  }

  if (location.accuracyM > policy.maxGpsAccuracyMeters) {
    return BranchVerificationEvaluation(
      status: BranchVerificationStatus.outsideArea,
      headline: 'Poor GPS Accuracy',
      explanation:
          'GPS error (±${location.accuracyM.toStringAsFixed(0)}m) exceeds the ${policy.maxGpsAccuracyMeters.toInt()}m policy limit. Move outdoors and try again.',
      distanceMeters: dist,
      geofenceVerdict: geo.verdict,
    );
  }

  return switch (geo.verdict) {
    GeofenceVerdict.accept => BranchVerificationEvaluation(
      status: BranchVerificationStatus.insideArea,
      headline: 'Inside Area',
      explanation:
          'Verified within ${policy.branchName} geofence (${dist.toStringAsFixed(0)}m from branch, ±${location.accuracyM.toStringAsFixed(0)}m accuracy).',
      distanceMeters: dist,
      geofenceVerdict: geo.verdict,
    ),
    GeofenceVerdict.uncertain => BranchVerificationEvaluation(
      status: BranchVerificationStatus.uncertain,
      headline: 'Uncertain Location',
      explanation:
          'Your GPS accuracy circle (±${location.accuracyM.toStringAsFixed(0)}m) overlaps the ${policy.geofenceRadiusMeters}m boundary. Verification is inconclusive.',
      distanceMeters: dist,
      geofenceVerdict: geo.verdict,
    ),
    GeofenceVerdict.reject => BranchVerificationEvaluation(
      status: BranchVerificationStatus.outsideArea,
      headline: 'Outside Area',
      explanation:
          'Located ${dist.toStringAsFixed(0)}m away from ${policy.branchName} (allowed ${policy.geofenceRadiusMeters}m radius).',
      distanceMeters: dist,
      geofenceVerdict: geo.verdict,
    ),
  };
}

/// Displays branch geofence verification status, distance, GPS accuracy,
/// and policy constraints cleanly without misleading progress bars.
class BranchVerificationCard extends StatelessWidget {
  const BranchVerificationCard({
    super.key,
    required this.policy,
    this.location,
    this.onRefresh,
  });

  final BranchPolicyEntity? policy;
  final LocationResult? location;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final eval = evaluateBranchVerification(
      policy: policy,
      location: location,
    );

    final (statusColor, statusBg, statusIcon) = switch (eval.status) {
      BranchVerificationStatus.insideArea => (
        AppColors.success,
        AppColors.success.withAlpha(20),
        Symbols.verified_user,
      ),
      BranchVerificationStatus.outsideArea => (
        AppColors.error,
        AppColors.error.withAlpha(18),
        Symbols.gpp_bad,
      ),
      BranchVerificationStatus.uncertain => (
        AppColors.warning,
        AppColors.warning.withAlpha(24),
        Symbols.gpp_maybe,
      ),
      BranchVerificationStatus.mockDetected => (
        AppColors.error,
        AppColors.error.withAlpha(22),
        Symbols.warning,
      ),
      BranchVerificationStatus.gpsUnavailable => (
        AppColors.textSecondary,
        AppColors.surfaceSubtle,
        Symbols.location_searching,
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
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.location_on,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Branch Location',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withAlpha(80)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            eval.headline,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (policy == null)
            const EmptyStateWidget(
              icon: Symbols.location_off,
              message: 'Branch policy not cached yet.',
              detail: 'Pull down or tap refresh to download branch geofence.',
            )
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withAlpha(65)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(statusIcon, size: 18, color: statusColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      eval.explanation,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: eval.status ==
                                BranchVerificationStatus.gpsUnavailable
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (eval.status == BranchVerificationStatus.gpsUnavailable &&
                      onRefresh != null)
                    TextButton(
                      onPressed: onRefresh,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Refresh'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _VerificationDetailCell(
                    label: 'Assigned Branch',
                    value: policy!.branchName,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _VerificationDetailCell(
                    label: 'Allowed Radius',
                    value:
                        '${policy!.geofenceRadiusMeters}m (max ±${policy!.maxGpsAccuracyMeters.toInt()}m)',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _VerificationDetailCell(
                    label: 'Current Distance',
                    value: eval.distanceMeters != null
                        ? '${eval.distanceMeters!.toStringAsFixed(0)}m away'
                        : 'Pending GPS',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _VerificationDetailCell(
                    label: 'GPS Accuracy',
                    value: location != null
                        ? '±${location!.accuracyM.toStringAsFixed(0)}m'
                        : 'Unavailable',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _VerificationDetailCell extends StatelessWidget {
  const _VerificationDetailCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border),
      ),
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
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
