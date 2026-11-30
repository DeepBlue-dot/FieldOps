import 'dart:async';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:fieldops_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../helpers/test_fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

class _MockAttendanceBloc extends Mock implements AttendanceBloc {}

void main() {
  late _MockAuthCubit authCubit;
  late _MockAttendanceBloc attBloc;
  late StreamController<AuthState> authStream;
  late StreamController<AttendanceState> attStream;

  setUp(() {
    authCubit = _MockAuthCubit();
    attBloc = _MockAttendanceBloc();
    authStream = StreamController<AuthState>.broadcast();
    attStream = StreamController<AttendanceState>.broadcast();

    when(() => authCubit.stream).thenAnswer((_) => authStream.stream);
    when(() => attBloc.stream).thenAnswer((_) => attStream.stream);
  });

  tearDown(() async {
    await authStream.close();
    await attStream.close();
  });

  Widget buildSubject() => MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<AttendanceBloc>.value(value: attBloc),
        ],
        child: const MaterialApp(home: DashboardPage()),
      );

  group('DashboardPage Widget Tests', () {
    testWidgets('displays employee details, clocked-in status, and working duration', (tester) async {
      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
      when(() => attBloc.state).thenReturn(
        AttendanceReady(
          employee: emp,
          session: AttendanceSessionSummary(
            state: AttendanceSessionState.working,
            clockInAt: DateTime.utc(2026, 11, 30, 8, 0),
            workingDuration: const Duration(hours: 3, minutes: 30),
            breakDuration: const Duration(minutes: 15),
            events: [makeTestEvent()],
            pendingCount: 0,
            rejectedCount: 0,
          ),
          syncSnapshot: const SyncSnapshot(state: SyncStateKind.synced, syncedCount: 1),
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('Abebe Bikila'), findsOneWidget);
      expect(find.text('EMP-001'), findsOneWidget);
      expect(find.text('BOLE'), findsOneWidget);
      expect(find.text('Clocked In'), findsOneWidget);
      expect(find.text('3h 30m'), findsOneWidget);
      expect(find.text('0h 15m'), findsOneWidget);
      expect(find.text('Synced'), findsOneWidget);
      expect(find.text('Manage Shift'), findsOneWidget);
    });

    testWidgets('displays empty / not-started state with Clock In Now button', (tester) async {
      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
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
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('Not Started'), findsOneWidget);
      expect(find.text('0h 00m'), findsNWidgets(2));
      expect(find.text('Clock In Now'), findsOneWidget);
    });

    testWidgets('displays offline session with pending sync count', (tester) async {
      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthOffline(employee: emp));
      when(() => attBloc.state).thenReturn(
        AttendanceReady(
          employee: emp,
          session: AttendanceSessionSummary(
            state: AttendanceSessionState.working,
            workingDuration: const Duration(hours: 1),
            breakDuration: Duration.zero,
            events: [makeTestEvent(status: LocalSyncStatus.pending)],
            pendingCount: 1,
            rejectedCount: 0,
          ),
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('Abebe Bikila'), findsOneWidget);
      expect(find.text('1 Pending'), findsOneWidget);
    });
  });
}
