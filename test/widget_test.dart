import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sajilni/app/app.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/app/widgets/app_drawer.dart';
import 'package:sajilni/app/widgets/main_shell_scope.dart';
import 'package:sajilni/app/widgets/screen_scaffold.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/widgets/mini_progress_bar.dart';
import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';
import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';
import 'package:sajilni/features/authentication/domain/repositories/auth_repository.dart';
import 'package:sajilni/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';
import 'package:sajilni/features/profile/presentation/pages/profile_page.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/domain/repositories/report_share_service.dart';
import 'package:sajilni/features/reports/presentation/pages/student_report_page.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class _FakeAuthRepo implements AuthRepository {
  final _controller = StreamController<bool>.broadcast();

  @override
  bool get hasActiveSession => false;

  @override
  Stream<bool> get onSessionChanged => _controller.stream;

  @override
  Future<Teacher> getCurrentTeacher() async => const Teacher(
        id: 't-1',
        fullName: 'أحمد محمود',
        email: 'ahmed@sajilni.app',
      );

  @override
  Future<AuthSessionResult> signIn({
    required String email,
    required String password,
  }) async =>
      const AuthSessionResult.unauthenticated();

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthSessionResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async =>
      const AuthSessionResult.unauthenticated();

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) {
    // TODO: implement changePassword
    throw UnimplementedError();
  }
}

class _FakeGroupRepo implements GroupRepository {
  @override
  Future<Group> addGroup(String name) async => Group(id: 2, name: name);

  @override
  Future<void> deleteGroup(int groupId) async {}

  @override
  Future<List<Group>> getGroups() async => const [
        Group(id: 1, name: 'مجموعة الفجر'),
        Group(id: 2, name: 'مجموعة النور'),
      ];

  @override
  Future<Group> updateGroup({
    required int groupId,
    required String name,
  }) async =>
      Group(id: groupId, name: name);
}

class _FakeStudentRepo implements StudentRepository {
  @override
  Future<Student> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async =>
      Student(id: 99, name: name, groupId: groupId);

  @override
  Future<void> deleteStudent(int studentId) async {}

  @override
  Future<List<Student>> getAllStudents() async => const [
        Student(id: 1, name: 'عمر خالد', groupId: 1, mobile: '01000000000'),
        Student(id: 2, name: 'سارة علي', groupId: 2, location: 'القاهرة'),
      ];

  @override
  Future<List<Student>> getStudentsByGroup(int groupId) async => const [
        Student(id: 1, name: 'عمر خالد', groupId: 1, mobile: '01000000000'),
      ];

  @override
  Future<Student> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async =>
      Student(id: studentId, name: name, groupId: 1);
}

class _FakeAttendanceRepo implements AttendanceRepository {
  @override
  Future<List<AttendanceRecord>> getAllAttendance({int? groupId}) async =>
      const [];

  @override
  Future<List<AttendanceRecord>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      const [];

  @override
  Future<List<AttendanceRecord>> getAttendanceByStudent(int studentId) async =>
      const [];

  @override
  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  }) async {}
}

class _FakeHomeworkRepo implements HomeworkRepository {
  @override
  Future<List<HomeworkRecord>> getAllHomework({int? groupId}) async => const [];

  @override
  Future<List<HomeworkRecord>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      const [];

  @override
  Future<List<HomeworkRecord>> getHomeworkByStudent(int studentId) async =>
      const [];

  @override
  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  }) async {}
}

class _FakeShareService implements ReportShareService {
  @override
  Future<void> shareStudentReport(StudentReportSummary report) async {}
}

AppDependencies _createTestDeps() {
  return AppDependencies(
    authRepository: _FakeAuthRepo(),
    groupRepository: _FakeGroupRepo(),
    studentRepository: _FakeStudentRepo(),
    attendanceRepository: _FakeAttendanceRepo(),
    homeworkRepository: _FakeHomeworkRepo(),
    reportShareService: _FakeShareService(),
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Unauthenticated user sees LoginPage with Sajilni branding', (
    WidgetTester tester,
  ) async {
    final deps = _createTestDeps();
    final authCubit = deps.createAuthCubit();

    await tester.pumpWidget(
      SajilniApp(dependencies: deps, authCubitOverride: authCubit),
    );
    await authCubit.checkSession();
    await tester.pumpAndSettle();

    expect(find.text('سجلني | Sajilni'), findsOneWidget);
    expect(find.text('تسجيل دخول المعلم'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);

    await authCubit.close();
  });

  testWidgets('ProfilePage displays teacher info and sign out button', (
    WidgetTester tester,
  ) async {
    final deps = _createTestDeps();
    final authCubit = deps.createAuthCubit();
    const teacher = Teacher(
      id: 't-1',
      fullName: 'سارة علي',
      email: 'sara@sajilni.app',
    );

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: SajilniApp(
          dependencies: deps,
          homeOverride: const ProfilePage(teacher: teacher),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سارة علي'), findsOneWidget);
    expect(find.text('sara@sajilni.app'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await authCubit.close();
  });

  testWidgets('ScreenScaffold opens single drawer, highlights active item, and routes all tabs', (
    WidgetTester tester,
  ) async {
    final selectedTabs = <AppTab>[];
    const teacher = Teacher(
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

    expect(find.byType(AppDrawer), findsOneWidget);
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

  testWidgets('MainShell & StudentReportPage render cleanly across phone, landscape, and tablet sizes', (
    WidgetTester tester,
  ) async {
    final deps = _createTestDeps();
    const teacher = Teacher(
      id: 't-1',
      fullName: 'أحمد محمود',
      email: 'ahmed@sajilni.app',
    );
    const report = StudentReportSummary(
      student: Student(
        id: 7,
        name: 'عمر خالد عبد الرحمن',
        mobile: '01000000000',
        location: 'القاهرة - مدينة نصر',
        groupId: 1,
      ),
      groupName: 'مجموعة الفجر المتقدمة',
      presentCount: 2,
      attendanceTotal: 2,
      homeworkDoneCount: 1,
      homeworkTotal: 2,
      history: [],
    );

    final testSizes = [
      const Size(320, 568), // Small phone
      const Size(412, 915), // Large phone
      const Size(640, 360), // Phone landscape
      const Size(800, 1280), // Tablet portrait
      const Size(1024, 768), // Tablet landscape
    ];

    for (final size in testSizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.25),
          ),
          child: SajilniApp(
            dependencies: deps,
            homeOverride: const MainShell(teacher: teacher),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أهلاً بك مجدداً'), findsOneWidget);
      expect(find.text('مجموعة الفجر'), findsOneWidget);

      await tester.tap(find.text('التقارير').last);
      await tester.pumpAndSettle();
      expect(find.text('سجلات الطلاب'), findsOneWidget);

      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.25),
          ),
          child: SajilniApp(
            dependencies: deps,
            homeOverride: const StudentReportPage(report: report),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('عمر خالد عبد الرحمن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
