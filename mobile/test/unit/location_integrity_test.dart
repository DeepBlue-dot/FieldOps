import 'package:fieldops_mobile/core/location/geofence_calculator.dart';
import 'package:fieldops_mobile/core/location/location_integrity.dart';
import 'package:fieldops_mobile/core/location/location_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import '../helpers/test_fakes.dart';

Position _makePosition({
  double latitude = 9.0,
  double longitude = 38.75,
  double accuracy = 10.0,
  DateTime? timestamp,
  bool isMocked = false,
}) =>
    Position(
      longitude: longitude,
      latitude: latitude,
      timestamp: timestamp ?? DateTime.utc(2026, 11, 30, 8, 30),
      accuracy: accuracy,
      altitude: 2300.0,
      altitudeAccuracy: 5.0,
      heading: 0.0,
      headingAccuracy: 1.0,
      speed: 0.0,
      speedAccuracy: 1.0,
      isMocked: isMocked,
    );

void main() {
  final fixedNow = DateTime.utc(2026, 11, 30, 8, 31);
  final policy = makeTestPolicy(
    latitude: 9.0,
    longitude: 38.75,
    radiusMeters: 150,
    maxAccuracyMeters: 50.0,
  );
  final validator = LocationIntegrityValidator(clock: () => fixedNow);

  group('Phase B — Mock-location detection (LocationService)', () {
    test('1. Android mock-location detected sets MockLocationStatus.detected', () async {
      final service = LocationService(
        platformOverride: TargetPlatform.android,
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        getCurrentPositionFn: () async => _makePosition(isMocked: true),
      );

      final loc = await service.acquireLocation();
      expect(loc.mockStatus, MockLocationStatus.detected);
      expect(loc.platform, 'ANDROID');
      expect(loc.latitude, 9.0);
      expect(loc.accuracyM, 10.0);
    });

    test('2. Android mock-location not detected sets MockLocationStatus.notDetected', () async {
      final service = LocationService(
        platformOverride: TargetPlatform.android,
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.always,
        getCurrentPositionFn: () async => _makePosition(isMocked: false),
      );

      final loc = await service.acquireLocation();
      expect(loc.mockStatus, MockLocationStatus.notDetected);
      expect(loc.platform, 'ANDROID');
    });

    test('3. Unsupported platform never marks mock-location as notDetected', () async {
      final service = LocationService(
        platformOverride: TargetPlatform.iOS,
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        getCurrentPositionFn: () async => _makePosition(isMocked: false),
      );

      final loc = await service.acquireLocation();
      expect(loc.mockStatus, MockLocationStatus.unsupported);
      expect(loc.mockStatus, isNot(MockLocationStatus.notDetected));
      expect(loc.platform, 'IOS');
    });

    test('4. Unavailable mock signal & missing location result are distinguished from negative', () {
      expect(
        LocationService.resolveMockStatus(
          platform: TargetPlatform.android,
          isMocked: null,
        ),
        MockLocationStatus.unavailable,
      );

      final verification = validator.validate(location: null, policy: policy);
      expect(verification.outcome, LocationVerificationOutcome.unavailable);
      expect(verification.mockStatus, MockLocationStatus.unavailable);
      expect(verification.canAutoApprove, isFalse);
    });
  });

  group('Phase C — Location integrity validator', () {
    test('5. Poor GPS accuracy fails verification with MAX_ACCURACY_EXCEEDED', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.0,
          longitude: 38.75,
          accuracyM: 120.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 10)),
          mockStatus: MockLocationStatus.notDetected,
        ),
        policy: policy,
      );

      expect(res.outcome, LocationVerificationOutcome.failed);
      expect(res.reasonCode, 'MAX_ACCURACY_EXCEEDED');
      expect(res.flags, contains(LocationIntegrityFlag.poorAccuracy));
      expect(res.canAutoApprove, isFalse);
    });

    test('6. Stale GPS timestamp fails verification with STALE_LOCATION', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.0,
          longitude: 38.75,
          accuracyM: 10.0,
          timestamp: fixedNow.subtract(const Duration(minutes: 10)),
          mockStatus: MockLocationStatus.notDetected,
        ),
        policy: policy,
      );

      expect(res.outcome, LocationVerificationOutcome.failed);
      expect(res.reasonCode, 'STALE_LOCATION');
      expect(res.flags, contains(LocationIntegrityFlag.staleTimestamp));
      expect(res.canAutoApprove, isFalse);
    });

    test('7. Invalid coordinates (NaN, out-of-range, null-island) fail verification', () {
      for (final bad in [
        LocationResult(
          latitude: double.nan,
          longitude: 38.75,
          accuracyM: 10.0,
          timestamp: fixedNow,
        ),
        LocationResult(
          latitude: 95.0,
          longitude: 38.75,
          accuracyM: 10.0,
          timestamp: fixedNow,
        ),
        LocationResult(
          latitude: 0.0,
          longitude: 0.0,
          accuracyM: 10.0,
          timestamp: fixedNow,
        ),
      ]) {
        final res = validator.validate(location: bad, policy: policy);
        expect(res.outcome, LocationVerificationOutcome.failed);
        expect(res.reasonCode, 'INVALID_COORDINATES');
        expect(res.canAutoApprove, isFalse);
      }
    });

    test('8. Geofence accepted passes verification and permits auto-approval', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.0002,
          longitude: 38.75,
          accuracyM: 10.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 5)),
          mockStatus: MockLocationStatus.notDetected,
        ),
        policy: policy,
      );

      expect(res.geofence?.verdict, GeofenceVerdict.accept);
      expect(res.outcome, LocationVerificationOutcome.passed);
      expect(res.canAutoApprove, isTrue);
    });

    test('9. Geofence uncertain remains uncertain and prevents auto-approval', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.0014,
          longitude: 38.75,
          accuracyM: 25.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 5)),
          mockStatus: MockLocationStatus.notDetected,
        ),
        policy: policy,
      );

      expect(res.geofence?.verdict, GeofenceVerdict.uncertain);
      expect(res.outcome, LocationVerificationOutcome.uncertain);
      expect(res.canAutoApprove, isFalse);
    });

    test('10. Geofence rejected fails verification with GEOFENCE_REJECTED', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.01,
          longitude: 38.75,
          accuracyM: 10.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 5)),
          mockStatus: MockLocationStatus.notDetected,
        ),
        policy: policy,
      );

      expect(res.geofence?.verdict, GeofenceVerdict.reject);
      expect(res.outcome, LocationVerificationOutcome.failed);
      expect(res.reasonCode, 'GEOFENCE_REJECTED');
      expect(res.canAutoApprove, isFalse);
    });

    test('11. Suspicious movement accounts for time diff & accuracy circles', () {
      final prev = LocationResult(
        latitude: 9.0,
        longitude: 38.75,
        accuracyM: 10.0,
        timestamp: fixedNow.subtract(const Duration(seconds: 10)),
        mockStatus: MockLocationStatus.notDetected,
      );

      // Jumped ~1.1km in 5 seconds (~220 m/s) -> flagged suspicious.
      final jump = LocationResult(
        latitude: 9.01,
        longitude: 38.75,
        accuracyM: 10.0,
        timestamp: fixedNow.subtract(const Duration(seconds: 5)),
        mockStatus: MockLocationStatus.notDetected,
      );
      final flagged = validator.validate(
        location: jump,
        policy: makeTestPolicy(radiusMeters: 2000),
        previousObservation: prev,
      );
      expect(flagged.flags, contains(LocationIntegrityFlag.suspiciousMovement));
      expect(flagged.canAutoApprove, isFalse);

      // Modest shift within accuracy overlap -> NOT flagged as fraud.
      final jitter = LocationResult(
        latitude: 9.0004,
        longitude: 38.75,
        accuracyM: 40.0,
        timestamp: fixedNow.subtract(const Duration(seconds: 5)),
        mockStatus: MockLocationStatus.notDetected,
      );
      final ok = validator.validate(
        location: jitter,
        policy: policy,
        previousObservation: prev,
      );
      expect(ok.flags, isNot(contains(LocationIntegrityFlag.suspiciousMovement)));
    });

    test('12. Mock signal prevents automatic attendance approval without silently discarding', () {
      final res = validator.validate(
        location: LocationResult(
          latitude: 9.0,
          longitude: 38.75,
          accuracyM: 8.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 3)),
          mockStatus: MockLocationStatus.detected,
        ),
        policy: policy,
      );

      expect(res.geofence?.verdict, GeofenceVerdict.accept);
      expect(res.isMockSuspected, isTrue);
      expect(res.canAutoApprove, isFalse);
      expect(res.outcome, LocationVerificationOutcome.uncertain);
      expect(res.reasonCode, 'MOCK_LOCATION_SUSPECTED');
      expect(res.userMessage, isNotEmpty);

      // Strict policy variant explicitly returns failed instead of uncertain.
      final strictValidator = LocationIntegrityValidator(
        clock: () => fixedNow,
        config: const LocationIntegrityConfig(blockMockLocation: true),
      );
      final strictRes = strictValidator.validate(
        location: LocationResult(
          latitude: 9.0,
          longitude: 38.75,
          accuracyM: 8.0,
          timestamp: fixedNow.subtract(const Duration(seconds: 3)),
          mockStatus: MockLocationStatus.detected,
        ),
        policy: policy,
      );
      expect(strictRes.outcome, LocationVerificationOutcome.failed);
      expect(strictRes.canAutoApprove, isFalse);
    });
  });
}
