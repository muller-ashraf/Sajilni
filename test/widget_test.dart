import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sajilni/cubit/auth/auth_cubit.dart';
import 'package:sajilni/cubit/reports/reports_cubit.dart';
import 'package:sajilni/main.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/model/teacher_model.dart';
import 'package:sajilni/repositories/auth_repository.dart';
import 'package:sajilni/screens/main_shell.dart';
import 'package:sajilni/screens/profile_screen.dart';
import 'package:sajilni/screens/student_report_screen.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/app_bottom_nav.dart';
import 'package:sajilni/widgets/app_drawer.dart';
import 'package:sajilni/widgets/progress_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _FakeAuthRepository implements AuthRepository {
  Session? _session;
  TeacherModel? _teacher;

  @override
  User? get currentUser => _session?.user;

  @override
  Session? get currentSession => _session;

  @override
  Stream<supabase.AuthState> get onAuthStateChange => const Stream.empty();
  @override
  Future<TeacherModel> getTeacherProfile() async {
    return _teacher ??
        const TeacherModel(
          id: 'teacher-1',
          fullName: 'أحمد محمود',
          email: 'ahmed@example.com',
        );
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return AuthResponse();
  }

  @override
  Future<void> signOut() async {
    _session = null;
  }

  @override
  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return AuthResponse();
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Unauthenticated user sees LoginScreen with Sajilni branding', (
    WidgetTester tester,
  ) async {
    final authCubit = AuthCubit(authRepository: _FakeAuthRepository());

    await tester.pumpWidget(SajilniApp(authCubit: authCubit));
    await authCubit.checkSession();
    await tester.pumpAndSettle();

    expect(find.text('سجلني | Sajilni'), findsOneWidget);
    expect(find.text('تسجيل دخول المعلم'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('EduManage'), findsNothing);
    expect(find.text('Muller Sajilni'), findsNothing);

    await authCubit.close();
  });

  testWidgets('ProfileScreen displays teacher info and sign out button', (
    WidgetTester tester,
  ) async {
    final authCubit = AuthCubit(authRepository: _FakeAuthRepository());
    const teacher = TeacherModel(
      id: 't-1',
      fullName: 'سارة علي',
      email: 'sara@sajilni.app',
    );

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: const SajilniApp(homeOverride: ProfileScreen(teacher: teacher)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سارة علي'), findsOneWidget);
    expect(find.text('sara@sajilni.app'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await authCubit.close();
  });

  testWidgets('AppDrawer renders unified dashboard design and handles selection', (
    WidgetTester tester,
  ) async {
    int? tappedIndex;
    const teacher = TeacherModel(
      id: 't-1',
      fullName: 'محمود حسن',
      email: 'mahmoud@sajilni.app',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: AppDrawer(
              activeIndex: 1,
              teacher: teacher,
              onItemTap: (i) => tappedIndex = i,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('محمود حسن'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المجموعات'), findsOneWidget);
    expect(find.text('التقارير'), findsOneWidget);
    expect(find.text('الملف الشخصي'), findsOneWidget);

    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();
    expect(tappedIndex, 2);
  });

  testWidgets('MiniProgressBar guards against NaN and Infinity safely', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              MiniProgressBar(value: double.nan),
              MiniProgressBar(value: double.infinity),
              MiniProgressBar(value: 0.5),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(MiniProgressBar), findsNWidgets(3));
  });

  testWidgets('StudentReportScreen renders real report and filter options', (
    WidgetTester tester,
  ) async {
    final report = StudentReportSummary(
      student: StudentModel(
        id: 7,
        name: 'عمر خالد',
        mobile: '01000000000',
        location: 'القاهرة',
        groupId: 1,
      ),
      groupName: 'مجموعة الفجر',
      presentCount: 2,
      attendanceTotal: 2,
      homeworkDoneCount: 1,
      homeworkTotal: 2,
      history: [
        StudentHistoryEntry(
          date: DateTime(2026, 11, 20),
          isPresent: true,
          isHomeworkDone: true,
        ),
        StudentHistoryEntry(
          date: DateTime(2026, 11, 18),
          isPresent: true,
          isHomeworkDone: false,
        ),
      ],
    );

    await tester.pumpWidget(
      SajilniApp(homeOverride: StudentReportScreen(report: report)),
    );
    await tester.pumpAndSettle();

    expect(find.text('عمر خالد'), findsOneWidget);
    expect(find.text('مجموعة الفجر'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    // Verify GroupModel still compiles cleanly in test file
    expect(GroupModel(id: 1, name: 'مجموعة الفجر').name, 'مجموعة الفجر');
  });

  testWidgets('ScreenScaffold opens single drawer, highlights active item, and routes all tabs', (
    WidgetTester tester,
  ) async {
    final selectedTabs = <AppTab>[];
    const teacher = TeacherModel(
      id: 't-1',
      fullName: 'محمود حسن',
      email: 'mahmoud@sajilni.app',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MainShellScope(
            teacher: teacher,
            onSelectTab: selectedTabs.add,
            child: const ScreenScaffold(
              title: 'التقارير',
              drawerActiveIndex: 2,
              body: SizedBox(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.drawer, isNotNull);
    expect(scaffold.endDrawer, isNull);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles.length, 4);
    expect(tiles[0].tileColor, isNull);
    expect(tiles[1].tileColor, isNull);
    expect(tiles[2].tileColor, AppColors.primary);
    expect(tiles[3].tileColor, isNull);

    await tester.tap(find.text('المجموعات'));
    await tester.pumpAndSettle();
    expect(selectedTabs, [AppTab.groups]);
  });
}
