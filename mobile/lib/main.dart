import 'package:flutter/material.dart';
import 'core/di/dependencies.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  // Restore saved session before showing UI
  await getIt<AuthCubit>().restoreSession();
  runApp(const FieldOpsApp());
}
