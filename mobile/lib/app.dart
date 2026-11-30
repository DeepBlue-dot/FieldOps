import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/di/dependencies.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_coordinator.dart';
import 'features/attendance/presentation/bloc/attendance_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'shared/theme/app_theme.dart';

class FieldOpsApp extends StatefulWidget {
  const FieldOpsApp({super.key});

  @override
  State<FieldOpsApp> createState() => _FieldOpsAppState();
}

class _FieldOpsAppState extends State<FieldOpsApp> with WidgetsBindingObserver {
  late final AuthCubit _authCubit;
  late final AttendanceBloc _attendanceBloc;
  late final SyncCoordinator _syncCoordinator;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authCubit = getIt<AuthCubit>();
    _attendanceBloc = getIt<AttendanceBloc>();
    _syncCoordinator = getIt<SyncCoordinator>();
    _router = AppRouter.createRouter(_authCubit);

    // Start sync immediately if session was already restored at startup
    final initialAuth = _authCubit.state;
    if (initialAuth is AuthAuthenticated) {
      _syncCoordinator.start(initialAuth.employee.id);
    } else if (initialAuth is AuthOffline) {
      _syncCoordinator.start(initialAuth.employee.id);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncCoordinator.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authCubit),
        BlocProvider.value(value: _attendanceBloc),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            _syncCoordinator.start(state.employee.id);
            _syncCoordinator.resumeAfterAuth();
            _attendanceBloc.add(const LoadAttendance());
          } else if (state is AuthOffline) {
            _syncCoordinator.start(state.employee.id);
            _attendanceBloc.add(const LoadAttendance());
          } else if (state is AuthUnauthenticated) {
            _syncCoordinator.stop();
            _attendanceBloc.add(const AttendanceSessionCleared());
          }
        },
        child: MaterialApp.router(
          title: 'FieldOps',
          theme: AppTheme.light,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
