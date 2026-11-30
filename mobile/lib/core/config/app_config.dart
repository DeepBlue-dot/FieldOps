// Core configuration — environment and API base URLs
class AppConfig {
  AppConfig._();

  static const String appName = 'FieldOps';
  static const String appVersion = '1.0.0';

  // Base URLs (override via --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 for emulator)
  // localhost:3000 is routed to the host PC via `adb reverse tcp:3000 tcp:3000` on real devices.
  static const String devBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );
  static const String prodBaseUrl = 'https://api.fieldops.example/api/v1';

  // Timeouts
  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 15000;

  // Sync
  static const int syncBatchSize = 50;
  static const int maxRetryAttempts = 5;
  static const int retryBaseDelaySeconds = 2;
  static const double retryBackoffMultiplier = 2.0;
  static const int retryMaxDelaySeconds = 300; // 5 minutes
  static const double retryJitterRatio = 0.2;

  // Location
  static const int locationTimeoutSeconds = 15;
  static const double defaultGeofenceRadius = 150.0;

  // Auth
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String deviceInstallationIdKey = 'device_installation_id';
  static const String contextTokenPrefix = 'context_token_';
}
