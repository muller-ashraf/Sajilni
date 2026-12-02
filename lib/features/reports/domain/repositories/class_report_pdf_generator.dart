import 'dart:typed_data';

import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';

/// Domain contract for generating a multi-class attendance & homework PDF document.
abstract interface class ClassReportPdfGenerator {
  Future<Uint8List> generateClassReportPdf(List<ClassReportSection> sections);
}
