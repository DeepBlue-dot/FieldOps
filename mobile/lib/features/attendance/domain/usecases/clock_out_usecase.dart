import '../../../../core/location/location_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/security/biometric_authenticator.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';
import '../services/attendance_state_machine.dart';

enum ClockOutStep { checkingBiometrics, recording }

class ClockOutResult {
  const ClockOutResult({required this.event, this.location});

  final AttendanceEventEntity event;
  final LocationResult? location;
}

class ClockOutUseCase {
  const ClockOutUseCase({
    required AttendanceRepository repository,
    required LocationProvider locationProvider,
    required BiometricAuthenticator biometricAuthenticator,
  })  : _repo = repository,
        _location = locationProvider,
        _biometrics = biometricAuthenticator;

  final AttendanceRepository _repo;
  final LocationProvider _location;
  final BiometricAuthenticator _biometrics;

  Future<ClockOutResult> call({
    required String employeeId,
    required AttendanceSessionState currentState,
    void Function(ClockOutStep step)? onStep,
  }) async {
    if (!AttendanceStateMachine.canTransition(
      currentState,
      AttendanceEventType.clockOut,
    )) {
      throw const AttendanceException(
        message: 'Cannot clock out from the current shift state.',
        code: 'INVALID_TRANSITION',
      );
    }

    onStep?.call(ClockOutStep.checkingBiometrics);
    await requireBiometricVerification(
      _biometrics,
      'Verify your identity to clock out',
    );

    onStep?.call(ClockOutStep.recording);
    LocationResult? loc;
    try {
      loc = await _location.acquireLocation();
    } catch (_) {
      // Location is optional for clock-out
    }

    final recorded = await _repo.recordEvent(
      employeeId: employeeId,
      type: AttendanceEventType.clockOut,
      latitude: loc?.latitude,
      longitude: loc?.longitude,
      accuracyM: loc?.accuracyM,
    );

    return ClockOutResult(event: recorded, location: loc);
  }
}
