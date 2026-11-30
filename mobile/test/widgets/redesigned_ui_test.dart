import 'dart:async';

import 'package:fieldops_mobile/core/location/geofence_calculator.dart';
import 'package:fieldops_mobile/core/location/location_service.dart';
import 'package:fieldops_mobile/core/router/app_router.dart';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/attendance/presentation/pages/attendance_page.dart';
import 'package:fieldops_mobile/features/auth/domain/entities/employee.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:fieldops_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fieldops_mobile/shared/theme/app_theme.dart';
import 'package:fieldops_mobile/shared/widgets/branch_verification_card.dart';
import 'package:fieldops_mobile/shared/widgets/schedule_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

class _MockAttendanceBloc extends Mock implements AttendanceBloc {}

LocationResult _makeLoc({
  required double lat,
  required double lon,
  double accuracyM = 12,
  MockLocationStatus mockStatus = MockLocationStatus.notDetected,
}) =>
    LocationResult(
      latitude: lat,
      longitude: lon,
      accuracyM: accuracyM,
      timestamp: DateTime.utc(2026, 11, 30, 9, 0),
      mockStatus: mockStatus,
      platform: 'ANDROID',
    );

EmployeeEntity _longNameEmployee() => EmployeeEntity(
      id: 'emp-long',
      employeeNumber: 'EMP-9042',
      fullName: 'Dr. Alemayehu Tadesse Wolde-Giorgis',
      status: 'ACTIVE',
      organization: const OrganizationEntity(
        id: 'org-1',
        code: 'fieldops-demo',
        name: 'FieldOps Enterprise Demo Organization',
        timezone: 'Africa/Addis_Ababa',
      ),
      branch: const BranchEntity(
        id: 'br-1',
        code: 'ETHIO-HQ',
        name: 'Addis Ababa Main Logistics & Regional Operations Center',
      ),
      workSchedule: WorkScheduleEntity(
        id: 'sched-1',
        name: 'Operations Standard Mon–Fri Extended Shift',
        activeVersion: WorkScheduleVersionEntity(
          id: 'sv-1',
          version: 1,
          lateGraceMinutes: 15,
          earlyLeaveGraceMinutes: 10,
          days: [
            for (var d = 1; d <= 5; d++)
              WorkScheduleDayEntity(
                dayOfWeek: d,
                startTime: '08:30',
                endTime: '17:30',
                isWorkingDay: true,
              ),
            const WorkScheduleDayEntity(
              dayOfWeek: 6,
              startTime: '00:00',
              endTime: '00:00',
              isWorkingDay: false,
            ),
            const WorkScheduleDayEntity(
              dayOfWeek: 7,
              startTime: '00:00',
              endTime: '00:00',
              isWorkingDay: false,
            ),
          ],
        ),
      ),
    );

void main() {
  late _MockAuthCubit authCubit;
  late _MockAttendanceBloc attBloc;
  late StreamController<AuthState> authStream;
  late StreamController<AttendanceState> attStream;

  setUpAll(() {
    registerFallbackValue(const LoadAttendance());
  });

  setUp(() {
    authCubit = _MockAuthCubit();
    attBloc = _MockAttendanceBloc();
    authStream = StreamController<AuthState>.broadcast();
    attStream = StreamController<AttendanceState>.broadcast();
    when(() => authCubit.stream).thenAnswer((_) => authStream.stream);
    when(() => attBloc.stream).thenAnswer((_) => attStream.stream);
    when(() => attBloc.add(any())).thenReturn(null);
  });

  tearDown(() async {
    await authStream.close();
    await attStream.close();
  });

  group('BranchVerificationCard 5-state honest geofence evaluation', () {
    final policy = makeTestPolicy(radiusMeters: 150, maxAccuracyMeters: 50);

    testWidgets('shows GPS Not Checked Yet when location is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BranchVerificationCard(policy: policy, location: null),
          ),
        ),
      );

      expect(find.text('GPS Not Checked Yet'), findsOneWidget);
      expect(find.textContaining('fresh GPS fix'), findsOneWidget);
    });

    testWidgets('shows Inside Area when clearly inside geofence', (tester) async {
      final loc = _makeLoc(lat: 9.0, lon: 38.75, accuracyM: 12);
      final eval = evaluateBranchVerification(policy: policy, location: loc);
      expect(eval.status, BranchVerificationStatus.insideArea);
      expect(eval.geofenceVerdict, GeofenceVerdict.accept);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BranchVerificationCard(policy: policy, location: loc),
          ),
        ),
      );

      expect(find.text('Inside Area'), findsOneWidget);
      expect(find.textContaining('Verified within Bole Branch'), findsOneWidget);
    });

    testWidgets('shows Uncertain Location when accuracy circle overlaps boundary', (tester) async {
      // ~140m north of branch with 40m accuracy -> dist + accuracy = 180 > 150, dist - accuracy = 100 <= 150
      final loc = _makeLoc(lat: 9.00126, lon: 38.75, accuracyM: 40);
      final eval = evaluateBranchVerification(policy: policy, location: loc);
      expect(eval.status, BranchVerificationStatus.uncertain);
      expect(eval.geofenceVerdict, GeofenceVerdict.uncertain);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BranchVerificationCard(policy: policy, location: loc),
          ),
        ),
      );

      expect(find.text('Uncertain Location'), findsOneWidget);
      expect(find.text('Inside Area'), findsNothing);
    });

    testWidgets('shows Outside Area when beyond geofence', (tester) async {
      final loc = _makeLoc(lat: 9.01, lon: 38.75, accuracyM: 10);
      final eval = evaluateBranchVerification(policy: policy, location: loc);
      expect(eval.status, BranchVerificationStatus.outsideArea);
      expect(eval.geofenceVerdict, GeofenceVerdict.reject);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BranchVerificationCard(policy: policy, location: loc),
          ),
        ),
      );

      expect(find.text('Outside Area'), findsOneWidget);
      expect(find.text('Inside Area'), findsNothing);
    });

    testWidgets('shows Mock Location Detected even if coordinates are inside branch', (tester) async {
      final loc = _makeLoc(
        lat: 9.0,
        lon: 38.75,
        accuracyM: 8,
        mockStatus: MockLocationStatus.detected,
      );
      final eval = evaluateBranchVerification(policy: policy, location: loc);
      expect(eval.status, BranchVerificationStatus.mockDetected);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BranchVerificationCard(policy: policy, location: loc),
          ),
        ),
      );

      expect(find.text('Mock Location Detected'), findsOneWidget);
      expect(find.text('Inside Area'), findsNothing);
    });
  });

  group('ScheduleCard Working vs Rest Day semantics', () {
    final emp = _longNameEmployee();

    testWidgets('renders Working Shift on Monday without invented break fields', (tester) async {
      // 2026-11-30 is Monday (weekday == 1)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ScheduleCard(
              schedule: emp.workSchedule,
              nowOverride: DateTime(2026, 11, 30, 9, 0),
            ),
          ),
        ),
      );

      expect(find.text('Working Shift'), findsOneWidget);
      expect(find.text('08:30 – 17:30'), findsOneWidget);
      expect(find.text('15m grace'), findsOneWidget);
      expect(find.text('Rest / Off Day'), findsNothing);
    });

    testWidgets('renders Rest / Off Day cleanly on Sunday without contradictory shift hours', (tester) async {
      // 2026-11-29 is Sunday (weekday == 7)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ScheduleCard(
              schedule: emp.workSchedule,
              nowOverride: DateTime(2026, 11, 29, 10, 0),
            ),
          ),
        ),
      );

      expect(find.text('Rest / Off Day'), findsOneWidget);
      expect(find.text('No shift scheduled for today'), findsOneWidget);
      expect(find.text('Working Shift'), findsNothing);
      expect(find.text('08:30 – 17:30'), findsNothing);
    });
  });

  group('Dashboard & Attendance responsive layout + busy state + MainShell', () {
    Future<void> pumpAtSize(
      WidgetTester tester,
      Size size,
      Widget child, {
      double textScale = 1.0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<AuthCubit>.value(value: authCubit),
                BlocProvider<AttendanceBloc>.value(value: attBloc),
              ],
              child: child,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Dashboard shows busy CTA while checking location without dropping card', (tester) async {
      final emp = _longNameEmployee();
      final ready = AttendanceReady(
        employee: emp,
        session: const AttendanceSessionSummary(
          state: AttendanceSessionState.notStarted,
          workingDuration: Duration.zero,
          breakDuration: Duration.zero,
          events: [],
          pendingCount: 0,
          rejectedCount: 0,
        ),
      );
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
      when(() => attBloc.state).thenReturn(ready);

      await pumpAtSize(tester, const Size(360, 760), const DashboardPage());
      expect(find.text('Clock In Now'), findsOneWidget);

      when(() => attBloc.state).thenReturn(const AttendanceLocationChecking());
      attStream.add(const AttendanceLocationChecking());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Checking location...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Dashboard renders cleanly at 360px + 1.5x text scale with long names', (tester) async {
      final emp = _longNameEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
      when(() => attBloc.state).thenReturn(
        AttendanceReady(
          employee: emp,
          session: AttendanceSessionSummary(
            state: AttendanceSessionState.working,
            clockInAt: DateTime.utc(2026, 11, 30, 8, 30),
            workingDuration: const Duration(hours: 4, minutes: 15),
            breakDuration: const Duration(minutes: 20),
            events: [
              makeTestEvent(id: 'ev-1', type: AttendanceEventType.clockIn),
            ],
            pendingCount: 1,
            rejectedCount: 0,
          ),
          syncSnapshot: const SyncSnapshot(
            state: SyncStateKind.waitingToSync,
            pendingCount: 1,
          ),
        ),
      );

      await pumpAtSize(
        tester,
        const Size(360, 760),
        const DashboardPage(),
        textScale: 1.5,
      );

      expect(find.text('Dr. Alemayehu Tadesse Wolde-Giorgis'), findsOneWidget);
      expect(find.text('4h 15m'), findsOneWidget);
      expect(find.text('1 Pending'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AttendancePage renders cleanly at 360px + 1.5x text scale and 640px tablet', (tester) async {
      final emp = _longNameEmployee();
      final ready = AttendanceReady(
        employee: emp,
        session: AttendanceSessionSummary(
          state: AttendanceSessionState.working,
          clockInAt: DateTime.utc(2026, 11, 30, 8, 30),
          workingDuration: const Duration(hours: 5),
          breakDuration: const Duration(minutes: 15),
          events: [
            makeTestEvent(id: 'ev-1', type: AttendanceEventType.clockIn),
          ],
          pendingCount: 1,
          rejectedCount: 0,
        ),
        policy: makeTestPolicy(),
        lastLocation: _makeLoc(
          lat: 9.0,
          lon: 38.75,
          mockStatus: MockLocationStatus.detected,
        ),
        syncSnapshot: const SyncSnapshot(
          state: SyncStateKind.requiresAttention,
          retryExhaustedCount: 1,
          lastError: 'NETWORK_TIMEOUT',
        ),
        history: [
          for (var i = 0; i < 7; i++)
            AttendanceHistorySession(
              id: 'h-$i',
              workDate: '2026-11-${23 + i}',
              status: i.isEven ? 'COMPLETED' : 'PARTIAL',
              workingSeconds: 28800,
              breakSeconds: 1800,
              eventCount: 4,
            ),
        ],
      );
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
      when(() => attBloc.state).thenReturn(ready);

      await pumpAtSize(
        tester,
        const Size(360, 760),
        const AttendancePage(),
        textScale: 1.5,
      );
      expect(find.text('Mock Location Detected'), findsOneWidget);
      expect(find.text('Attendance Report'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpAtSize(
        tester,
        const Size(640, 900),
        const AttendancePage(),
      );
      expect(find.text('Clock Out'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('MainShell renders 3 enterprise tabs without overflow', (tester) async {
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

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          ShellRoute(
            builder: (context, state, child) => MainShell(child: child),
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const DashboardPage(),
              ),
              GoRoute(
                path: '/attendance',
                builder: (_, __) => const AttendancePage(),
              ),
              GoRoute(
                path: '/profile',
                builder: (_, __) => const Scaffold(body: Text('Profile')),
              ),
            ],
          ),
        ],
      );

      tester.view.physicalSize = const Size(393, 851);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<AttendanceBloc>.value(value: attBloc),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Attendance'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Attendance'));
      await tester.pumpAndSettle();
      expect(find.text('Clock In'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
