import 'package:fieldops_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

class _StubAuthRepository extends Mock implements AuthRepository {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Boots to LoginPage when unauthenticated', (tester) async {
    final repo = _StubAuthRepository();
    when(() => repo.restoreSession()).thenAnswer((_) async => null);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(authRepository: repo)..restoreSession(),
          child: const LoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FieldOps'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
