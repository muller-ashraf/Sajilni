import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';
import 'package:sajilni/features/attendance/domain/entities/student_attendance_item.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

/// Loads students for a group along with any saved attendance and homework for [date].
class LoadGroupAttendanceUseCase {
  final StudentRepository _studentRepository;
  final AttendanceRepository _attendanceRepository;
  final HomeworkRepository _homeworkRepository;

  const LoadGroupAttendanceUseCase({
    required StudentRepository studentRepository,
    required AttendanceRepository attendanceRepository,
    required HomeworkRepository homeworkRepository,
  })  : _studentRepository = studentRepository,
        _attendanceRepository = attendanceRepository,
        _homeworkRepository = homeworkRepository;

  Future<List<StudentAttendanceItem>> call({
    required int groupId,
    required DateTime date,
  }) async {
    final results = await Future.wait<dynamic>([
      _studentRepository.getStudentsByGroup(groupId),
      _attendanceRepository.getAttendanceByGroupAndDate(
        groupId: groupId,
        date: date,
      ),
      _homeworkRepository.getHomeworkByGroupAndDate(
        groupId: groupId,
        date: date,
      ),
    ]);

    final students = results[0] as List<Student>;
    final attendanceList = results[1] as List<AttendanceRecord>;
    final homeworkList = results[2] as List<HomeworkRecord>;

    final attendanceMap = {
      for (final record in attendanceList) record.studentId: record.isPresent,
    };
    final homeworkMap = {
      for (final record in homeworkList) record.studentId: record.isDone,
    };

    return students
        .map(
          (student) => StudentAttendanceItem(
            student: student,
            isPresent: attendanceMap[student.id] ?? false,
            isHomeworkDone: homeworkMap[student.id] ?? false,
          ),
        )
        .toList();
  }
}
