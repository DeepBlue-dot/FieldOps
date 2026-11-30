import 'dart:math';

class GeofenceResult {
  const GeofenceResult({
    required this.verdict,
    required this.distanceMeters,
    required this.accuracyMeters,
    required this.radiusMeters,
  });

  final GeofenceVerdict verdict;
  final double distanceMeters;
  final double accuracyMeters;
  final double radiusMeters;

  bool get isAccepted => verdict == GeofenceVerdict.accept;
  bool get isRejected => verdict == GeofenceVerdict.reject;
  bool get isUncertain => verdict == GeofenceVerdict.uncertain;
}

enum GeofenceVerdict { accept, reject, uncertain }

class GeofenceCalculator {
  /// Haversine distance in metres between two coordinates.
  static double haversineDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const r = 6371000.0; // Earth radius metres
    final phi1 = lat1 * pi / 180;
    final phi2 = lat2 * pi / 180;
    final dPhi = (lat2 - lat1) * pi / 180;
    final dLambda = (lon2 - lon1) * pi / 180;

    final a = sin(dPhi / 2) * sin(dPhi / 2) +
        cos(phi1) * cos(phi2) * sin(dLambda / 2) * sin(dLambda / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  /// Conservative geofence check.
  /// ACCEPT when d + accuracy <= radius
  /// REJECT when d - accuracy > radius
  /// UNCERTAIN otherwise
  static GeofenceResult evaluate({
    required double userLat,
    required double userLon,
    required double branchLat,
    required double branchLon,
    required double accuracyM,
    required double radiusM,
  }) {
    final dist = haversineDistance(userLat, userLon, branchLat, branchLon);

    GeofenceVerdict verdict;
    if (dist + accuracyM <= radiusM) {
      verdict = GeofenceVerdict.accept;
    } else if (dist - accuracyM > radiusM) {
      verdict = GeofenceVerdict.reject;
    } else {
      verdict = GeofenceVerdict.uncertain;
    }

    return GeofenceResult(
      verdict: verdict,
      distanceMeters: dist,
      accuracyMeters: accuracyM,
      radiusMeters: radiusM,
    );
  }
}
