import 'package:sajilni/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _remoteDataSource;

  const AttendanceRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<AttendanceRecord>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    final models = await _remoteDataSource.getAttendanceByGroupAndDate(
      groupId: groupId,
      date: date,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceByStudent(int studentId) async {
    final models = await _remoteDataSource.getAttendanceByStudent(studentId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AttendanceRecord>> getAllAttendance({int? groupId}) async {
    final models = await _remoteDataSource.getAllAttendance(groupId: groupId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  }) {
    return _remoteDataSource.saveGroupAttendance(
      groupId: groupId,
      date: date,
      attendanceByStudent: attendanceByStudent,
    );
  }
}
