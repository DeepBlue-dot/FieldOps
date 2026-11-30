import 'dart:async';
import 'package:fieldops_mobile/core/router/app_router.dart';
import 'package:fieldops_mobile/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:fieldops_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../helpers/test_fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

class _MockAttendanceBloc extends Mock implements AttendanceBloc {}

void main() {
  late _MockAuthCubit authCubit;
  late StreamController<AuthState> authStream;

  setUp(() {
    authCubit = _MockAuthCubit();
    authStream = StreamController<AuthState>.broadcast();
    when(() => authCubit.state).thenReturn(const AuthUnauthenticated());
    when(() => authCubit.stream).thenAnswer((_) => authStream.stream);
    when(() => authCubit.login(
          organizationCode: any(named: 'organizationCode'),
          employeeId: any(named: 'employeeId'),
          password: any(named: 'password'),
        )).thenAnswer((_) async {});
  });

  tearDown(() async {
    await authStream.close();
  });

  Widget buildSubject() => MaterialApp(
        home: BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: const LoginPage(),
        ),
      );

  group('LoginPage Widget Tests', () {
    testWidgets('shows validation errors when fields are empty', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      expect(find.text('Required'), findsNWidgets(3));
      verifyNever(() => authCubit.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
          ));
    });

    testWidgets('toggles password visibility', (tester) async {
      await tester.pumpWidget(buildSubject());

      final passwordFieldFinder = find.byType(TextField).last;
      expect(tester.widget<TextField>(passwordFieldFinder).obscureText, isTrue);

      await tester.ensureVisible(find.byIcon(Icons.visibility_rounded));
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pump();

      expect(tester.widget<TextField>(passwordFieldFinder).obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
    });

    testWidgets('shows loading indicator in AuthLoading state', (tester) async {
      when(() => authCubit.state).thenReturn(const AuthLoading());
      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Sign In'), findsNothing);
    });

    testWidgets('displays snackbar on AuthFailure', (tester) async {
      await tester.pumpWidget(buildSubject());
      authStream.add(const AuthFailure(
        message: 'Invalid employee ID or password.',
        code: 'INVALID_CREDENTIALS',
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Invalid employee ID or password.'), findsOneWidget);
    });

    testWidgets('GoRouter navigates from /login to /home when AuthAuthenticated emitted', (tester) async {
      final attBloc = _MockAttendanceBloc();
      when(() => attBloc.state).thenReturn(const AttendanceLoading());
      when(() => attBloc.stream).thenAnswer((_) => const Stream.empty());

      final router = AppRouter.createRouter(authCubit);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<AttendanceBloc>.value(value: attBloc),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('FieldOps'), findsOneWidget);

      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));
      authStream.add(AuthAuthenticated(employee: emp));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
    });
  });
}
