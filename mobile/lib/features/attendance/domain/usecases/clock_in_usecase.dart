import '../../../../core/location/geofence_calculator.dart';
import '../../../../core/location/location_integrity.dart';
import '../../../../core/location/location_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/security/biometric_authenticator.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';
import '../services/attendance_state_machine.dart';

enum ClockInStep { checkingBiometrics, acquiringLocation, recording }

class ClockInResult {
  const ClockInResult({
    required this.event,
    required this.location,
    required this.geofence,
    required this.verification,
  });

  final AttendanceEventEntity event;
  final LocationResult location;
  final GeofenceResult geofence;
  final LocationVerificationResult verification;
}

class ClockInPreparedData {
  const ClockInPreparedData({
    required this.policy,
    required this.location,
    required this.geofence,
    required this.verification,
  });

  final BranchPolicyEntity policy;
  final LocationResult location;
  final GeofenceResult geofence;
  final LocationVerificationResult verification;
}

class ClockInUseCase {
  const ClockInUseCase({
    required AttendanceRepository repository,
    required LocationProvider locationProvider,
    required BiometricAuthenticator biometricAuthenticator,
    LocationIntegrityValidator locationValidator =
        const LocationIntegrityValidator(),
    AccountLocationHistory? locationHistory,
  })  : _repo = repository,
        _location = locationProvider,
        _biometrics = biometricAuthenticator,
        _validator = locationValidator,
        _locationHistory = locationHistory;

  final AttendanceRepository _repo;
  final LocationProvider _location;
  final BiometricAuthenticator _biometrics;
  final LocationIntegrityValidator _validator;
  final AccountLocationHistory? _locationHistory;

  Future<ClockInPreparedData> verifyBeforeRecording({
    required String employeeId,
    required AttendanceSessionState currentState,
    void Function(ClockInStep step)? onStep,
  }) async {
    if (!AttendanceStateMachine.canTransition(
      currentState,
      AttendanceEventType.clockIn,
    )) {
      throw const AttendanceException(
        message: 'Cannot clock in from the current shift state.',
        code: 'INVALID_TRANSITION',
      );
    }

    onStep?.call(ClockInStep.checkingBiometrics);
    await requireBiometricVerification(
      _biometrics,
      'Verify your identity to clock in',
    );

    onStep?.call(ClockInStep.acquiringLocation);
    final policy = await _repo.ensureContext();
    final loc = await _location.acquireLocation();

    final verification = _validator.validate(
      location: loc,
      policy: policy,
      previousObservation: _locationHistory?.latestFor(employeeId),
    );

    if (verification.isFailed) {
      throw AttendanceException(
        message: verification.userMessage ?? 'Location verification failed.',
        code: verification.reasonCode ?? 'LOCATION_VERIFICATION_FAILED',
      );
    }

    final geo = verification.geofence ??
        GeofenceCalculator.evaluate(
          userLat: loc.latitude,
          userLon: loc.longitude,
          branchLat: policy.latitude,
          branchLon: policy.longitude,
          accuracyM: loc.accuracyM,
          radiusM: policy.geofenceRadiusMeters.toDouble(),
        );

    return ClockInPreparedData(
      policy: policy,
      location: loc,
      geofence: geo,
      verification: verification,
    );
  }

  Future<ClockInResult> recordVerified({
    required String employeeId,
    required ClockInPreparedData prepared,
    SelfieEvidenceAttachment? selfieEvidence,
    void Function(ClockInStep step)? onStep,
  }) async {
    _locationHistory?.record(employeeId, prepared.location);

    final geoOutcomeName = switch (prepared.geofence.verdict) {
      GeofenceVerdict.accept => 'ACCEPT',
      GeofenceVerdict.uncertain => 'UNCERTAIN',
      GeofenceVerdict.reject => 'REJECT',
    };

    onStep?.call(ClockInStep.recording);
    final recorded = await _repo.recordEvent(
      employeeId: employeeId,
      type: AttendanceEventType.clockIn,
      latitude: prepared.location.latitude,
      longitude: prepared.location.longitude,
      accuracyM: prepared.location.accuracyM,
      locationTimestamp: prepared.location.timestamp,
      locationPlatform: prepared.location.platform,
      mockLocationStatus: prepared.location.mockStatus.apiValue,
      geofenceOutcome: geoOutcomeName,
      verificationStatus: prepared.verification.outcome.apiValue,
      securityReasonCode: prepared.verification.reasonCode,
      selfieEvidence: selfieEvidence,
    );

    return ClockInResult(
      event: recorded,
      location: prepared.location,
      geofence: prepared.geofence,
      verification: prepared.verification,
    );
  }

  Future<ClockInResult> call({
    required String employeeId,
    required AttendanceSessionState currentState,
    SelfieEvidenceAttachment? selfieEvidence,
    void Function(ClockInStep step)? onStep,
  }) async {
    final prepared = await verifyBeforeRecording(
      employeeId: employeeId,
      currentState: currentState,
      onStep: onStep,
    );
    return recordVerified(
      employeeId: employeeId,
      prepared: prepared,
      selfieEvidence: selfieEvidence,
      onStep: onStep,
    );
  }
}
