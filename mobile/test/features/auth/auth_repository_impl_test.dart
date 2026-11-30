import 'package:fieldops_mobile/core/network/api_exceptions.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fieldops_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../helpers/test_fakes.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late InMemorySecureStorage rawStorage;
  late SecureStorageService secureStorage;
  late _MockAuthRemoteDataSource remote;
  late AuthRepositoryImpl repo;

  setUp(() {
    rawStorage = InMemorySecureStorage();
    secureStorage = SecureStorageService(rawStorage);
    remote = _MockAuthRemoteDataSource();
    repo = AuthRepositoryImpl(
      remoteDataSource: remote,
      secureStorage: secureStorage,
    );
  });

  group('AuthRepositoryImpl', () {
    test('login persists tokens, employee JSON, and installation ID', () async {
      when(() => remote.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
            deviceInstallationId: any(named: 'deviceInstallationId'),
            platform: any(named: 'platform'),
            appVersion: any(named: 'appVersion'),
          )).thenAnswer((_) async => makeTestLoginResponse());

      final res = await repo.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-001',
        password: 'Password123!',
      );

      expect(res.employee.id, 'emp-1');
      expect(await secureStorage.getAccessToken(), 'access-1');
      expect(await secureStorage.getRefreshToken(), 'refresh-1');
      expect(await secureStorage.getEmployeeJson(), isNotNull);
      expect(await secureStorage.getInstallationId(), isNotNull);
    });

    test('failed login does not persist session tokens or employee JSON', () async {
      when(() => remote.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
            deviceInstallationId: any(named: 'deviceInstallationId'),
            platform: any(named: 'platform'),
            appVersion: any(named: 'appVersion'),
          )).thenThrow(const UnauthorizedException(
        message: 'Invalid',
        code: 'INVALID_CREDENTIALS',
      ));

      await expectLater(
        () => repo.login(
          organizationCode: 'fieldops-demo',
          employeeId: 'EMP-001',
          password: 'bad',
        ),
        throwsA(isA<UnauthorizedException>()),
      );

      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
      expect(await secureStorage.getEmployeeJson(), isNull);
    });

    test('refreshToken rotates tokens and handles failure gracefully', () async {
      await secureStorage.saveRefreshToken('ref-old');
      when(() => remote.refreshToken('ref-old')).thenAnswer(
        (_) async => (accessToken: 'acc-new', refreshToken: 'ref-new'),
      );

      expect(await repo.refreshToken(), isTrue);
      expect(await secureStorage.getAccessToken(), 'acc-new');
      expect(await secureStorage.getRefreshToken(), 'ref-new');

      when(() => remote.refreshToken('ref-new'))
          .thenThrow(const UnauthorizedException(message: 'Revoked'));
      expect(await repo.refreshToken(), isFalse);
    });

    test('logout clears session credentials while preserving device installation ID', () async {
      when(() => remote.login(
            organizationCode: any(named: 'organizationCode'),
            employeeId: any(named: 'employeeId'),
            password: any(named: 'password'),
            deviceInstallationId: any(named: 'deviceInstallationId'),
            platform: any(named: 'platform'),
            appVersion: any(named: 'appVersion'),
          )).thenAnswer((_) async => makeTestLoginResponse());
      when(() => remote.logout(any())).thenAnswer((_) async {});

      await repo.login(
        organizationCode: 'fieldops-demo',
        employeeId: 'EMP-001',
        password: 'Password123!',
      );
      final installId = await secureStorage.getInstallationId();

      await repo.logout();

      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
      expect(await secureStorage.getEmployeeJson(), isNull);
      expect(await secureStorage.getInstallationId(), equals(installId));
    });

    test('account-scoped context tokens are isolated per employeeId', () async {
      await secureStorage.saveContextToken('jti-1', 'tok-A', employeeId: 'emp-A');
      await secureStorage.saveContextToken('jti-1', 'tok-B', employeeId: 'emp-B');

      expect(
        await secureStorage.getContextToken('jti-1', employeeId: 'emp-A'),
        'tok-A',
      );
      expect(
        await secureStorage.getContextToken('jti-1', employeeId: 'emp-B'),
        'tok-B',
      );

      await secureStorage.deleteContextToken('jti-1', employeeId: 'emp-A');
      expect(
        await secureStorage.getContextToken('jti-1', employeeId: 'emp-A'),
        isNull,
      );
      expect(
        await secureStorage.getContextToken('jti-1', employeeId: 'emp-B'),
        'tok-B',
      );
    });
  });
}
