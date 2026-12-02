import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/widgets/app_error.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/features/reports/data/services/class_report_pdf_service.dart';
import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';
import 'package:sajilni/features/reports/domain/usecases/generate_class_report_pdf_usecase.dart';

class ClassReportPreviewPage extends StatelessWidget {
  const ClassReportPreviewPage({
    super.key,
    required this.sections,
    this.generatePdfUseCaseOverride,
  });

  final List<ClassReportSection> sections;
  final GenerateClassReportPdfUseCase? generatePdfUseCaseOverride;

  @override
  Widget build(BuildContext context) {
    final generatePdf =
        generatePdfUseCaseOverride ??
        AppDependenciesScope.maybeOf(context)?.generateClassReportPdfUseCase ??
        const GenerateClassReportPdfUseCase(ClassReportPdfService());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        title: const Text(
          'معاينة تقرير الفصول PDF',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.primaryLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: PdfPreview(
        pdfFileName: 'sajilni_classes_report.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
        loadingWidget: const AppLoading(message: 'جاري تجهيز ملف PDF...'),
        onError: (context, error) => const AppErrorWidget(
          message: 'تعذر إنشاء ملف PDF. تأكد من الاتصال وحاول مرة أخرى.',
        ),
        build: (_) => generatePdf(sections),
      ),
    );
  }
}
