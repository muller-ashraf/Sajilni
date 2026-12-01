import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sajilni/cubit/reports/reports_cubit.dart';
import 'package:sajilni/services/student_report_pdf_service.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/app_bottom_nav.dart';
import 'package:sajilni/widgets/glass_card.dart';

enum _HistoryFilter {
  all('الكل'),
  presentOnly('حاضر فقط'),
  absentOnly('غائب فقط'),
  homeworkDone('تم الواجب'),
  homeworkMissed('لم يتم الواجب');

  const _HistoryFilter(this.label);
  final String label;
}

class StudentReportScreen extends StatefulWidget {
  const StudentReportScreen({
    super.key,
    required this.report,
  });

  final StudentReportSummary report;

  @override
  State<StudentReportScreen> createState() => _StudentReportScreenState();
}

class _StudentReportScreenState extends State<StudentReportScreen> {
  final _pdfService = const StudentReportPdfService();
  _HistoryFilter _filter = _HistoryFilter.all;
  bool _showAllHistory = false;
  bool _isSharing = false;

  List<StudentHistoryEntry> get _filteredHistory {
    return widget.report.history.where((entry) {
      switch (_filter) {
        case _HistoryFilter.all:
          return true;
        case _HistoryFilter.presentOnly:
          return entry.isPresent == true;
        case _HistoryFilter.absentOnly:
          return entry.isPresent == false;
        case _HistoryFilter.homeworkDone:
          return entry.isHomeworkDone == true;
        case _HistoryFilter.homeworkMissed:
          return entry.isHomeworkDone == false;
      }
    }).toList();
  }

  Future<void> _sharePdfReport() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      await _pdfService.shareStudentReport(widget.report);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر إنشاء أو مشاركة ملف PDF. حاول مرة أخرى.'),
            backgroundColor: AppColors.absent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final filtered = _filteredHistory;
    final displayed =
        _showAllHistory ? filtered : filtered.take(10).toList();
    final hasMore = !_showAllHistory && filtered.length > displayed.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward,
            color: AppColors.primaryLight,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'تقرير الطالب التفصيلي',
          style: TextStyle(
            color: AppColors.primaryLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_isSharing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'مشاركة التقرير PDF',
              icon: const Icon(
                Icons.share_outlined,
                color: AppColors.primaryLight,
              ),
              onPressed: _sharePdfReport,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          GlassCard(
            accentBorder: AppColors.primary,
            accentWidth: 4,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        report.student.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '#${report.student.id}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.fingerprint,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            report.groupName,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.school_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryLight,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: AppColors.primaryLight,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: report.isGoodStanding
                              ? AppColors.primary
                              : AppColors.salmon,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          report.isGoodStanding ? 'منتظم' : 'يحتاج متابعة',
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'إنجاز الواجبات',
                  value: '${report.homeworkPercent}%',
                  subtitle:
                      '${report.homeworkDoneCount} من ${report.homeworkTotal}',
                  progress: report.homeworkRate,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryCard(
                  title: 'نسبة الحضور',
                  value: '${report.attendancePercent}%',
                  subtitle:
                      '${report.presentCount} من ${report.attendanceTotal}',
                  progress: report.attendanceRate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PopupMenuButton<_HistoryFilter>(
                color: AppColors.cardSolid,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onSelected: (value) {
                  setState(() {
                    _filter = value;
                    _showAllHistory = false;
                  });
                },
                itemBuilder: (_) => _HistoryFilter.values
                    .map(
                      (f) => PopupMenuItem<_HistoryFilter>(
                        value: f,
                        child: Text(f.label),
                      ),
                    )
                    .toList(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.filter_list,
                        size: 16,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _filter == _HistoryFilter.all
                            ? 'فلترة'
                            : _filter.label,
                        style: const TextStyle(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Text(
                'سجل المتابعة التاريخي',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (displayed.isEmpty)
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: const Center(
                child: Text(
                  'لا توجد سجلات متابعة مطابقة حتى الآن',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...displayed.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HistoryCard(entry: entry),
              ),
            ),
          if (hasMore)
            InkWell(
              onTap: () => setState(() => _showAllHistory = true),
              borderRadius: BorderRadius.circular(12),
              child: const GlassCard(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'عرض المزيد من السجلات',
                    style: TextStyle(color: AppColors.primaryLight),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: AppTab.reports,
        onChanged: (tab) => Navigator.pop(context, tab),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
  });

  final String title;
  final String value;
  final String subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accentBorder: AppColors.primary,
      child: Column(
        children: [
          Icon(
            Icons.insights,
            color: AppColors.primaryLight.withValues(alpha: 0.8),
            size: 36,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryLight,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.surface,
              color: AppColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final StudentHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat('d MMMM yyyy', 'ar').format(entry.date);
    final dayText = DateFormat('EEEE', 'ar').format(entry.date);

    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _StatusBadge(
                label: entry.isHomeworkDone == null
                    ? 'غير مسجل'
                    : (entry.isHomeworkDone! ? 'تم الواجب' : 'لم يتم'),
                positive: entry.isHomeworkDone,
              ),
              const SizedBox(width: 8),
              _StatusBadge(
                label: entry.isPresent == null
                    ? 'غير مسجل'
                    : (entry.isPresent! ? 'حاضر' : 'غائب'),
                positive: entry.isPresent,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                dateText,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                dayText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.positive});

  final String label;
  final bool? positive;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final Color bg;
    if (positive == null) {
      color = AppColors.textSecondary;
      bg = AppColors.cardSolid;
    } else if (positive!) {
      color = AppColors.primaryLight;
      bg = AppColors.presentBg;
    } else {
      color = AppColors.salmon;
      bg = AppColors.absentBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
