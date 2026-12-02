import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/domain/repositories/report_share_service.dart';

class ShareStudentReportUseCase {
  final ReportShareService _service;

  const ShareStudentReportUseCase(this._service);

  Future<void> call(StudentReportSummary report) {
    return _service.shareStudentReport(report);
  }
}
