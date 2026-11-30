import 'dart:math' as math;

import '../../features/attendance/domain/entities/attendance_entities.dart';
import 'geofence_calculator.dart';
import 'location_service.dart';

/// Explicit outcome of multi-factor location integrity verification.
enum LocationVerificationOutcome {
  passed,
  uncertain,
  failed,
  unavailable,
}

extension LocationVerificationOutcomeX on LocationVerificationOutcome {
  String get apiValue => switch (this) {
        LocationVerificationOutcome.passed => 'PASSED',
        LocationVerificationOutcome.uncertain => 'UNCERTAIN',
        LocationVerificationOutcome.failed => 'FAILED',
        LocationVerificationOutcome.unavailable => 'UNAVAILABLE',
      };
}

enum LocationIntegrityFlag {
  mockLocationDetected,
  mockSignalUnsupported,
  mockSignalUnavailable,
  invalidCoordinates,
  staleTimestamp,
  futureTimestamp,
  poorAccuracy,
  geofenceUncertain,
  geofenceRejected,
  suspiciousMovement,
  inconsistentTimestamp,
}

class LocationIntegrityConfig {
  const LocationIntegrityConfig({
    this.maxLocationAge = const Duration(minutes: 2),
    this.maxFutureSkew = const Duration(minutes: 5),
    this.maxPlausibleSpeedMps = 50.0,
    this.minSuspiciousDistanceMeters = 100.0,
    this.blockMockLocation = false,
  });

  final Duration maxLocationAge;
  final Duration maxFutureSkew;
  final double maxPlausibleSpeedMps;
  final double minSuspiciousDistanceMeters;
  final bool blockMockLocation;
}

class LocationVerificationResult {
  const LocationVerificationResult({
    required this.outcome,
    required this.mockStatus,
    required this.flags,
    required this.canAutoApprove,
    this.geofence,
    this.reasonCode,
    this.userMessage,
    this.impliedSpeedMps,
  });

  const LocationVerificationResult.unavailable({
    this.reasonCode = 'LOCATION_UNAVAILABLE',
    this.userMessage = 'Location evidence is unavailable.',
  })  : outcome = LocationVerificationOutcome.unavailable,
        mockStatus = MockLocationStatus.unavailable,
        flags = const [],
        canAutoApprove = false,
        geofence = null,
        impliedSpeedMps = null;

  final LocationVerificationOutcome outcome;
  final GeofenceResult? geofence;
  final MockLocationStatus mockStatus;
  final List<LocationIntegrityFlag> flags;
  final bool canAutoApprove;
  final String? reasonCode;
  final String? userMessage;
  final double? impliedSpeedMps;

  bool get isPassed => outcome == LocationVerificationOutcome.passed;
  bool get isUncertain => outcome == LocationVerificationOutcome.uncertain;
  bool get isFailed => outcome == LocationVerificationOutcome.failed;
  bool get isUnavailable => outcome == LocationVerificationOutcome.unavailable;
  bool get isMockSuspected =>
      flags.contains(LocationIntegrityFlag.mockLocationDetected);
}

/// Evaluates location integrity checks alongside [GeofenceCalculator] without
/// replacing geofence math or altering uncertain-to-accepted verdicts.
class LocationIntegrityValidator {
  const LocationIntegrityValidator({
    this.config = const LocationIntegrityConfig(),
    DateTime Function()? clock,
  }) : _clock = clock;

  final LocationIntegrityConfig config;
  final DateTime Function()? _clock;

  static bool areCoordinatesValid(
    double latitude,
    double longitude,
    double accuracyM,
  ) {
    if (!latitude.isFinite || !longitude.isFinite || !accuracyM.isFinite) {
      return false;
    }
    if (latitude < -90.0 || latitude > 90.0) return false;
    if (longitude < -180.0 || longitude > 180.0) return false;
    if (latitude == 0.0 && longitude == 0.0) return false;
    if (accuracyM < 0.0) return false;
    return true;
  }

  LocationVerificationResult validate({
    LocationResult? location,
    required BranchPolicyEntity policy,
    LocationResult? previousObservation,
    DateTime? now,
  }) {
    if (location == null) {
      return const LocationVerificationResult.unavailable();
    }

    final flags = <LocationIntegrityFlag>[];
    final currentTime = (now ?? _clock?.call() ?? DateTime.now()).toUtc();
    final locationTime = location.timestamp.toUtc();

    // 1. Validate coordinate and accuracy bounds.
    if (!areCoordinatesValid(
      location.latitude,
      location.longitude,
      location.accuracyM,
    )) {
      flags.add(LocationIntegrityFlag.invalidCoordinates);
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.failed,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'INVALID_COORDINATES',
        userMessage:
            'Received invalid GPS coordinates. Move to an open area and try again.',
      );
    }

    // 2. Check timestamp freshness / clock skew.
    final age = currentTime.difference(locationTime);
    if (age > config.maxLocationAge) {
      flags.add(LocationIntegrityFlag.staleTimestamp);
    } else if (age < -config.maxFutureSkew) {
      flags.add(LocationIntegrityFlag.futureTimestamp);
    }

    // 3. Record mock-location indicator (preserving unsupported/unavailable).
    switch (location.mockStatus) {
      case MockLocationStatus.detected:
        flags.add(LocationIntegrityFlag.mockLocationDetected);
        break;
      case MockLocationStatus.unsupported:
        flags.add(LocationIntegrityFlag.mockSignalUnsupported);
        break;
      case MockLocationStatus.unavailable:
        flags.add(LocationIntegrityFlag.mockSignalUnavailable);
        break;
      case MockLocationStatus.notDetected:
        break;
    }

    // 4. Check GPS accuracy limit from branch policy.
    if (location.accuracyM > policy.maxGpsAccuracyMeters) {
      flags.add(LocationIntegrityFlag.poorAccuracy);
    }

    // 5. Evaluate movement plausibility against previous observation, accounting
    // for elapsed time and combined GPS accuracy uncertainty circles.
    double? impliedSpeedMps;
    if (previousObservation != null &&
        areCoordinatesValid(
          previousObservation.latitude,
          previousObservation.longitude,
          previousObservation.accuracyM,
        )) {
      final rawDistance = GeofenceCalculator.haversineDistance(
        previousObservation.latitude,
        previousObservation.longitude,
        location.latitude,
        location.longitude,
      );
      final uncertaintyMargin =
          previousObservation.accuracyM + location.accuracyM;
      final netDistance = math.max(0.0, rawDistance - uncertaintyMargin);
      final dtMillis = locationTime
          .difference(previousObservation.timestamp.toUtc())
          .inMilliseconds;

      if (dtMillis < 0) {
        flags.add(LocationIntegrityFlag.inconsistentTimestamp);
      } else if (dtMillis == 0) {
        if (netDistance > config.minSuspiciousDistanceMeters) {
          flags.add(LocationIntegrityFlag.suspiciousMovement);
          impliedSpeedMps = double.infinity;
        }
      } else if (netDistance > config.minSuspiciousDistanceMeters) {
        final dtSeconds = dtMillis / 1000.0;
        final speed = netDistance / dtSeconds;
        impliedSpeedMps = speed;
        if (speed > config.maxPlausibleSpeedMps) {
          flags.add(LocationIntegrityFlag.suspiciousMovement);
        }
      }
    }

    // 6. Preserve GeofenceCalculator evaluation without altering verdicts.
    final geo = GeofenceCalculator.evaluate(
      userLat: location.latitude,
      userLon: location.longitude,
      branchLat: policy.latitude,
      branchLon: policy.longitude,
      accuracyM: location.accuracyM,
      radiusM: policy.geofenceRadiusMeters.toDouble(),
    );

    if (geo.isRejected) {
      flags.add(LocationIntegrityFlag.geofenceRejected);
    } else if (geo.isUncertain) {
      flags.add(LocationIntegrityFlag.geofenceUncertain);
    }

    // 7. Determine overall verification outcome and auto-approval eligibility.
    if (flags.contains(LocationIntegrityFlag.poorAccuracy)) {
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.failed,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'MAX_ACCURACY_EXCEEDED',
        userMessage:
            'GPS accuracy (${location.accuracyM.toStringAsFixed(0)}m) exceeds the ${policy.maxGpsAccuracyMeters.toInt()}m limit. Move outdoors and try again.',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    if (flags.contains(LocationIntegrityFlag.geofenceRejected)) {
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.failed,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'GEOFENCE_REJECTED',
        userMessage:
            'Outside ${policy.branchName} geofence (${geo.distanceMeters.toStringAsFixed(0)}m away, allowed ${policy.geofenceRadiusMeters}m).',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    if (flags.contains(LocationIntegrityFlag.staleTimestamp) ||
        flags.contains(LocationIntegrityFlag.futureTimestamp)) {
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.failed,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'STALE_LOCATION',
        userMessage:
            'Location fix timestamp is out of date. Acquire a fresh GPS fix and try again.',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    if (flags.contains(LocationIntegrityFlag.mockLocationDetected)) {
      return LocationVerificationResult(
        outcome: config.blockMockLocation
            ? LocationVerificationOutcome.failed
            : LocationVerificationOutcome.uncertain,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'MOCK_LOCATION_SUSPECTED',
        userMessage:
            'A mock-location signal was detected on this device. Attendance cannot be automatically approved and will require supervisor review.',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    if (flags.contains(LocationIntegrityFlag.suspiciousMovement) ||
        flags.contains(LocationIntegrityFlag.inconsistentTimestamp)) {
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.uncertain,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'SUSPICIOUS_MOVEMENT',
        userMessage:
            'Inconsistent location movement was detected. Attendance will require supervisor review.',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    if (flags.contains(LocationIntegrityFlag.geofenceUncertain)) {
      return LocationVerificationResult(
        outcome: LocationVerificationOutcome.uncertain,
        geofence: geo,
        mockStatus: location.mockStatus,
        flags: List.unmodifiable(flags),
        canAutoApprove: false,
        reasonCode: 'LOCATION_UNCERTAIN',
        userMessage:
            'Your location is near the geofence boundary (${geo.distanceMeters.toStringAsFixed(0)}m ± ${location.accuracyM.toStringAsFixed(0)}m). Attendance has been marked for review.',
        impliedSpeedMps: impliedSpeedMps,
      );
    }

    return LocationVerificationResult(
      outcome: LocationVerificationOutcome.passed,
      geofence: geo,
      mockStatus: location.mockStatus,
      flags: List.unmodifiable(flags),
      canAutoApprove: true,
      impliedSpeedMps: impliedSpeedMps,
    );
  }
}

/// Stores the latest valid GPS observation per employee in memory so movement
/// checks remain account-isolated across logout and account switches.
class AccountLocationHistory {
  final Map<String, LocationResult> _latestByEmployee = {};

  LocationResult? latestFor(String employeeId) => _latestByEmployee[employeeId];

  void record(String employeeId, LocationResult location) {
    if (LocationIntegrityValidator.areCoordinatesValid(
      location.latitude,
      location.longitude,
      location.accuracyM,
    )) {
      _latestByEmployee[employeeId] = location;
    }
  }

  void clearFor(String employeeId) => _latestByEmployee.remove(employeeId);

  void clearAll() => _latestByEmployee.clear();
}
