import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';

abstract interface class AttendanceRepository {
  Future<List<AttendanceRecord>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  });

  Future<List<AttendanceRecord>> getAttendanceByStudent(int studentId);

  Future<List<AttendanceRecord>> getAllAttendance({int? groupId});

  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  });
}
