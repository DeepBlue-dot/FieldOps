import '../entities/employee.dart';

abstract class AuthRepository {
  Future<LoginResponseEntity> login({
    required String organizationCode,
    required String employeeId,
    required String password,
  });

  Future<bool> refreshToken();
  Future<void> logout();
  Future<EmployeeEntity?> restoreSession();
  Future<bool> get hasValidSession;
}
