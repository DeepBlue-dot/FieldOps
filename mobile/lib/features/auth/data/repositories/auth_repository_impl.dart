import 'dart:convert';
import 'dart:io';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_models.dart';
import '../../../../core/storage/secure_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  EmployeeEntity? _cachedEmployee;

  @override
  Future<LoginResponseEntity> login({
    required String organizationCode,
    required String employeeId,
    required String password,
  }) async {
    final installationId = await secureStorage.getOrCreateInstallationId();

    final response = await remoteDataSource.login(
      organizationCode: organizationCode,
      employeeId: employeeId,
      password: password,
      deviceInstallationId: installationId,
      platform: Platform.isAndroid ? 'ANDROID' : 'IOS',
      appVersion: '1.0.0',
    );

    await secureStorage.saveAccessToken(response.accessToken);
    await secureStorage.saveRefreshToken(response.refreshToken);

    final employee = response.employee.toEntity();
    _cachedEmployee = employee;
    await secureStorage.saveEmployeeJson(jsonEncode(_employeeToJson(response.employee)));

    return LoginResponseEntity(
      tokens: AuthTokensEntity(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        expiresIn: response.expiresIn,
      ),
      employee: employee,
    );
  }

  @override
  Future<bool> refreshToken() async {
    try {
      final refreshTkn = await secureStorage.getRefreshToken();
      if (refreshTkn == null) return false;

      final result = await remoteDataSource.refreshToken(refreshTkn);
      await secureStorage.saveAccessToken(result.accessToken);
      await secureStorage.saveRefreshToken(result.refreshToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final refreshTkn = await secureStorage.getRefreshToken();
      if (refreshTkn != null) {
        await remoteDataSource.logout(refreshTkn);
      }
    } catch (_) {
      // best-effort logout
    } finally {
      await secureStorage.clearSensitiveData();
      _cachedEmployee = null;
    }
  }

  @override
  Future<EmployeeEntity?> restoreSession() async {
    final accessToken = await secureStorage.getAccessToken();
    if (accessToken == null) return null;
    if (_cachedEmployee != null) return _cachedEmployee;

    final raw = await secureStorage.getEmployeeJson();
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _cachedEmployee = EmployeeModel.fromJson(json).toEntity();
      return _cachedEmployee;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> get hasValidSession async {
    final token = await secureStorage.getAccessToken();
    return token != null;
  }

  Map<String, dynamic> _employeeToJson(EmployeeModel m) => {
        'id': m.id,
        'employeeNumber': m.employeeNumber,
        'fullName': m.fullName,
        'status': m.status,
        'organization': m.organization,
        'branch': m.branch,
        'workSchedule': m.workSchedule,
      };
}
