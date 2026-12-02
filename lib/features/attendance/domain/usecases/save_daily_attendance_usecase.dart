import 'package:sajilni/features/attendance/domain/entities/student_attendance_item.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';

/// Persists daily attendance and homework records separately for all students in a group.
class SaveDailyAttendanceUseCase {
  final AttendanceRepository _attendanceRepository;
  final HomeworkRepository _homeworkRepository;

  const SaveDailyAttendanceUseCase({
    required AttendanceRepository attendanceRepository,
    required HomeworkRepository homeworkRepository,
  })  : _attendanceRepository = attendanceRepository,
        _homeworkRepository = homeworkRepository;

  Future<void> call({
    required int groupId,
    required DateTime date,
    required List<StudentAttendanceItem> items,
  }) async {
    final attendanceMap = {
      for (final item in items) item.student.id: item.isPresent,
    };
    final homeworkMap = {
      for (final item in items) item.student.id: item.isHomeworkDone,
    };

    await Future.wait([
      _attendanceRepository.saveGroupAttendance(
        groupId: groupId,
        date: date,
        attendanceByStudent: attendanceMap,
      ),
      _homeworkRepository.saveGroupHomework(
        groupId: groupId,
        date: date,
        homeworkByStudent: homeworkMap,
      ),
    ]);
  }
}
