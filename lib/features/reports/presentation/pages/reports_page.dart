import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/app/router/app_router.dart';
import 'package:sajilni/app/widgets/main_shell_scope.dart';
import 'package:sajilni/app/widgets/screen_scaffold.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/app_error.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/core/widgets/glass_card.dart';
import 'package:sajilni/core/widgets/mini_progress_bar.dart';
import 'package:sajilni/core/widgets/primary_button.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/presentation/cubit/reports_cubit.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final _searchController = TextEditingController();
  bool _showAll = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isWide = Responsive.width(context) >= 650;

    return ScreenScaffold(
      title: AppConstants.appName,
      drawerActiveIndex: 2,
      body: BlocBuilder<ReportsCubit, ReportsState>(
        builder: (context, state) {
          if (state is ReportsLoading || state is ReportsInitial) {
            return const AppLoading();
          }

          if (state is ReportsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<ReportsCubit>().loadReports(),
            );
          }

          if (state is! ReportsLoaded) {
            return const SizedBox.shrink();
          }

          final filtered = state.filteredReports;
          final displayed = _showAll ? filtered : filtered.take(10).toList();
          final subtitleText = state.selectedGroup != null
              ? '${filtered.length} طالب في ${state.selectedGroup!.name}'
              : '${filtered.length} طالب مسجل';

          final searchField = TextField(
            controller: _searchController,
            textAlign: TextAlign.right,
            onChanged: (value) =>
                context.read<ReportsCubit>().setSearchQuery(value),
            decoration: InputDecoration(
              hintText: 'ابحث عن اسم الطالب...',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.cardSolid,
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textSecondary,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ReportsCubit>().setSearchQuery('');
                        setState(() {});
                      },
                    )
                  : null,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                borderSide: BorderSide(color: AppColors.border),
              ),
            ),
          );

          final groupFilter = PopupMenuButton<int?>(
            color: AppColors.cardSolid,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (groupId) {
              context.read<ReportsCubit>().selectGroup(groupId);
            },
            itemBuilder: (_) => [
              const PopupMenuItem<int?>(
                value: null,
                child: Text('كل المجموعات'),
              ),
              ...state.groups.map(
                (g) => PopupMenuItem<int?>(
                  value: g.id,
                  child: Text(g.name),
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardSolid,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.expand_more,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      state.selectedGroup?.name ?? 'كل المجموعات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          );

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ReportsCubit>().loadReports(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
              child: ResponsiveContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isWide)
                      Row(
                        children: [
                          Expanded(child: searchField),
                          const SizedBox(width: 12),
                          groupFilter,
                        ],
                      )
                    else ...[
                      searchField,
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: groupFilter,
                      ),
                    ],
                    
                    
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _ReportStatCard(
                            label: 'الواجبات',
                            value: '${state.averageHomeworkPercent}%',
                            color: AppColors.salmon,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ReportStatCard(
                            label: 'متوسط الحضور',
                            value: '${state.averageAttendancePercent}%',
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'تصدير تقرير PDF',
                      icon: Icons.picture_as_pdf_rounded,
                      color: AppColors.primary,
                      onPressed: () {
                        final sections = state.selectedClassSections;
                        final hasAnyStudents = sections.any(
                          (section) => section.students.isNotEmpty,
                        );
                        if (sections.isEmpty || !hasAnyStudents) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'لا توجد فصول أو طلاب لتصدير التقرير',
                              ),
                              backgroundColor: AppColors.absent,
                            ),
                          );
                          return;
                        }
                        AppRouter.toClassReportPreview(
                          context,
                          sections: sections,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            context.read<ReportsCubit>().resetFilters();
                            setState(() => _showAll = true);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.arrow_back_ios_new,
                                size: 12,
                                color: AppColors.primaryLight,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'عرض الكل',
                                style: TextStyle(color: AppColors.primaryLight),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'سجلات الطلاب',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                subtitleText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (displayed.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'لا توجد سجلات طلاب مطابقة',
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
                            .map(
                              (report) => _StudentRecordCard(
                                report: report,
                                onTap: () async {
                                  final selectedTab =
                                      await AppRouter.toStudentReport(
                                    context,
                                    report: report,
                                  );
                                  if (selectedTab != null && context.mounted) {
                                    MainShellScope.maybeOf(context)
                                        ?.onSelectTab(selectedTab);
                                  }
                                },
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportStatCard extends StatelessWidget {
  const _ReportStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentRecordCard extends StatelessWidget {
  const _StudentRecordCard({
    required this.report,
    required this.onTap,
  });

  final StudentReportSummary report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = report.isGoodStanding;
    final accent = active ? AppColors.primary : AppColors.salmon;
    final homeworkColor = active ? AppColors.blue : AppColors.salmon;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: GlassCard(
        accentBorder: accent,
        accentWidth: 4,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 330;

            final avatar = Stack(
              children: [
                CircleAvatar(
                  radius: narrow ? 20 : 24,
                  backgroundColor: AppColors.presentBg,
                  child: Icon(Icons.person, color: accent),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.background,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            );

            final metrics = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MiniProgressBar(
                      width: narrow ? 48 : 64,
                      value: report.attendanceRate,
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'حضور: ${report.presentCount}/${report.attendanceTotal}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MiniProgressBar(
                      width: narrow ? 48 : 64,
                      value: report.homeworkRate,
                      color: homeworkColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'واجب: ${report.homeworkDoneCount}/${report.homeworkTotal}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            );

            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  report.student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  report.groupName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            );

            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: info),
                      const SizedBox(width: 10),
                      avatar,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      metrics,
                      Icon(
                        Icons.history,
                        size: 18,
                        color: AppColors.textSecondary.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    metrics,
                    const SizedBox(height: 8),
                    Icon(
                      Icons.history,
                      size: 18,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(child: info),
                const SizedBox(width: 12),
                avatar,
              ],
            );
          },
        ),
      ),
    );
  }
}
