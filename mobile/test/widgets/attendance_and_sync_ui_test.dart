import 'dart:async';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/attendance/presentation/pages/attendance_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../helpers/test_fakes.dart';

class _MockAttendanceBloc extends Mock implements AttendanceBloc {}

void main() {
  late _MockAttendanceBloc attBloc;
  late StreamController<AttendanceState> attStream;

  setUpAll(() {
    registerFallbackValue(const LoadAttendance());
  });

  setUp(() {
    attBloc = _MockAttendanceBloc();
    attStream = StreamController<AttendanceState>.broadcast();
    when(() => attBloc.stream).thenAnswer((_) => attStream.stream);
    when(() => attBloc.add(any())).thenReturn(null);
  });

  tearDown(() async {
    await attStream.close();
  });

  Widget buildSubject() => MaterialApp(
        home: BlocProvider<AttendanceBloc>.value(
          value: attBloc,
          child: const AttendancePage(),
        ),
      );

  group('AttendancePage & Sync UI Widget Tests', () {
    testWidgets('shows Clock in control when not started and hides sync card when no pending events', (tester) async {
      final emp = makeTestEmployee();
      when(() => attBloc.state).thenReturn(
        AttendanceReady(
          employee: emp,
          session: const AttendanceSessionSummary(
            state: AttendanceSessionState.notStarted,
            workingDuration: Duration.zero,
            breakDuration: Duration.zero,
            events: [],
            pendingCount: 0,
            rejectedCount: 0,
          ),
          policy: makeTestPolicy(),
          syncSnapshot: const SyncSnapshot(state: SyncStateKind.idle),
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('Clock in'), findsOneWidget);
      expect(find.text('No events recorded today.'), findsOneWidget);
      expect(find.text('No past sessions recorded yet.'), findsOneWidget);
      expect(find.text('Waiting to synchronize'), findsNothing);
    });

    testWidgets('shows Start Break + Clock out when working, plus timeline and history', (tester) async {
      final emp = makeTestEmployee();
      final event = makeTestEvent(
        id: 'ev-1',
        type: AttendanceEventType.clockIn,
        status: LocalSyncStatus.synced,
      );
      when(() => attBloc.state).thenReturn(
        AttendanceReady(
          employee: emp,
          session: AttendanceSessionSummary(
            state: AttendanceSessionState.working,
            clockInAt: event.occurredAt,
            workingDuration: const Duration(hours: 2),
            breakDuration: Duration.zero,
            events: [event],
            pendingCount: 0,
            rejectedCount: 0,
          ),
          policy: makeTestPolicy(),
          history: [
            AttendanceHistorySession(
              id: 'h-1',
              workDate: '2026-11-29',
              status: 'COMPLETED',
              clockInAt: DateTime.utc(2026, 11, 29, 8, 30),
              workingSeconds: 28800,
              breakSeconds: 1800,
              eventCount: 4,
            ),
          ],
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('Clock out'), findsOneWidget);
      expect(find.text('Start Break'), findsOneWidget);
      expect(find.text('Clock In'), findsOneWidget);
      expect(find.text('Synced'), findsOneWidget);
      expect(find.text('Attendance Report'), findsOneWidget);
      expect(find.text('Daily Report'), findsOneWidget);
    });

    testWidgets('shows loading wait views for GPS and Biometrics', (tester) async {
      when(() => attBloc.state).thenReturn(const AttendanceLocationChecking());
      await tester.pumpWidget(buildSubject());
      expect(find.text('Acquiring GPS location...'), findsOneWidget);

      when(() => attBloc.state).thenReturn(const AttendanceBiometricRequired());
      attStream.add(const AttendanceBiometricRequired());
      await tester.pump();
      expect(find.text('Waiting for biometric verification...'), findsOneWidget);
    });

    testWidgets('displays snackbar for location rejection and biometric cancellation', (tester) async {
      when(() => attBloc.state).thenReturn(const AttendanceLoading());
      await tester.pumpWidget(buildSubject());

      attStream.add(const AttendanceFailure(
        message: 'Outside Bole Branch geofence (320m away, allowed 150m).',
        code: 'GEOFENCE_REJECTED',
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Outside Bole Branch geofence'), findsOneWidget);

      ScaffoldMessenger.of(tester.element(find.byType(AttendancePage)))
          .removeCurrentSnackBar();
      await tester.pump();

      attStream.add(const AttendanceFailure(
        message: 'Authentication was cancelled.',
        code: 'BIOMETRIC_CANCELLED',
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Authentication was cancelled.'), findsOneWidget);
    });

    testWidgets('Synchronization UI renders waiting, syncing, synced, and retry-exhausted states + manual retry', (tester) async {
      final emp = makeTestEmployee();
      AttendanceReady makeReady(SyncSnapshot snap) => AttendanceReady(
            employee: emp,
            session: const AttendanceSessionSummary(
              state: AttendanceSessionState.working,
              workingDuration: Duration.zero,
              breakDuration: Duration.zero,
              events: [],
              pendingCount: 1,
              rejectedCount: 0,
            ),
            syncSnapshot: snap,
          );

      // Waiting to synchronize
      final waiting = makeReady(const SyncSnapshot(
        state: SyncStateKind.waitingToSync,
        pendingCount: 2,
      ));
      when(() => attBloc.state).thenReturn(waiting);
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();
      expect(find.text('Waiting to synchronize'), findsOneWidget);
      expect(find.text('Pending: 2'), findsOneWidget);
      expect(find.text('Sync Now'), findsOneWidget);

      // Synchronizing
      final syncing = makeReady(const SyncSnapshot(
        state: SyncStateKind.syncing,
        pendingCount: 2,
      ));
      when(() => attBloc.state).thenReturn(syncing);
      attStream.add(syncing);
      await tester.pumpAndSettle();
      expect(find.text('Synchronizing...'), findsOneWidget);

      // Successfully synchronized
      final synced = makeReady(const SyncSnapshot(
        state: SyncStateKind.synced,
        syncedCount: 2,
      ));
      when(() => attBloc.state).thenReturn(synced);
      attStream.add(synced);
      await tester.pumpAndSettle();
      expect(find.text('Successfully synchronized'), findsOneWidget);

      // Retry-exhausted + error message + manual retry action
      final exhausted = makeReady(const SyncSnapshot(
        state: SyncStateKind.requiresAttention,
        retryExhaustedCount: 2,
        lastError: 'TIMEOUT',
      ));
      when(() => attBloc.state).thenReturn(exhausted);
      attStream.add(exhausted);
      await tester.pumpAndSettle();

      expect(find.text('Requires attention'), findsOneWidget);
      expect(find.text('Retry Exhausted: 2'), findsOneWidget);
      expect(find.text('Last sync note: TIMEOUT'), findsOneWidget);
      await tester.tap(find.text('Retry Failed'));
      verify(() => attBloc.add(const AttendanceRetryExhaustedRequested())).called(1);
    });
  });
}
