import 'location_service.dart';

enum LocationPermissionStatus { granted, denied, deniedForever }

/// Domain abstraction over device GPS / geolocation capabilities.
abstract interface class LocationProvider {
  /// Acquires a fresh GPS fix or throws [LocationException].
  Future<LocationResult> acquireLocation();

  /// Checks whether device location services (GPS) are currently enabled.
  Future<bool> isServiceEnabled();

  /// Checks current location permission status without prompting.
  Future<LocationPermissionStatus> checkPermission();
}
