import 'package:flutter/material.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/presentation/pages/class_report_preview_page.dart';
import 'package:sajilni/features/reports/presentation/pages/student_report_page.dart';
import 'package:sajilni/features/students/presentation/pages/group_details_page.dart';

/// Centralized navigation helpers for pushed feature routes.
abstract final class AppRouter {
  static Future<void> toGroupDetails(
    BuildContext context, {
    required int groupId,
    required String groupName,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => GroupDetailsPage(
          groupId: groupId,
          groupName: groupName,
        ),
      ),
    );
  }

  static Future<AppTab?> toStudentReport(
    BuildContext context, {
    required StudentReportSummary report,
  }) {
    return Navigator.of(context).push<AppTab>(
      MaterialPageRoute<AppTab>(
        builder: (_) => StudentReportPage(report: report),
      ),
    );
  }

  static Future<void> toClassReportPreview(
    BuildContext context, {
    required List<ClassReportSection> sections,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ClassReportPreviewPage(sections: sections),
      ),
    );
  }
}
