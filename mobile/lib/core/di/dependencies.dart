import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
import '../camera/camera_provider.dart';
import '../connectivity/connectivity_service.dart';
import '../database/app_database.dart';
import '../location/location_integrity.dart';
import '../location/location_provider.dart';
import '../location/location_service.dart';
import '../network/auth_interceptor.dart';
import '../network/dio_client.dart';
import '../security/biometric_authenticator.dart';
import '../security/evidence_storage_service.dart';
import '../storage/secure_storage.dart';
import '../sync/sync_coordinator.dart';
import '../../features/attendance/data/datasources/attendance_remote_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/domain/usecases/clock_in_usecase.dart';
import '../../features/attendance/domain/usecases/clock_out_usecase.dart';
import '../../features/attendance/domain/usecases/end_break_usecase.dart';
import '../../features/attendance/domain/usecases/get_attendance_history_usecase.dart';
import '../../features/attendance/domain/usecases/start_break_usecase.dart';
import '../../features/attendance/presentation/bloc/attendance_bloc.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/restore_session_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Core services & device abstractions
  getIt.registerSingleton<SecureStorageService>(SecureStorageService());
  getIt.registerSingleton<AppDatabase>(AppDatabase());
  getIt.registerSingleton<ConnectivityService>(ConnectivityService());
  getIt.registerSingleton<DioClient>(DioClient());
  getIt.registerSingleton<LocationService>(LocationService());
  getIt.registerSingleton<LocationProvider>(getIt<LocationService>());
  getIt.registerSingleton<LocalAuthentication>(LocalAuthentication());
  getIt.registerSingleton<BiometricAuthenticator>(
    LocalAuthBiometricAuthenticator(getIt<LocalAuthentication>()),
  );
  getIt.registerSingleton<CameraProvider>(FlutterCameraProvider());
  getIt.registerSingleton<EvidenceStorageService>(
    EvidenceStorageService(secureStorage: getIt<SecureStorageService>()),
  );
  getIt.registerSingleton<LocationIntegrityValidator>(
    const LocationIntegrityValidator(),
  );
  getIt.registerSingleton<AccountLocationHistory>(AccountLocationHistory());

  // Auth data, use cases, and cubit
  getIt.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      secureStorage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<LoginUseCase>(LoginUseCase(getIt<AuthRepository>()));
  getIt.registerSingleton<RestoreSessionUseCase>(
    RestoreSessionUseCase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<LogoutUseCase>(
    LogoutUseCase(
      getIt<AuthRepository>(),
      onBeforeLogout: (employeeId) async {
        if (getIt.isRegistered<DioClient>()) {
          getIt<DioClient>().cancelActiveRequests('User logged out');
        }
        if (getIt.isRegistered<SyncCoordinator>()) {
          await getIt<SyncCoordinator>().stopAndWait();
        }
        if (employeeId != null && getIt.isRegistered<AttendanceRepository>()) {
          await getIt<AttendanceRepository>()
              .cleanupSessionContextTokens(employeeId);
        }
        if (employeeId != null && getIt.isRegistered<AccountLocationHistory>()) {
          getIt<AccountLocationHistory>().clearFor(employeeId);
        }
        if (getIt.isRegistered<AttendanceBloc>()) {
          getIt<AttendanceBloc>().add(const AttendanceSessionCleared());
        }
      },
    ),
  );
  getIt.registerSingleton<AuthCubit>(
    AuthCubit(
      authRepository: getIt<AuthRepository>(),
      loginUseCase: getIt<LoginUseCase>(),
      restoreSessionUseCase: getIt<RestoreSessionUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
    ),
  );

  // Wire auth interceptor
  getIt<DioClient>().addInterceptor(AuthInterceptor(
    secureStorage: getIt<SecureStorageService>(),
    onRefreshToken: () => getIt<AuthCubit>().refreshToken(),
    onLogout: () async => getIt<AuthCubit>().logout(),
    dio: getIt<DioClient>().dio,
    getSessionCancelToken: () => getIt<DioClient>().sessionCancelToken,
  ));

  // Attendance data, sync, use cases, and BLoC
  getIt.registerSingleton<AttendanceRemoteDataSource>(
    AttendanceRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<AttendanceRepository>(
    AttendanceRepositoryImpl(
      database: getIt<AppDatabase>(),
      remoteDataSource: getIt<AttendanceRemoteDataSource>(),
      secureStorage: getIt<SecureStorageService>(),
      connectivityService: getIt<ConnectivityService>(),
      evidenceStorage: getIt<EvidenceStorageService>(),
    ),
  );
  getIt.registerSingleton<SyncCoordinator>(
    SyncCoordinator(
      connectivityService: getIt<ConnectivityService>(),
      attendanceRepository: getIt<AttendanceRepository>(),
    ),
  );
  getIt.registerSingleton<ClockInUseCase>(
    ClockInUseCase(
      repository: getIt<AttendanceRepository>(),
      locationProvider: getIt<LocationProvider>(),
      biometricAuthenticator: getIt<BiometricAuthenticator>(),
      locationValidator: getIt<LocationIntegrityValidator>(),
      locationHistory: getIt<AccountLocationHistory>(),
    ),
  );
  getIt.registerSingleton<ClockOutUseCase>(
    ClockOutUseCase(
      repository: getIt<AttendanceRepository>(),
      locationProvider: getIt<LocationProvider>(),
      biometricAuthenticator: getIt<BiometricAuthenticator>(),
    ),
  );
  getIt.registerSingleton<StartBreakUseCase>(
    StartBreakUseCase(
      repository: getIt<AttendanceRepository>(),
      locationProvider: getIt<LocationProvider>(),
    ),
  );
  getIt.registerSingleton<EndBreakUseCase>(
    EndBreakUseCase(
      repository: getIt<AttendanceRepository>(),
      locationProvider: getIt<LocationProvider>(),
    ),
  );
  getIt.registerSingleton<GetAttendanceHistoryUseCase>(
    GetAttendanceHistoryUseCase(getIt<AttendanceRepository>()),
  );
  getIt.registerSingleton<AttendanceBloc>(
    AttendanceBloc(
      attendanceRepository: getIt<AttendanceRepository>(),
      locationProvider: getIt<LocationProvider>(),
      biometricAuthenticator: getIt<BiometricAuthenticator>(),
      authCubit: getIt<AuthCubit>(),
      syncCoordinator: getIt<SyncCoordinator>(),
      clockInUseCase: getIt<ClockInUseCase>(),
      clockOutUseCase: getIt<ClockOutUseCase>(),
      startBreakUseCase: getIt<StartBreakUseCase>(),
      endBreakUseCase: getIt<EndBreakUseCase>(),
      getAttendanceHistoryUseCase: getIt<GetAttendanceHistoryUseCase>(),
      evidenceStorage: getIt<EvidenceStorageService>(),
    ),
  );

  // Start connectivity monitoring
  getIt<ConnectivityService>().initialize();
}
