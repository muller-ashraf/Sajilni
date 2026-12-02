import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

/// Aggregates groups, students, attendance, and homework into per-student report summaries.
class GetReportsSummaryUseCase {
  final GroupRepository _groupRepository;
  final StudentRepository _studentRepository;
  final AttendanceRepository _attendanceRepository;
  final HomeworkRepository _homeworkRepository;

  const GetReportsSummaryUseCase({
    required GroupRepository groupRepository,
    required StudentRepository studentRepository,
    required AttendanceRepository attendanceRepository,
    required HomeworkRepository homeworkRepository,
  })  : _groupRepository = groupRepository,
        _studentRepository = studentRepository,
        _attendanceRepository = attendanceRepository,
        _homeworkRepository = homeworkRepository;

  Future<ReportsOverview> call() async {
    final results = await Future.wait<dynamic>([
      _groupRepository.getGroups(),
      _studentRepository.getAllStudents(),
      _attendanceRepository.getAllAttendance(),
      _homeworkRepository.getAllHomework(),
    ]);

    final groups = results[0] as List<Group>;
    final students = results[1] as List<Student>;
    final attendanceRecords = results[2] as List<AttendanceRecord>;
    final homeworkRecords = results[3] as List<HomeworkRecord>;

    final groupNameById = {for (final g in groups) g.id: g.name};

    final attendanceByStudent = <int, List<AttendanceRecord>>{};
    for (final record in attendanceRecords) {
      attendanceByStudent.putIfAbsent(record.studentId, () => []).add(record);
    }

    final homeworkByStudent = <int, List<HomeworkRecord>>{};
    for (final record in homeworkRecords) {
      homeworkByStudent.putIfAbsent(record.studentId, () => []).add(record);
    }

    final summaries = students.map((student) {
      final attList = attendanceByStudent[student.id] ?? const [];
      final hwList = homeworkByStudent[student.id] ?? const [];

      final entriesByDate = <String, _MutableDayRecord>{};
      for (final a in attList) {
        final key = DateFormatter.toIsoDate(a.recordDate);
        entriesByDate
            .putIfAbsent(key, () => _MutableDayRecord(a.recordDate))
            .isPresent = a.isPresent;
      }
      for (final h in hwList) {
        final key = DateFormatter.toIsoDate(h.recordDate);
        entriesByDate
            .putIfAbsent(key, () => _MutableDayRecord(h.recordDate))
            .isHomeworkDone = h.isDone;
      }

      final history = entriesByDate.values
          .map(
            (entry) => StudentHistoryEntry(
              date: entry.date,
              isPresent: entry.isPresent,
              isHomeworkDone: entry.isHomeworkDone,
            ),
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      final presentCount = history.where((e) => e.isPresent == true).length;
      final attendanceTotal = history.where((e) => e.isPresent != null).length;
      final homeworkDoneCount =
          history.where((e) => e.isHomeworkDone == true).length;
      final homeworkTotal =
          history.where((e) => e.isHomeworkDone != null).length;

      return StudentReportSummary(
        student: student,
        groupName: groupNameById[student.groupId] ?? 'مجموعة غير معروفة',
        presentCount: presentCount,
        attendanceTotal: attendanceTotal,
        homeworkDoneCount: homeworkDoneCount,
        homeworkTotal: homeworkTotal,
        history: history,
      );
    }).toList();

    return ReportsOverview(groups: groups, summaries: summaries);
  }
}

class _MutableDayRecord {
  final DateTime date;
  bool? isPresent;
  bool? isHomeworkDone;

  _MutableDayRecord(this.date);
}
