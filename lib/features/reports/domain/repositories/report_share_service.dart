import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';

/// Domain contract for exporting and sharing a student's report.
abstract interface class ReportShareService {
  Future<void> shareStudentReport(StudentReportSummary report);
}
