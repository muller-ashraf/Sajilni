import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/app/widgets/screen_scaffold.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/app_error.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/core/widgets/primary_button.dart';
import 'package:sajilni/features/attendance/presentation/cubit/attendance_cubit.dart';
import 'package:sajilni/features/attendance/presentation/widgets/date_card.dart';
import 'package:sajilni/features/attendance/presentation/widgets/group_selector_button.dart';
import 'package:sajilni/features/attendance/presentation/widgets/student_attendance_card.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/presentation/cubit/groups_cubit.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key, this.cubitOverride});

  final AttendanceCubit? cubitOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AttendanceCubit>(
      create: (ctx) =>
          cubitOverride ?? AppDependenciesScope.of(ctx).createAttendanceCubit(),
      child: const _AttendanceView(),
    );
  }
}

class _AttendanceView extends StatefulWidget {
  const _AttendanceView();

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  Group? _selectedGroup;
  DateTime _selectedDate = DateTime.now();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadSelection() {
    final group = _selectedGroup;
    if (group == null) return;
    context.read<AttendanceCubit>().loadGroupDate(
          group: group,
          date: _selectedDate,
        );
  }

  Future<void> _saveDailyRecord() async {
    final error = await context.read<AttendanceCubit>().saveDailyRecord();
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.absent),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ سجل الحضور والواجبات بنجاح'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isWide = Responsive.width(context) >= 650;

    final groupsState = context.watch<GroupsCubit>().state;
    final groups = groupsState is GroupsLoaded
        ? groupsState.groups
        : const <Group>[];

    if (_selectedGroup != null && groups.isNotEmpty) {
      final matching = groups.where((g) => g.id == _selectedGroup!.id);
      if (matching.isEmpty) {
        _selectedGroup = null;
      } else {
        _selectedGroup = matching.first;
      }
    }

    final attendanceState = context.watch<AttendanceCubit>().state;
    final isSaving =
        attendanceState is AttendanceLoaded && attendanceState.isSaving;

    final groupSelector = GroupSelectorButton(
      groups: groups,
      selectedGroup: _selectedGroup,
      onChanged: (group) {
        setState(() => _selectedGroup = group);
        _reloadSelection();
      },
    );

    final dateCard = DateCard(
      initialDate: _selectedDate,
      onDateChanged: (date) {
        setState(() => _selectedDate = date);
        _reloadSelection();
      },
    );

    return ScreenScaffold(
      title: 'الحضور والواجبات',
      drawerActiveIndex: 1,
      floatingAction: _selectedGroup != null
          ? PrimaryButton(
              color: isSaving ? AppColors.borderMuted : Colors.blue,
              label: isSaving ? 'جاري الحفظ...' : 'حفظ سجل اليوم',
              icon: isSaving ? Icons.hourglass_top_rounded : Icons.send_rounded,
              onPressed: isSaving ? () {} : _saveDailyRecord,
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await context.read<GroupsCubit>().loadGroups();
          if (mounted) _reloadSelection();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: groupSelector),
                      const SizedBox(width: 16),
                      Expanded(child: dateCard),
                    ],
                  )
                else ...[
                  groupSelector,
                  const SizedBox(height: 16),
                  dateCard,
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  textAlign: TextAlign.right,
                  onChanged: (value) =>
                      context.read<AttendanceCubit>().setSearchQuery(value),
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
                              context
                                  .read<AttendanceCubit>()
                                  .setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_selectedGroup == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'اختر مجموعة لعرض وتسجيل الحضور والواجبات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  )
                else
                  _buildBody(context, attendanceState),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AttendanceState state) {
    if (state is AttendanceLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: AppLoading(),
      );
    }

    if (state is AttendanceError) {
      return AppErrorWidget(
        message: state.message,
        onRetry: _reloadSelection,
      );
    }

    if (state is! AttendanceLoaded) {
      return const SizedBox.shrink();
    }

    final filtered = state.filteredItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Text(
            state.group.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryLight,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${state.items.length} مسجلون',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
        const SizedBox(height: 16),
        if (state.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'لا يوجد طلاب في هذه المجموعة بعد',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'لا توجد نتائج مطابقة للبحث',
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
            children: filtered
                .map(
                  (item) => StudentAttendanceCard(
                    student: item.student,
                    isPresent: item.isPresent,
                    isHomeworkDone: item.isHomeworkDone,
                    onPresenceChanged: (present) => context
                        .read<AttendanceCubit>()
                        .togglePresence(item.student.id, present),
                    onHomeworkChanged: (done) => context
                        .read<AttendanceCubit>()
                        .toggleHomework(item.student.id, done),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
