import '../entities/employee.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<LoginResponseEntity> call({
    required String organizationCode,
    required String employeeId,
    required String password,
  }) {
    return _repository.login(
      organizationCode: organizationCode.trim(),
      employeeId: employeeId.trim(),
      password: password,
    );
  }
}
