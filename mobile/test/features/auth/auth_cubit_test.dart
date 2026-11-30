import 'dart:async';
import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/sync/sync_coordinator.dart';
import 'package:fieldops_mobile/core/sync/sync_status.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:fieldops_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fieldops_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../helpers/test_fakes.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAttendanceRepository extends Mock implements AttendanceRepository {}

void main() {
  late _MockAuthRepository authRepo;

  setUp(() {
    authRepo = _MockAuthRepository();
  });

  group('AuthCubit', () {
    test('1. initial state is AuthInitial', () async {
      final cubit = AuthCubit(authRepository: authRepo);
      expect(cubit.state, isA<AuthInitial>());
      await cubit.close();
    });

    test('2. successful login emits [AuthLoading, AuthAuthenticated]', () async {
      final response = makeTestLoginEntity();
      when(() => authRepo.login(
            organizationCode: 'fieldops-demo',
            employeeId: 'EMP-001',
            password: 'Password123!',
          )).thenAnswer((_) async => response);

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.employee.id, 'id', 'emp-1'),
        ]),
      );

      await cubit.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-001',
        password: 'Password123!',
      );
      await cubit.close();
    });

    test('3. failed login emits [AuthLoading, AuthFailure] with mapped message', () async {
      when(() => authRepo.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
          )).thenThrow(const UnauthorizedException(
        message: 'Bad creds',
        code: 'INVALID_CREDENTIALS',
      ));

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthFailure>()
              .having((s) => s.code, 'code', 'INVALID_CREDENTIALS')
              .having((s) => s.message, 'message', contains('Invalid employee ID')),
        ]),
      );

      await cubit.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-001',
        password: 'wrong',
      );
      await cubit.close();
    });

    test('4. network failure emits [AuthLoading, AuthFailure] offline message', () async {
      when(() => authRepo.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
          )).thenThrow(const NetworkException(
        message: 'No internet',
        code: 'NO_CONNECTION',
      ));

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthFailure>()
              .having((s) => s.code, 'code', 'NO_CONNECTION')
              .having((s) => s.message, 'message', contains('offline')),
        ]),
      );

      await cubit.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-001',
        password: 'Password123!',
      );
      await cubit.close();
    });

    test('5. session restoration emits [AuthLoading, AuthAuthenticated]', () async {
      final emp = makeTestEmployee();
      when(() => authRepo.restoreSession()).thenAnswer((_) async => emp);

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.employee.id, 'id', 'emp-1'),
        ]),
      );

      await cubit.restoreSession();
      await cubit.close();
    });

    test('6. no stored session emits [AuthLoading, AuthUnauthenticated]', () async {
      when(() => authRepo.restoreSession()).thenAnswer((_) async => null);

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthUnauthenticated>()]),
      );

      await cubit.restoreSession();
      await cubit.close();
    });

    test('7. invalid stored session (exception) emits [AuthLoading, AuthUnauthenticated]', () async {
      when(() => authRepo.restoreSession()).thenThrow(FormatException('corrupt json'));

      final cubit = AuthCubit(authRepository: authRepo);
      expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthUnauthenticated>()]),
      );

      await cubit.restoreSession();
      await cubit.close();
    });

    test('8 & 9. logout runs onBeforeLogout cleanup before authRepository.logout()', () async {
      final emp = makeTestEmployee();
      final order = <String>[];

      when(() => authRepo.restoreSession()).thenAnswer((_) async => emp);
      when(() => authRepo.logout()).thenAnswer((_) async {
        order.add('repo.logout');
      });

      final cubit = AuthCubit(
        authRepository: authRepo,
        onBeforeLogout: (id) async {
          order.add('cleanup:$id');
        },
      );
      await cubit.restoreSession();

      expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthUnauthenticated>()]),
      );

      await cubit.logout();
      expect(order, ['cleanup:emp-1', 'repo.logout']);
      await cubit.close();
    });

    test('10. logout waits for running synchronization before completing', () async {
      final emp = makeTestEmployee();
      final connectivity = FakeConnectivityService(online: true);
      final attRepo = _MockAttendanceRepository();
      final syncCompleter = Completer<SyncBatchResult>();
      var repoLoggedOut = false;

      when(() => authRepo.restoreSession()).thenAnswer((_) async => emp);
      when(() => authRepo.logout()).thenAnswer((_) async {
        repoLoggedOut = true;
      });
      when(() => attRepo.getNextScheduledRetryAt(any()))
          .thenAnswer((_) async => null);
      when(() => attRepo.getSyncSnapshot(any()))
          .thenAnswer((_) async => const SyncSnapshot());
      when(() => attRepo.syncPendingEvents('emp-1'))
          .thenAnswer((_) => syncCompleter.future);

      final coordinator = SyncCoordinator(
        connectivityService: connectivity,
        attendanceRepository: attRepo,
      );
      final cubit = AuthCubit(
        authRepository: authRepo,
        onBeforeLogout: (_) async => coordinator.stopAndWait(),
      );

      await cubit.restoreSession();
      coordinator.start('emp-1');
      final syncFuture = coordinator.syncNow('emp-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final logoutFuture = cubit.logout();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(repoLoggedOut, isFalse);

      syncCompleter.complete(const SyncBatchResult(
        submitted: 1,
        accepted: 1,
        duplicate: 0,
        rejected: 0,
      ));

      await Future.wait([syncFuture, logoutFuture]);
      expect(repoLoggedOut, isTrue);
      expect(cubit.state, isA<AuthUnauthenticated>());

      coordinator.dispose();
      await cubit.close();
    });
  });
}
