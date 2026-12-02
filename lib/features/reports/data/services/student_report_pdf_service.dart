import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/domain/repositories/report_share_service.dart';
import 'package:share_plus/share_plus.dart';

/// Generates an Arabic RTL PDF report for a student and opens the native share sheet.
class StudentReportPdfService implements ReportShareService {
  const StudentReportPdfService();

  static const _emerald = PdfColor.fromInt(0xFF10B981);
  static const _emeraldDark = PdfColor.fromInt(0xFF064E3B);
  static const _emeraldBg = PdfColor.fromInt(0xFFECFDF5);
  static const _red = PdfColor.fromInt(0xFFDC2626);
  static const _redBg = PdfColor.fromInt(0xFFFEF2F2);
  static const _slate = PdfColor.fromInt(0xFF1E293B);
  static const _muted = PdfColor.fromInt(0xFF64748B);
  static const _border = PdfColor.fromInt(0xFFE2E8F0);
  static const _surface = PdfColor.fromInt(0xFFF8FAFC);

  Future<File> generateReportFile(StudentReportSummary report) async {
    final arabicRegular = await PdfGoogleFonts.notoSansArabicRegular();
    final arabicBold = await PdfGoogleFonts.notoSansArabicBold();
    final latinRegular = await PdfGoogleFonts.openSansRegular();
    final latinBold = await PdfGoogleFonts.openSansBold();

    final pdf = pw.Document(
      title: 'تقرير الطالب - ${report.student.name}',
      author: AppConstants.appName,
    );

    final theme = pw.ThemeData.withFont(
      base: arabicRegular,
      bold: arabicBold,
      fontFallback: [latinRegular, latinBold],
    );

    final nowFormatted = DateFormat('d MMMM yyyy', 'ar').format(DateTime.now());
    final dateFmt = DateFormat('d MMMM yyyy', 'ar');
    final dayFmt = DateFormat('EEEE', 'ar');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        header: (context) => _buildHeader(nowFormatted),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          pw.SizedBox(height: 16),
          _buildStudentInfoCard(report),
          pw.SizedBox(height: 16),
          _buildSummaryRow(report),
          pw.SizedBox(height: 20),
          pw.Text(
            'سجل المتابعة التاريخي (${report.history.length})',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: _slate,
            ),
          ),
          pw.SizedBox(height: 10),
          if (report.history.isEmpty)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                color: _surface,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _border),
              ),
              child: pw.Text(
                'لا توجد سجلات حضور أو واجبات مسجلة لهذا الطالب حتى الآن.',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(color: _muted, fontSize: 12),
              ),
            )
          else
            _buildHistoryTable(report, dateFmt, dayFmt),
        ],
      ),
    );

    final bytes = await pdf.save();
    final tempDir = await getTemporaryDirectory();
    final fileName = 'sajilni_student_${report.student.id}.pdf';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  @override
  Future<void> shareStudentReport(StudentReportSummary report) async {
    final file = await generateReportFile(report);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'تقرير الطالب: ${report.student.name} - ${AppConstants.appName}',
        text: 'تقرير الحضور والواجبات للطالب ${report.student.name} (${report.groupName})',
      ),
    );
  }

  pw.Widget _buildHeader(String dateText) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: pw.BoxDecoration(
        color: _emeraldDark,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                AppConstants.appName,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'تقرير المتابعة التفصيلي للطالب',
                style: const pw.TextStyle(
                  color: PdfColors.green200,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'تاريخ التقرير',
                style: const pw.TextStyle(
                  color: PdfColors.grey300,
                  fontSize: 10,
                ),
              ),
              pw.Text(
                dateText,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'تم الإنشاء بواسطة تطبيق ${AppConstants.appName}',
            style: const pw.TextStyle(color: _muted, fontSize: 10),
          ),
          pw.Text(
            'صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: const pw.TextStyle(color: _muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStudentInfoCard(StudentReportSummary report) {
    final mobile = (report.student.mobile?.isNotEmpty ?? false)
        ? report.student.mobile!
        : 'غير محدد';
    final location = (report.student.location?.isNotEmpty ?? false)
        ? report.student.location!
        : 'غير محدد';

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _surface,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: _border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                report.student.name,
                style: pw.TextStyle(
                  color: _slate,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  color: _emeraldBg,
                  borderRadius: pw.BorderRadius.circular(999),
                  border: pw.Border.all(color: _emerald),
                ),
                child: pw.Text(
                  report.groupName,
                  style: pw.TextStyle(
                    color: _emeraldDark,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Divider(color: _border),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'الرقم التعريفي: #${report.student.id}',
                style: const pw.TextStyle(color: _muted, fontSize: 11),
              ),
              pw.Text(
                'الهاتف: $mobile',
                style: const pw.TextStyle(color: _muted, fontSize: 11),
              ),
              pw.Text(
                'المكان: $location',
                style: const pw.TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryRow(StudentReportSummary report) {
    return pw.Row(
      children: [
        pw.Expanded(
          child: _buildStatBox(
            title: 'نسبة الحضور',
            percent: '${report.attendancePercent}%',
            detail: '${report.presentCount} من ${report.attendanceTotal}',
          ),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: _buildStatBox(
            title: 'إنجاز الواجبات',
            percent: '${report.homeworkPercent}%',
            detail: '${report.homeworkDoneCount} من ${report.homeworkTotal}',
          ),
        ),
      ],
    );
  }

  pw.Widget _buildStatBox({
    required String title,
    required String percent,
    required String detail,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: _emerald, width: 1.2),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(color: _muted, fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            percent,
            style: pw.TextStyle(
              color: _emeraldDark,
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            detail,
            style: const pw.TextStyle(color: _slate, fontSize: 11),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildHistoryTable(
    StudentReportSummary report,
    DateFormat dateFmt,
    DateFormat dayFmt,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(3),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _emeraldDark),
          children: [
            _tableHeaderCell('الواجب'),
            _tableHeaderCell('الحضور'),
            _tableHeaderCell('التاريخ واليوم'),
          ],
        ),
        ...report.history.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;
          final bg = index.isEven ? PdfColors.white : _surface;
          final dateLabel =
              '${dayFmt.format(row.date)} - ${dateFmt.format(row.date)}';

          return pw.TableRow(
            decoration: pw.BoxDecoration(color: bg),
            children: [
              _statusCell(
                row.isHomeworkDone == null
                    ? 'غير مسجل'
                    : (row.isHomeworkDone! ? 'تم الواجب' : 'لم يتم'),
                positive: row.isHomeworkDone,
              ),
              _statusCell(
                row.isPresent == null
                    ? 'غير مسجل'
                    : (row.isPresent! ? 'حاضر' : 'غائب'),
                positive: row.isPresent,
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  dateLabel,
                  textAlign: pw.TextAlign.right,
                  style: const pw.TextStyle(color: _slate, fontSize: 11),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  pw.Widget _tableHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _statusCell(String text, {bool? positive}) {
    final PdfColor fg;
    final PdfColor bg;
    if (positive == null) {
      fg = _muted;
      bg = _surface;
    } else if (positive) {
      fg = _emeraldDark;
      bg = _emeraldBg;
    } else {
      fg = _red;
      bg = _redBg;
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: pw.BoxDecoration(
          color: bg,
          borderRadius: pw.BorderRadius.circular(999),
        ),
        child: pw.Text(
          text,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            color: fg,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
