// Tests for geofence calculation

import 'package:flutter_test/flutter_test.dart';
import 'package:fieldops_mobile/core/location/geofence_calculator.dart';

void main() {
  group('GeofenceCalculator.haversineDistance', () {
    test('returns 0 for identical coordinates', () {
      final d = GeofenceCalculator.haversineDistance(9.0, 38.75, 9.0, 38.75);
      expect(d, closeTo(0, 0.1));
    });

    test('returns ~3.4km between Bole and Mexico branches', () {
      final d = GeofenceCalculator.haversineDistance(8.9806, 38.7578, 9.0107, 38.7613);
      expect(d, greaterThan(3000));
      expect(d, lessThan(4000));
    });
  });

  group('GeofenceCalculator.evaluate', () {
    const branchLat = 9.0;
    const branchLon = 38.75;

    test('ACCEPT when d + accuracy <= radius', () {
      // User is very close — d ~= 50m, accuracy 20m, radius 150m → 70 <= 150
      final result = GeofenceCalculator.evaluate(
        userLat: 9.0004,
        userLon: 38.75,
        branchLat: branchLat,
        branchLon: branchLon,
        accuracyM: 20,
        radiusM: 150,
      );
      expect(result.verdict, GeofenceVerdict.accept);
    });

    test('REJECT when d - accuracy > radius', () {
      // User is 300m away, accuracy 20m, radius 150m → 280 > 150
      final result = GeofenceCalculator.evaluate(
        userLat: 9.003,
        userLon: 38.75,
        branchLat: branchLat,
        branchLon: branchLon,
        accuracyM: 20,
        radiusM: 150,
      );
      expect(result.verdict, GeofenceVerdict.reject);
    });

    test('UNCERTAIN in boundary zone', () {
      // User is 170m away, accuracy 30m, radius 150m
      // 170+30=200 > 150 (not accept), 170-30=140 <= 150 (not reject) → UNCERTAIN
      final result = GeofenceCalculator.evaluate(
        userLat: 9.0015,
        userLon: 38.75,
        branchLat: branchLat,
        branchLon: branchLon,
        accuracyM: 30,
        radiusM: 150,
      );
      expect(result.verdict, GeofenceVerdict.uncertain);
    });

    test('boundary condition: ACCEPT when d + accuracy == radius', () {
      final result = GeofenceCalculator.evaluate(
        userLat: branchLat,
        userLon: branchLon,
        branchLat: branchLat,
        branchLon: branchLon,
        accuracyM: 150,
        radiusM: 150,
      );
      expect(result.verdict, GeofenceVerdict.accept);
    });

    test('poor GPS accuracy yields UNCERTAIN even at branch center when accuracy > radius', () {
      final result = GeofenceCalculator.evaluate(
        userLat: branchLat,
        userLon: branchLon,
        branchLat: branchLat,
        branchLon: branchLon,
        accuracyM: 200,
        radiusM: 150,
      );
      expect(result.verdict, GeofenceVerdict.uncertain);
    });
  });
}
