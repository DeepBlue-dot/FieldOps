import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/restore_session_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this.authRepository,
    LoginUseCase? loginUseCase,
    RestoreSessionUseCase? restoreSessionUseCase,
    LogoutUseCase? logoutUseCase,
    Future<void> Function(String? employeeId)? onBeforeLogout,
  })  : _loginUseCase = loginUseCase ?? LoginUseCase(authRepository),
        _restoreSessionUseCase =
            restoreSessionUseCase ?? RestoreSessionUseCase(authRepository),
        _logoutUseCase = logoutUseCase ??
            LogoutUseCase(authRepository, onBeforeLogout: onBeforeLogout),
        super(const AuthInitial());

  final AuthRepository authRepository;
  final LoginUseCase _loginUseCase;
  final RestoreSessionUseCase _restoreSessionUseCase;
  final LogoutUseCase _logoutUseCase;

  Future<void> restoreSession() async {
    emit(const AuthLoading());
    try {
      final employee = await _restoreSessionUseCase();
      if (employee != null) {
        emit(AuthAuthenticated(employee: employee));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> login({
    required String organizationCode,
    required String employeeId,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final response = await _loginUseCase(
        organizationCode: organizationCode,
        employeeId: employeeId,
        password: password,
      );
      emit(AuthAuthenticated(employee: response.employee));
    } on ApiException catch (e) {
      final code = e.code;
      String message;
      if (code == 'INVALID_CREDENTIALS') {
        message = 'Invalid employee ID or password.';
      } else if (code == 'ORGANIZATION_NOT_FOUND') {
        message = 'Organization not found. Check your organization code.';
      } else if (code == 'EMPLOYEE_INACTIVE') {
        message = 'Your account is inactive. Contact your manager.';
      } else if (e is NetworkException || code == 'NO_CONNECTION' || code == 'TIMEOUT') {
        message = "You're offline. Check your internet connection and try again.";
      } else {
        message = e.message;
      }
      emit(AuthFailure(message: message, code: code));
    } catch (e) {
      emit(AuthFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  Future<void> logout() async {
    final currentEmployeeId = switch (state) {
      AuthAuthenticated(employee: final e) => e.id,
      AuthOffline(employee: final e) => e.id,
      _ => null,
    };
    emit(const AuthLoading());
    await _logoutUseCase(employeeId: currentEmployeeId);
    emit(const AuthUnauthenticated());
  }

  Future<bool> refreshToken() => authRepository.refreshToken();
}
