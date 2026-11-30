import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';

abstract interface class AttendanceRemoteDataSource {
  Future<Map<String, dynamic>> getContext();
  Future<Map<String, dynamic>> getToday();
  Future<List<Map<String, dynamic>>> syncEvents(List<Map<String, dynamic>> events);
  Future<Map<String, dynamic>> uploadEvidence({
    required String clientEventId,
    required Uint8List imageBytes,
    required String mimeType,
    required DateTime capturedAt,
  });
  Future<Map<String, dynamic>> getHistory({int limit = 20, String? cursor});
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  AttendanceRemoteDataSourceImpl({required this.dio});
  final Dio dio;

  @override
  Future<Map<String, dynamic>> getContext() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/attendance/context');
      return (response.data?['data'] as Map<String, dynamic>?) ?? {};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getToday() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/attendance/today');
      return (response.data?['data'] as Map<String, dynamic>?) ?? {};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> syncEvents(
    List<Map<String, dynamic>> events,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/attendance/sync',
        data: {'events': events},
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final results = data?['results'] as List<dynamic>? ?? [];
      return results.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> uploadEvidence({
    required String clientEventId,
    required Uint8List imageBytes,
    required String mimeType,
    required DateTime capturedAt,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/attendance/events/$clientEventId/evidence',
        data: Stream.fromIterable([imageBytes]),
        options: Options(
          headers: {
            Headers.contentTypeHeader: mimeType,
            Headers.contentLengthHeader: imageBytes.length,
            'X-Captured-At': capturedAt.toUtc().toIso8601String(),
          },
        ),
      );
      return (response.data?['data'] as Map<String, dynamic>?) ?? {};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getHistory({int limit = 20, String? cursor}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/attendance/history',
        queryParameters: {
          'limit': limit,
          if (cursor != null) 'cursor': cursor,
        },
      );
      return (response.data?['data'] as Map<String, dynamic>?) ?? {};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
