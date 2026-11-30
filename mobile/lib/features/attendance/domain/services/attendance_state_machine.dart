import '../entities/attendance_entities.dart';

/// Pure domain state machine governing valid attendance transitions and durations.
class AttendanceStateMachine {
  AttendanceStateMachine._();

  static bool canTransition(
    AttendanceSessionState current,
    AttendanceEventType event,
  ) =>
      switch ((current, event)) {
        (AttendanceSessionState.notStarted, AttendanceEventType.clockIn) => true,
        (AttendanceSessionState.working, AttendanceEventType.breakStart) => true,
        (AttendanceSessionState.working, AttendanceEventType.clockOut) => true,
        (AttendanceSessionState.onBreak, AttendanceEventType.breakEnd) => true,
        _ => false,
      };

  static AttendanceSessionState nextState(
    AttendanceSessionState current,
    AttendanceEventType event,
  ) =>
      switch ((current, event)) {
        (AttendanceSessionState.notStarted, AttendanceEventType.clockIn) =>
          AttendanceSessionState.working,
        (AttendanceSessionState.working, AttendanceEventType.breakStart) =>
          AttendanceSessionState.onBreak,
        (AttendanceSessionState.working, AttendanceEventType.clockOut) =>
          AttendanceSessionState.completed,
        (AttendanceSessionState.onBreak, AttendanceEventType.breakEnd) =>
          AttendanceSessionState.working,
        _ => current,
      };

  static AttendanceSessionState deriveState(List<AttendanceEventEntity> events) {
    var state = AttendanceSessionState.notStarted;
    for (final e in events) {
      state = nextState(state, e.eventType);
    }
    return state;
  }

  static ({Duration working, Duration breaks}) computeDurations(
    List<AttendanceEventEntity> events,
  ) {
    var workingSecs = 0;
    var breakSecs = 0;
    DateTime? workStart;
    DateTime? breakStart;

    for (final e in events) {
      switch (e.eventType) {
        case AttendanceEventType.clockIn:
          workStart = e.occurredAt;
        case AttendanceEventType.breakStart:
          if (workStart != null) {
            workingSecs += e.occurredAt.difference(workStart).inSeconds.clamp(0, 86400);
            workStart = null;
          }
          breakStart = e.occurredAt;
        case AttendanceEventType.breakEnd:
          if (breakStart != null) {
            breakSecs += e.occurredAt.difference(breakStart).inSeconds.clamp(0, 86400);
            breakStart = null;
          }
          workStart = e.occurredAt;
        case AttendanceEventType.clockOut:
          if (workStart != null) {
            workingSecs += e.occurredAt.difference(workStart).inSeconds.clamp(0, 86400);
            workStart = null;
          }
      }
    }

    return (
      working: Duration(seconds: workingSecs),
      breaks: Duration(seconds: breakSecs),
    );
  }
}
