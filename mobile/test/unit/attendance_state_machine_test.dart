import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/domain/services/attendance_state_machine.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_fakes.dart';

void main() {
  group('AttendanceStateMachine', () {
    test('valid transitions match attendance lifecycle', () {
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.notStarted,
          AttendanceEventType.clockIn,
        ),
        isTrue,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.working,
          AttendanceEventType.breakStart,
        ),
        isTrue,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.onBreak,
          AttendanceEventType.breakEnd,
        ),
        isTrue,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.working,
          AttendanceEventType.clockOut,
        ),
        isTrue,
      );
    });

    test('rejects invalid transitions', () {
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.notStarted,
          AttendanceEventType.clockOut,
        ),
        isFalse,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.notStarted,
          AttendanceEventType.breakStart,
        ),
        isFalse,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.onBreak,
          AttendanceEventType.clockOut,
        ),
        isFalse,
      );
      expect(
        AttendanceStateMachine.canTransition(
          AttendanceSessionState.completed,
          AttendanceEventType.clockIn,
        ),
        isFalse,
      );
    });

    test('deriveState and computeDurations calculate working and break periods', () {
      final t0 = DateTime.utc(2026, 11, 30, 8, 0);
      final events = [
        makeTestEvent(id: '1', type: AttendanceEventType.clockIn, occurredAt: t0),
        makeTestEvent(
          id: '2',
          type: AttendanceEventType.breakStart,
          occurredAt: t0.add(const Duration(hours: 3)),
        ),
        makeTestEvent(
          id: '3',
          type: AttendanceEventType.breakEnd,
          occurredAt: t0.add(const Duration(hours: 4)),
        ),
        makeTestEvent(
          id: '4',
          type: AttendanceEventType.clockOut,
          occurredAt: t0.add(const Duration(hours: 9)),
        ),
      ];

      expect(
        AttendanceStateMachine.deriveState(events),
        AttendanceSessionState.completed,
      );
      final durations = AttendanceStateMachine.computeDurations(events);
      expect(durations.working, const Duration(hours: 8));
      expect(durations.breaks, const Duration(hours: 1));
    });
  });
}
