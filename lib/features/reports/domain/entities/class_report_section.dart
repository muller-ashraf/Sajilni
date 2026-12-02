import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';

/// Represents one selected class/group and all its students for PDF export.
class ClassReportSection {
  final Group group;
  final List<StudentReportSummary> students;

  const ClassReportSection({
    required this.group,
    required this.students,
  });
}
