import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../network/api_exceptions.dart';
import 'location_provider.dart';

/// Platform-aware mock-location status.
///
/// Unsupported platforms (e.g. non-Android in this build) and unavailable signals
/// are never reported as [notDetected] so they are never treated as verified genuine.
enum MockLocationStatus {
  detected,
  notDetected,
  unsupported,
  unavailable,
}

extension MockLocationStatusX on MockLocationStatus {
  String get apiValue => switch (this) {
        MockLocationStatus.detected => 'DETECTED',
        MockLocationStatus.notDetected => 'NOT_DETECTED',
        MockLocationStatus.unsupported => 'UNSUPPORTED',
        MockLocationStatus.unavailable => 'UNAVAILABLE',
      };

  static MockLocationStatus fromApiValue(String? value) => switch (value) {
        'DETECTED' => MockLocationStatus.detected,
        'NOT_DETECTED' => MockLocationStatus.notDetected,
        'UNSUPPORTED' => MockLocationStatus.unsupported,
        _ => MockLocationStatus.unavailable,
      };
}

class LocationResult {
  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.timestamp,
    this.mockStatus = MockLocationStatus.unavailable,
    this.platform,
  });

  final double latitude;
  final double longitude;
  final double accuracyM;
  final DateTime timestamp;
  final MockLocationStatus mockStatus;
  final String? platform;
}

class LocationService implements LocationProvider {
  LocationService({
    TargetPlatform? platformOverride,
    Future<Position> Function()? getCurrentPositionFn,
    Future<bool> Function()? isServiceEnabledFn,
    Future<LocationPermission> Function()? checkPermissionFn,
    Future<LocationPermission> Function()? requestPermissionFn,
  })  : _platformOverride = platformOverride,
        _getCurrentPositionFn = getCurrentPositionFn,
        _isServiceEnabledFn = isServiceEnabledFn,
        _checkPermissionFn = checkPermissionFn,
        _requestPermissionFn = requestPermissionFn;

  final TargetPlatform? _platformOverride;
  final Future<Position> Function()? _getCurrentPositionFn;
  final Future<bool> Function()? _isServiceEnabledFn;
  final Future<LocationPermission> Function()? _checkPermissionFn;
  final Future<LocationPermission> Function()? _requestPermissionFn;

  TargetPlatform get _platform => _platformOverride ?? defaultTargetPlatform;

  /// Resolves mock-location status in a platform-aware manner.
  static MockLocationStatus resolveMockStatus({
    required TargetPlatform platform,
    bool? isMocked,
  }) {
    if (platform != TargetPlatform.android) {
      return MockLocationStatus.unsupported;
    }
    if (isMocked == null) {
      return MockLocationStatus.unavailable;
    }
    return isMocked
        ? MockLocationStatus.detected
        : MockLocationStatus.notDetected;
  }

  static String platformApiName(TargetPlatform platform) => switch (platform) {
        TargetPlatform.android => 'ANDROID',
        TargetPlatform.iOS => 'IOS',
        _ => 'OTHER',
      };

  /// Acquires a fresh GPS fix for clock-in actions.
  @override
  Future<LocationResult> acquireLocation() async {
    // 1. Check if services enabled
    final enabled = await (_isServiceEnabledFn?.call() ??
        Geolocator.isLocationServiceEnabled());
    if (!enabled) {
      throw const LocationException(
        message: 'Location services are disabled. Please enable GPS.',
        code: 'GPS_DISABLED',
      );
    }

    // 2. Check/request permission
    var permission =
        await (_checkPermissionFn?.call() ?? Geolocator.checkPermission());
    if (permission == LocationPermission.denied) {
      permission =
          await (_requestPermissionFn?.call() ?? Geolocator.requestPermission());
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException(
        message: 'Location permission denied.',
        code: 'PERMISSION_DENIED',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        message:
            'Location permission permanently denied. Enable it in app settings.',
        code: 'PERMISSION_DENIED_FOREVER',
      );
    }

    // 3. Acquire fresh position
    try {
      final position = await (_getCurrentPositionFn?.call() ??
          Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.best,
              timeLimit: Duration(seconds: 15),
            ),
          ));

      final platform = _platform;
      final mockStatus = resolveMockStatus(
        platform: platform,
        isMocked: position.isMocked,
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyM: position.accuracy,
        timestamp: position.timestamp,
        mockStatus: mockStatus,
        platform: platformApiName(platform),
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        message: 'Location services are disabled.',
        code: 'GPS_DISABLED',
      );
    } catch (e) {
      throw LocationException(
        message: 'Could not obtain location: $e',
        code: 'ACQUISITION_FAILED',
      );
    }
  }

  @override
  Future<bool> isServiceEnabled() =>
      _isServiceEnabledFn?.call() ?? Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermissionStatus> checkPermission() async {
    final p =
        await (_checkPermissionFn?.call() ?? Geolocator.checkPermission());
    return switch (p) {
      LocationPermission.always || LocationPermission.whileInUse =>
        LocationPermissionStatus.granted,
      LocationPermission.deniedForever => LocationPermissionStatus.deniedForever,
      _ => LocationPermissionStatus.denied,
    };
  }
}
