import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';

class StudentHistoryEntry {
  final DateTime date;
  final bool? isPresent;
  final bool? isHomeworkDone;

  const StudentHistoryEntry({
    required this.date,
    this.isPresent,
    this.isHomeworkDone,
  });
}

class StudentReportSummary {
  final Student student;
  final String groupName;
  final int presentCount;
  final int attendanceTotal;
  final int homeworkDoneCount;
  final int homeworkTotal;
  final List<StudentHistoryEntry> history;

  const StudentReportSummary({
    required this.student,
    required this.groupName,
    required this.presentCount,
    required this.attendanceTotal,
    required this.homeworkDoneCount,
    required this.homeworkTotal,
    required this.history,
  });

  int get absentCount =>
      history.where((entry) => entry.isPresent == false).length;

  double get attendanceRate =>
      attendanceTotal == 0 ? 0.0 : presentCount / attendanceTotal;

  double get homeworkRate =>
      homeworkTotal == 0 ? 0.0 : homeworkDoneCount / homeworkTotal;

  int get attendancePercent => (attendanceRate * 100).round();

  int get homeworkPercent => (homeworkRate * 100).round();

  bool get isGoodStanding =>
      attendanceTotal == 0 || attendanceRate >= 0.75;
}

class ReportsOverview {
  final List<Group> groups;
  final List<StudentReportSummary> summaries;

  const ReportsOverview({
    required this.groups,
    required this.summaries,
  });
}
