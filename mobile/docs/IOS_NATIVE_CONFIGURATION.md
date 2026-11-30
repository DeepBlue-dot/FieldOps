# iOS Native Configuration Requirements (Future Support)

**Status:** An `ios/` Runner project directory does **not** currently exist in this repository (`mobile/ios/` is absent). No unverified iOS native files or build claims are included in this release.

When iOS support is initialized (`flutter create --platforms=ios .`), configure the following minimum native keys in `ios/Runner/Info.plist`:

## 1. Required Permission Descriptions (`Info.plist`)

- `NSCameraUsageDescription`:
  Required before opening the front-facing camera during attendance Clock-In selfie verification.
  Recommended value:
  `"FieldOps uses the front camera during attendance clock-in to capture verification selfie evidence when required by your branch policy."`

- `NSLocationWhenInUseUsageDescription`:
  Required for foreground GPS acquisition and geofence evaluation during attendance events.
  Recommended value:
  `"FieldOps uses your location while clocking in or updating attendance to verify branch geofence attendance compliance."`

- `NSFaceIDUsageDescription`:
  Required by `local_auth` to prompt Face ID verification before Clock-In / Clock-Out.
  Recommended value:
  `"FieldOps uses Face ID or Touch ID to confirm device presence before recording attendance."`

## 2. Permissions Explicitly NOT Requested

- Do **not** add `NSMicrophoneUsageDescription` (audio is disabled in `FlutterCameraProvider` via `enableAudio: false`).
- Do **not** add `NSPhotoLibraryAddUsageDescription` or `NSPhotoLibraryUsageDescription` (selfies are encrypted inside private Application Support storage and never saved to Photos).
- Do **not** add `NSLocationAlwaysAndWhenInUseUsageDescription` unless background geofence monitoring is explicitly introduced.

## 3. Mock-Location Semantics on iOS

`LocationService.resolveMockStatus` currently reports `MockLocationStatus.unsupported` on non-Android platforms so iOS devices are never treated as negatively verified genuine without verified platform-specific checks.
