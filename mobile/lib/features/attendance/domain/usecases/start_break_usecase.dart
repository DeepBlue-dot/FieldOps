import '../../../../core/location/location_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';
import '../services/attendance_state_machine.dart';

class BreakEventResult {
  const BreakEventResult({required this.event, this.location});

  final AttendanceEventEntity event;
  final LocationResult? location;
}

class StartBreakUseCase {
  const StartBreakUseCase({
    required AttendanceRepository repository,
    required LocationProvider locationProvider,
  })  : _repo = repository,
        _location = locationProvider;

  final AttendanceRepository _repo;
  final LocationProvider _location;

  Future<BreakEventResult> call({
    required String employeeId,
    required AttendanceSessionState currentState,
  }) async {
    if (!AttendanceStateMachine.canTransition(
      currentState,
      AttendanceEventType.breakStart,
    )) {
      throw const AttendanceException(
        message: 'Cannot start break from the current shift state.',
        code: 'INVALID_TRANSITION',
      );
    }

    LocationResult? loc;
    try {
      loc = await _location.acquireLocation();
    } catch (_) {
      // Optional for breaks
    }

    final recorded = await _repo.recordEvent(
      employeeId: employeeId,
      type: AttendanceEventType.breakStart,
      latitude: loc?.latitude,
      longitude: loc?.longitude,
      accuracyM: loc?.accuracyM,
    );

    return BreakEventResult(event: recorded, location: loc);
  }
}
