import 'package:sajilni/features/students/domain/entities/student.dart';

/// Combined daily attendance and homework state for a single student.
class StudentAttendanceItem {
  final Student student;
  final bool isPresent;
  final bool isHomeworkDone;

  const StudentAttendanceItem({
    required this.student,
    this.isPresent = false,
    this.isHomeworkDone = false,
  });

  StudentAttendanceItem copyWith({
    bool? isPresent,
    bool? isHomeworkDone,
  }) {
    return StudentAttendanceItem(
      student: student,
      isPresent: isPresent ?? this.isPresent,
      isHomeworkDone: isHomeworkDone ?? this.isHomeworkDone,
    );
  }
}
