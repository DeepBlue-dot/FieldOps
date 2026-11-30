import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceHistoryUseCase {
  const GetAttendanceHistoryUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<List<AttendanceHistorySession>> call({
    int limit = 20,
    String? cursor,
  }) =>
      _repository.getHistory(limit: limit, cursor: cursor);
}
