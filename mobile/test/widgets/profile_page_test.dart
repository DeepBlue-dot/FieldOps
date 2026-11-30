import 'dart:async';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:fieldops_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../helpers/test_fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

void main() {
  late _MockAuthCubit authCubit;
  late StreamController<AuthState> authStream;

  setUp(() {
    authCubit = _MockAuthCubit();
    authStream = StreamController<AuthState>.broadcast();
    when(() => authCubit.stream).thenAnswer((_) => authStream.stream);
    when(() => authCubit.logout()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await authStream.close();
  });

  Widget buildSubject() => MaterialApp(
        home: BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: ProfilePage(loadInstallationId: () async => 'install-uuid-1234'),
        ),
      );

  group('ProfilePage Widget Tests', () {
    testWidgets('displays employee information, branch, schedule, and weekly days', (tester) async {
      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Abebe Bikila'), findsWidgets);
      expect(find.text('FieldOps Demo (fieldops-demo)'), findsOneWidget);
      expect(find.text('Bole Branch (BOLE)'), findsOneWidget);
      expect(find.text('Standard Weekday'), findsOneWidget);
      expect(find.text('Monday'), findsOneWidget);
      expect(find.text('08:30 - 17:30'), findsNWidgets(5));
      expect(find.text('Off Day'), findsNWidgets(2));
      expect(find.text('install-uuid-1234'), findsOneWidget);
    });

    testWidgets('logout confirmation dialog calls AuthCubit.logout() when confirmed', (tester) async {
      final emp = makeTestEmployee();
      when(() => authCubit.state).thenReturn(AuthAuthenticated(employee: emp));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign Out'));
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();

      // Confirmation dialog appears
      expect(
        find.textContaining('Are you sure you want to sign out?'),
        findsOneWidget,
      );

      // Confirm logout in dialog
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Out'));
      await tester.pumpAndSettle();

      verify(() => authCubit.logout()).called(1);
    });

    testWidgets('shows loading indicator when unauthenticated/logging out', (tester) async {
      when(() => authCubit.state).thenReturn(const AuthUnauthenticated());
      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
