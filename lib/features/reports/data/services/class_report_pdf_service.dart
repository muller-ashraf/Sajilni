import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';
import 'package:sajilni/features/reports/domain/repositories/class_report_pdf_generator.dart';

const _emerald = PdfColor.fromInt(0xFF10B981);
const _emeraldDark = PdfColor.fromInt(0xFF064E3B);
const _emeraldBg = PdfColor.fromInt(0xFFECFDF5);
const _slate = PdfColor.fromInt(0xFF1E293B);
const _muted = PdfColor.fromInt(0xFF64748B);
const _border = PdfColor.fromInt(0xFFE2E8F0);
const _surface = PdfColor.fromInt(0xFFF8FAFC);

/// Builds a multi-class Arabic RTL PDF report with repeating table headers.
class ClassReportPdfService implements ClassReportPdfGenerator {
  const ClassReportPdfService();

  @override
  Future<Uint8List> generateClassReportPdf(
    List<ClassReportSection> sections, {
    pw.Font? baseFontOverride,
    pw.Font? boldFontOverride,
  }) async {
    // Keep Arabic and Latin fonts separate.
    final arabicRegular =
        baseFontOverride ?? await PdfGoogleFonts.notoSansArabicRegular();
    final arabicBold =
        boldFontOverride ?? await PdfGoogleFonts.notoSansArabicBold();

    final latinRegular = await PdfGoogleFonts.openSansRegular();
    final latinBold = await PdfGoogleFonts.openSansBold();

    final pdf = pw.Document(
      title: 'تقرير الحضور والواجبات - ${AppConstants.appName}',
      author: AppConstants.appName,
    );

    final theme = pw.ThemeData.withFont(
      base: arabicRegular,
      bold: arabicBold,
      fontFallback: [latinRegular],
    );

    final nowFormatted = DateFormat('d MMMM yyyy', 'ar').format(DateTime.now());

    final b = _ReportBuilder(
      latinRegular: latinRegular,
      latinBold: latinBold,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        header: (context) => b.buildPageHeader(nowFormatted),
        footer: (context) => b.buildFooter(context),
        build: (context) {
          final widgets = <pw.Widget>[];

          for (var i = 0; i < sections.length; i++) {
            final section = sections[i];

            if (i > 0) {
              widgets.add(pw.NewPage());
            } else {
              widgets.add(pw.SizedBox(height: 16));
            }

            widgets.add(b.buildClassTitleBanner(section));
            widgets.add(pw.SizedBox(height: 10));

            if (section.students.isEmpty) {
              widgets.add(
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: _surface,
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: _border),
                  ),
                  child: pw.Text(
                    'لا يوجد طلاب مسجلون في هذا الفصل',
                    textAlign: pw.TextAlign.center,
                    textDirection: pw.TextDirection.rtl,
                    style: const pw.TextStyle(
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            } else {
              widgets.add(b.buildClassTable(section));
            }
          }

          return widgets;
        },
      ),
    );

    return pdf.save();
  }
}

/// A run of text that is either entirely Latin (LTR) or entirely Arabic (RTL).
class _Run {
  _Run(this.text, {required this.isLatin});

  final String text;
  final bool isLatin;
}

class _ReportBuilder {
  _ReportBuilder({
    required this.latinRegular,
    required this.latinBold,
  });

  final pw.Font latinRegular;
  final pw.Font latinBold;

  // ---------------------------------------------------------------------------
  // Bidi helpers
  // ---------------------------------------------------------------------------

  static bool _isArabicRune(int r) =>
      (r >= 0x0600 && r <= 0x06FF) ||
      (r >= 0x0750 && r <= 0x077F) ||
      (r >= 0xFB50 && r <= 0xFDFF) ||
      (r >= 0xFE70 && r <= 0xFEFF);

  static bool _isLatinRune(int r) =>
      (r >= 0x41 && r <= 0x5A) || // A-Z
      (r >= 0x61 && r <= 0x7A) || // a-z
      (r >= 0x30 && r <= 0x39); // 0-9

  /// Splits [text] into consecutive Arabic / Latin runs.
  /// Spaces and punctuation stick to the run before them
  /// (or to the first run if they come at the very start).
  List<_Run> _splitRuns(String text) {
    final runs = <_Run>[];
    final buffer = StringBuffer();
    bool? currentIsLatin;
    final leadingNeutrals = StringBuffer();

    void flush() {
      if (buffer.isEmpty || currentIsLatin == null) return;
      runs.add(_Run(buffer.toString(), isLatin: currentIsLatin!));
      buffer.clear();
    }

    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final latin = _isLatinRune(rune);
      final arabic = _isArabicRune(rune);

      if (!latin && !arabic) {
        // neutral: space / punctuation
        if (currentIsLatin == null) {
          leadingNeutrals.write(ch);
        } else {
          buffer.write(ch);
        }
        continue;
      }

      if (currentIsLatin != null && currentIsLatin != latin) {
        flush();
      }
      if (currentIsLatin == null && leadingNeutrals.isNotEmpty) {
        buffer.write(leadingNeutrals.toString());
        leadingNeutrals.clear();
      }
      currentIsLatin = latin;
      buffer.write(ch);
    }
    flush();

    return runs;
  }

  pw.TextStyle _latinStyle(pw.TextStyle style) {
    final isBold = style.fontWeight == pw.FontWeight.bold;
    return style.copyWith(font: isBold ? latinBold : latinRegular);
  }

  pw.Widget _singleRun(
    String text, {
    required bool isLatin,
    required pw.TextStyle style,
    required pw.TextAlign textAlign,
  }) {
    final dir = isLatin ? pw.TextDirection.ltr : pw.TextDirection.rtl;
    return pw.Directionality(
      textDirection: dir,
      child: pw.Text(
        text,
        textAlign: textAlign,
        textDirection: dir, // important: set it on the Text itself
        style: isLatin ? _latinStyle(style) : style,
      ),
    );
  }

  /// Renders text while keeping each part (Arabic / Latin) in its own
  /// correct direction, so mixed strings are never reversed.
  pw.Widget directionalText(
    String text, {
    required pw.TextStyle style,
    pw.TextAlign textAlign = pw.TextAlign.right,
  }) {
    final runs = _splitRuns(text);

    // Nothing recognisable (numbers/punctuation only, empty...) -> plain LTR.
    if (runs.isEmpty) {
      return _singleRun(
        text,
        isLatin: true,
        style: style,
        textAlign: textAlign,
      );
    }

    // Single direction -> simple Text.
    if (runs.length == 1) {
      return _singleRun(
        runs.first.text,
        isLatin: runs.first.isLatin,
        style: style,
        textAlign: textAlign,
      );
    }

    // Mixed -> one Text per run inside an RTL Row
    // (first logical run is placed on the right).
    final children = <pw.Widget>[];
    for (var i = 0; i < runs.length; i++) {
      if (i > 0) children.add(pw.SizedBox(width: 3));
      children.add(
        _singleRun(
          runs[i].text.trim(),
          isLatin: runs[i].isLatin,
          style: style,
          textAlign: pw.TextAlign.center,
        ),
      );
    }

    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: children,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Page parts
  // ---------------------------------------------------------------------------

  pw.Widget buildPageHeader(String dateText) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 12,
      ),
      margin: const pw.EdgeInsets.only(bottom: 10),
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
              directionalText(
                AppConstants.appName,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              directionalText(
                'تقرير الحضور والواجبات التفصيلي للفصول',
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
              directionalText(
                'تاريخ الإنشاء',
                style: const pw.TextStyle(
                  color: PdfColors.grey300,
                  fontSize: 10,
                ),
              ),
              pw.SizedBox(height: 2),
              directionalText(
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

  pw.Widget buildFooter(pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: _border),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          directionalText(
            'تم الإنشاء بواسطة تطبيق ${AppConstants.appName}',
            style: const pw.TextStyle(
              color: _muted,
              fontSize: 10,
            ),
          ),
          directionalText(
            'صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: const pw.TextStyle(
              color: _muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget buildClassTitleBanner(ClassReportSection section) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: pw.BoxDecoration(
        color: _emeraldBg,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(
          color: _emerald,
          width: 1.2,
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: directionalText(
                'اسم الفصل: ${section.group.name}',
                style: pw.TextStyle(
                  color: _emeraldDark,
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),
          directionalText(
            'عدد الطلاب: ${section.students.length}',
            style: pw.TextStyle(
              color: _slate,
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget buildClassTable(ClassReportSection section) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border),
      columnWidths: {
        0: const pw.FlexColumnWidth(1.6),
        1: const pw.FlexColumnWidth(1.6),
        2: const pw.FlexColumnWidth(3.8),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(
            color: _emeraldDark,
          ),
          children: [
            _headerCell('عدد مرات الواجب'),
            _headerCell('عدد مرات الحضور'),
            _headerCell('اسم الطالب'),
          ],
        ),
        ...section.students.asMap().entries.map((entry) {
          final index = entry.key;
          final studentReport = entry.value;
          final bg = index.isEven ? PdfColors.white : _surface;

          return pw.TableRow(
            decoration: pw.BoxDecoration(color: bg),
            children: [
              _numberCell(studentReport.homeworkDoneCount.toString()),
              _numberCell(studentReport.presentCount.toString()),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: directionalText(
                  studentReport.student.name,
                  style: const pw.TextStyle(
                    color: _slate,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  pw.Widget _headerCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 10,
      ),
      child: pw.Center(
        child: directionalText(
          text,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 11.5,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    );
  }

  pw.Widget _numberCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      child: pw.Center(
        child: _singleRun(
          text,
          isLatin: true,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            color: _slate,
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    );
  }
}