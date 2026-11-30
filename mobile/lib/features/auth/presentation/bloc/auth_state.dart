import 'package:equatable/equatable.dart';
import '../../domain/entities/employee.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.employee});
  final EmployeeEntity employee;

  @override
  List<Object?> get props => [employee.id];
}

class AuthOffline extends AuthState {
  const AuthOffline({required this.employee});
  final EmployeeEntity employee;

  @override
  List<Object?> get props => [employee.id];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthFailure extends AuthState {
  const AuthFailure({required this.message, this.code});
  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
