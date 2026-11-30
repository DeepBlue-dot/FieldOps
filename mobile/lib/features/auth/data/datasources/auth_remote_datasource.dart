import 'package:dio/dio.dart';
import '../../data/models/auth_models.dart';
import '../../../../core/network/dio_client.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String organizationCode,
    required String employeeId,
    required String password,
    required String deviceInstallationId,
    required String platform,
    required String appVersion,
  });

  Future<({String accessToken, String refreshToken})> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required this.dio});
  final Dio dio;

  @override
  Future<LoginResponseModel> login({
    required String organizationCode,
    required String employeeId,
    required String password,
    required String deviceInstallationId,
    required String platform,
    required String appVersion,
  }) async {
    try {
      final response = await dio.post('/auth/login', data: {
        'organizationCode': organizationCode,
        'employeeId': employeeId,
        'password': password,
        'deviceInstallationId': deviceInstallationId,
        'platform': platform,
        'appVersion': appVersion,
      });
      final data = (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
      return LoginResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<({String accessToken, String refreshToken})> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post('/auth/refresh', data: {'refreshToken': refreshToken});
      final data = (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
      return (
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await dio.post('/auth/logout', data: {'refreshToken': refreshToken});
    } on DioException catch (e) {
      // Logout is best-effort
      if (e.type == DioExceptionType.badResponse) rethrow;
    }
  }
}
