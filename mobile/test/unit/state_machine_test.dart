// State machine tests for attendance transitions

import 'package:flutter_test/flutter_test.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';

// Simple local state machine for testing (mirrors the domain logic)
AttendanceSessionState deriveState(List<AttendanceEventType> events) {
  var state = AttendanceSessionState.notStarted;
  for (final e in events) {
    state = switch ((state, e)) {
      (AttendanceSessionState.notStarted, AttendanceEventType.clockIn) => AttendanceSessionState.working,
      (AttendanceSessionState.working, AttendanceEventType.breakStart) => AttendanceSessionState.onBreak,
      (AttendanceSessionState.working, AttendanceEventType.clockOut) => AttendanceSessionState.completed,
      (AttendanceSessionState.onBreak, AttendanceEventType.breakEnd) => AttendanceSessionState.working,
      _ => state,
    };
  }
  return state;
}

void main() {
  group('Attendance State Machine', () {
    test('initial state is notStarted', () {
      expect(deriveState([]), AttendanceSessionState.notStarted);
    });

    test('CLOCK_IN → working', () {
      expect(deriveState([AttendanceEventType.clockIn]), AttendanceSessionState.working);
    });

    test('CLOCK_IN + BREAK_START → onBreak', () {
      expect(
        deriveState([AttendanceEventType.clockIn, AttendanceEventType.breakStart]),
        AttendanceSessionState.onBreak,
      );
    });

    test('CLOCK_IN + BREAK_START + BREAK_END → working', () {
      expect(
        deriveState([
          AttendanceEventType.clockIn,
          AttendanceEventType.breakStart,
          AttendanceEventType.breakEnd,
        ]),
        AttendanceSessionState.working,
      );
    });

    test('Full day → completed', () {
      expect(
        deriveState([
          AttendanceEventType.clockIn,
          AttendanceEventType.breakStart,
          AttendanceEventType.breakEnd,
          AttendanceEventType.clockOut,
        ]),
        AttendanceSessionState.completed,
      );
    });

    test('Invalid CLOCK_OUT from notStarted is ignored', () {
      expect(
        deriveState([AttendanceEventType.clockOut]),
        AttendanceSessionState.notStarted,
      );
    });
  });
}
