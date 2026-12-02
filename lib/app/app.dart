import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/app/widgets/main_shell_scope.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/theme/app_theme.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/features/attendance/presentation/pages/attendance_page.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';
import 'package:sajilni/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:sajilni/features/authentication/presentation/pages/email_confirmation_page.dart';
import 'package:sajilni/features/authentication/presentation/pages/login_page.dart';
import 'package:sajilni/features/groups/presentation/cubit/groups_cubit.dart';
import 'package:sajilni/features/groups/presentation/pages/home_page.dart';
import 'package:sajilni/features/profile/presentation/pages/profile_page.dart';
import 'package:sajilni/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:sajilni/features/reports/presentation/pages/reports_page.dart';

class SajilniApp extends StatelessWidget {
  const SajilniApp({
    super.key,
    required this.dependencies,
    this.authCubitOverride,
    this.homeOverride,
  });

  final AppDependencies dependencies;
  final AuthCubit? authCubitOverride;
  final Widget? homeOverride;

  @override
  Widget build(BuildContext context) {
    return AppDependenciesScope(
      dependencies: dependencies,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.dark(),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: homeOverride ??
            BlocProvider<AuthCubit>(
              create: (_) =>
                  authCubitOverride ??
                  (dependencies.createAuthCubit()..initialize()),
              child: const AuthGate(),
            ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: AppLoading(message: 'جاري التحقق من الجلسة...'),
          );
        }

        if (state is AuthAuthenticated) {
          return MainShell(
            key: ValueKey(state.teacher.id),
            teacher: state.teacher,
          );
        }

        if (state is AuthNeedsEmailConfirmation) {
          return EmailConfirmationPage(email: state.email);
        }

        return const LoginPage();
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.teacher});

  final Teacher? teacher;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppTab _tab = AppTab.home;
  late final GroupsCubit _groupsCubit;
  late final ReportsCubit _reportsCubit;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final deps = AppDependenciesScope.of(context);
      _groupsCubit = deps.createGroupsCubit()..loadGroups();
      _reportsCubit = deps.createReportsCubit()..loadReports();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    if (_initialized) {
      _groupsCubit.close();
      _reportsCubit.close();
    }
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
          BlocProvider<GroupsCubit>.value(value: _groupsCubit),
          BlocProvider<ReportsCubit>.value(value: _reportsCubit),
        ],
        child: Scaffold(
          body: IndexedStack(
            index: _tab.index,
            children: [
              const HomePage(),
              const AttendancePage(),
              const ReportsPage(),
              ProfilePage(teacher: widget.teacher),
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
