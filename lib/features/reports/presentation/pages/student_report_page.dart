import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/glass_card.dart';
import 'package:sajilni/features/reports/data/services/student_report_pdf_service.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/domain/usecases/share_student_report_usecase.dart';

enum _HistoryFilter {
  all('الكل'),
  presentOnly('حاضر فقط'),
  absentOnly('غائب فقط'),
  homeworkDone('تم الواجب'),
  homeworkMissed('لم يتم الواجب');

  const _HistoryFilter(this.label);
  final String label;
}

class StudentReportPage extends StatefulWidget {
  const StudentReportPage({
    super.key,
    required this.report,
    this.shareUseCaseOverride,
  });

  final StudentReportSummary report;
  final ShareStudentReportUseCase? shareUseCaseOverride;

  @override
  State<StudentReportPage> createState() => _StudentReportPageState();
}

class _StudentReportPageState extends State<StudentReportPage> {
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
      final shareUseCase =
          widget.shareUseCaseOverride ??
          AppDependenciesScope.maybeOf(context)?.shareStudentReportUseCase ??
          const ShareStudentReportUseCase(StudentReportPdfService());
      await shareUseCase(widget.report);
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
    final compact = Responsive.isCompact(context);
    final hPad = Responsive.horizontalPadding(context);
    final report = widget.report;
    final filtered = _filteredHistory;
    final displayed = _showAllHistory ? filtered : filtered.take(10).toList();
    final hasMore = !_showAllHistory && filtered.length > displayed.length;
    final avatarSize = compact ? 62.0 : 80.0;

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
        title: Text(
          'تقرير الطالب التفصيلي',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.primaryLight,
            fontSize: compact ? 16 : 18,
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
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 24),
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 18 : 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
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
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                child: Text(
                                  report.groupName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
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
                    SizedBox(width: compact ? 12 : 16),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryLight,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: compact ? 32 : 40,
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
                  SizedBox(width: compact ? 10 : 16),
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
                  const Flexible(
                    child: Text(
                      'سجل المتابعة التاريخي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (displayed.isEmpty)
                const GlassCard(
                  padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  child: Center(
                    child: Text(
                      'لا توجد سجلات متابعة مطابقة حتى الآن',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ResponsiveGrid(
                  spacing: 12,
                  runSpacing: 12,
                  mobileColumns: 1,
                  tabletColumns: 2,
                  largeColumns: 2,
                  children: displayed
                      .map((entry) => _HistoryCard(entry: entry))
                      .toList(),
                ),
              if (hasMore) ...[
                const SizedBox(height: 12),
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
            ],
          ),
        ),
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
    final safeProgress = (progress.isNaN || progress.isInfinite)
        ? 0.0
        : progress.clamp(0.0, 1.0);

    return GlassCard(
      accentBorder: AppColors.primary,
      child: Column(
        children: [
          Icon(
            Icons.insights,
            color: AppColors.primaryLight.withValues(alpha: 0.8),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryLight,
              fontSize: 22,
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
              value: safeProgress,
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

    final badges = Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _StatusBadge(
          label: entry.isHomeworkDone == null
              ? 'غير مسجل'
              : (entry.isHomeworkDone! ? 'تم الواجب' : 'لم يتم'),
          positive: entry.isHomeworkDone,
        ),
        _StatusBadge(
          label: entry.isPresent == null
              ? 'غير مسجل'
              : (entry.isPresent! ? 'حاضر' : 'غائب'),
          positive: entry.isPresent,
        ),
      ],
    );

    final dateColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          dateText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          dayText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );

    return GlassCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(alignment: Alignment.centerRight, child: dateColumn),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerLeft, child: badges),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: badges),
              const SizedBox(width: 8),
              dateColumn,
            ],
          );
        },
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
