import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/cubit/cubit/group_details_cubit.dart';
import 'package:sajilni/cubit/reports/reports_cubit.dart';
import 'package:sajilni/model/teacher_model.dart';
import 'package:sajilni/screens/attendance_screen.dart';
import 'package:sajilni/screens/home_screen.dart';
import 'package:sajilni/screens/profile_screen.dart';
import 'package:sajilni/screens/reports_screen.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/app_bottom_nav.dart';
import 'package:sajilni/widgets/app_drawer.dart';

/// Provides tab-switching and teacher context to screens inside [MainShell].
class MainShellScope extends InheritedWidget {
  const MainShellScope({
    super.key,
    required this.teacher,
    required this.onSelectTab,
    required super.child,
  });

  final TeacherModel? teacher;
  final ValueChanged<AppTab> onSelectTab;

  static MainShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellScope>();
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) {
    return teacher?.id != oldWidget.teacher?.id;
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.teacher});

  final TeacherModel? teacher;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppTab _tab = AppTab.home;
  late final GroupDetailsCubit _groupDetailsCubit;
  late final ReportsCubit _reportsCubit;

  @override
  void initState() {
    super.initState();
    _groupDetailsCubit = GroupDetailsCubit()..getGroupDetails();
    _reportsCubit = ReportsCubit()..loadReports();
  }

  @override
  void dispose() {
    _groupDetailsCubit.close();
    _reportsCubit.close();
    super.dispose();
  }

  void _selectTab(AppTab tab) {
    if (tab == AppTab.reports) {
      _reportsCubit.loadReports();
    }
    if (_tab != tab) {
      setState(() => _tab = tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainShellScope(
      teacher: widget.teacher,
      onSelectTab: _selectTab,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<GroupDetailsCubit>.value(value: _groupDetailsCubit),
          BlocProvider<ReportsCubit>.value(value: _reportsCubit),
        ],
        child: Scaffold(
          body: IndexedStack(
            index: _tab.index,
            children: [
              const HomeScreen(),
              const AttendanceScreen(),
              const ReportsScreen(),
              ProfileScreen(teacher: widget.teacher),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            current: _tab,
            onChanged: _selectTab,
          ),
        ),
      ),
    );
  }
}

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.title,
    required this.body,
    this.drawerActiveIndex = 0,
    this.teacher,
    this.leading,
    this.actions,
    this.floatingAction,
    this.bottomPadding = 24,
  });

  final String title;
  final Widget body;
  final int drawerActiveIndex;
  final TeacherModel? teacher;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingAction;
  final double bottomPadding;

  void _handleDrawerTap(BuildContext context, int index) {
    final scope = MainShellScope.maybeOf(context);
    if (scope == null) return;

    switch (index) {
      case 0:
        scope.onSelectTab(AppTab.home);
      case 1:
        scope.onSelectTab(AppTab.groups);
      case 2:
        scope.onSelectTab(AppTab.reports);
      case 3:
        scope.onSelectTab(AppTab.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = MainShellScope.maybeOf(context);
    final effectiveTeacher = teacher ?? scope?.teacher;
    final compact = Responsive.isCompact(context);
    final hPad = Responsive.horizontalPadding(context);
    final maxW = Responsive.contentMaxWidth(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: AppDrawer(
        activeIndex: drawerActiveIndex,
        teacher: effectiveTeacher,
        onItemTap: (index) => _handleDrawerTap(context, index),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            leading ??
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: compact ? 18 : 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: actions,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: floatingAction != null ? 84 : bottomPadding,
              ),
              child: body,
            ),
          ),
          if (floatingAction != null)
            Positioned(
              left: hPad,
              right: hPad,
              bottom: 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxW.isFinite ? maxW : double.infinity,
                  ),
                  child: floatingAction!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
