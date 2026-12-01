import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/core/const_widget/app_error.dart';
import 'package:sajilni/core/const_widget/app_loading.dart';
import 'package:sajilni/cubit/reports/reports_cubit.dart';
import 'package:sajilni/screens/main_shell.dart';
import 'package:sajilni/screens/student_report_screen.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/app_bottom_nav.dart';
import 'package:sajilni/widgets/glass_card.dart';
import 'package:sajilni/widgets/progress_bar.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _searchController = TextEditingController();
  bool _showAll = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'سجلني | Sajilni',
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
          final displayed =
              _showAll ? filtered : filtered.take(10).toList();
          final subtitleText = state.selectedGroup != null
              ? '${filtered.length} طالب في ${state.selectedGroup!.name}'
              : '${filtered.length} طالب مسجل';

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ReportsCubit>().loadReports(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                TextField(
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
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: PopupMenuButton<int?>(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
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
                          Text(
                            state.selectedGroup?.name ?? 'كل المجموعات',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
                    Column(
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
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
                  ...displayed.map((report) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StudentRecordCard(
                        report: report,
                        onTap: () async {
                          final selectedTab =
                              await Navigator.of(context).push<AppTab>(
                            MaterialPageRoute<AppTab>(
                              builder: (_) =>
                                  StudentReportScreen(report: report),
                            ),
                          );
                          if (selectedTab != null && context.mounted) {
                            MainShellScope.maybeOf(context)
                                ?.onSelectTab(selectedTab);
                          }
                        },
                      ),
                    );
                  }),
              ],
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
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MiniProgressBar(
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
                  children: [
                    MiniProgressBar(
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
                const SizedBox(height: 8),
                Icon(
                  Icons.history,
                  size: 18,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
              ],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    report.student.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    report.groupName,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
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
            ),
          ],
        ),
      ),
    );
  }
}
