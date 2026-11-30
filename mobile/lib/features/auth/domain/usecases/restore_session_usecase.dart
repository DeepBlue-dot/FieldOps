import '../entities/employee.dart';
import '../repositories/auth_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<EmployeeEntity?> call() => _repository.restoreSession();
}
