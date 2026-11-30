import '../repositories/auth_repository.dart';

class LogoutUseCase {
  const LogoutUseCase(this._repository, {this.onBeforeLogout});

  final AuthRepository _repository;
  final Future<void> Function(String? employeeId)? onBeforeLogout;

  Future<void> call({String? employeeId}) async {
    if (onBeforeLogout != null) {
      await onBeforeLogout!(employeeId);
    }
    await _repository.logout();
  }
}
