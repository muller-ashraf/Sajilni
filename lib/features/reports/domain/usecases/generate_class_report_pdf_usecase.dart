import 'dart:typed_data';

import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';
import 'package:sajilni/features/reports/domain/repositories/class_report_pdf_generator.dart';

class GenerateClassReportPdfUseCase {
  final ClassReportPdfGenerator _generator;

  const GenerateClassReportPdfUseCase(this._generator);

  Future<Uint8List> call(List<ClassReportSection> sections) {
    return _generator.generateClassReportPdf(sections);
  }
}
