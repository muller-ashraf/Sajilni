import 'package:flutter/widgets.dart';
import 'package:sajilni/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:sajilni/features/attendance/data/datasources/homework_remote_data_source.dart';
import 'package:sajilni/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:sajilni/features/attendance/data/repositories/homework_repository_impl.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';
import 'package:sajilni/features/attendance/domain/usecases/load_group_attendance_usecase.dart';
import 'package:sajilni/features/attendance/domain/usecases/save_daily_attendance_usecase.dart';
import 'package:sajilni/features/attendance/presentation/cubit/attendance_cubit.dart';
import 'package:sajilni/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:sajilni/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:sajilni/features/authentication/domain/repositories/auth_repository.dart';
import 'package:sajilni/features/authentication/domain/usecases/change_password_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/get_current_teacher_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_in_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_out_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_up_usecase.dart';
import 'package:sajilni/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:sajilni/features/groups/data/datasources/group_remote_data_source.dart';
import 'package:sajilni/features/groups/data/repositories/group_repository_impl.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';
import 'package:sajilni/features/groups/domain/usecases/add_group_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/delete_group_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/get_groups_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/update_group_usecase.dart';
import 'package:sajilni/features/groups/presentation/cubit/groups_cubit.dart';
import 'package:sajilni/features/reports/data/services/class_report_pdf_service.dart';
import 'package:sajilni/features/reports/data/services/student_report_pdf_service.dart';
import 'package:sajilni/features/reports/domain/repositories/class_report_pdf_generator.dart';
import 'package:sajilni/features/reports/domain/repositories/report_share_service.dart';
import 'package:sajilni/features/reports/domain/usecases/generate_class_report_pdf_usecase.dart';
import 'package:sajilni/features/reports/domain/usecases/get_reports_summary_usecase.dart';
import 'package:sajilni/features/reports/domain/usecases/share_student_report_usecase.dart';
import 'package:sajilni/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:sajilni/features/students/data/datasources/student_remote_data_source.dart';
import 'package:sajilni/features/students/data/repositories/student_repository_impl.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';
import 'package:sajilni/features/students/domain/usecases/add_student_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/delete_student_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/get_students_by_group_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/update_student_usecase.dart';
import 'package:sajilni/features/students/presentation/cubit/group_students_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Manual Dependency Injection container wiring DataSources -> Repositories -> UseCases -> Cubits.
class AppDependencies {
  final AuthRepository authRepository;
  final GroupRepository groupRepository;
  final StudentRepository studentRepository;
  final AttendanceRepository attendanceRepository;
  final HomeworkRepository homeworkRepository;
  final ReportShareService reportShareService;
  final ClassReportPdfGenerator classReportPdfGenerator;

  late final GetCurrentTeacherUseCase getCurrentTeacherUseCase =
      GetCurrentTeacherUseCase(authRepository);
  late final SignInUseCase signInUseCase = SignInUseCase(authRepository);
  late final SignUpUseCase signUpUseCase = SignUpUseCase(authRepository);
  late final SignOutUseCase signOutUseCase = SignOutUseCase(authRepository);
  late final ChangePasswordUseCase changePasswordUseCase =
      ChangePasswordUseCase(authRepository);

  late final GetGroupsUseCase getGroupsUseCase =
      GetGroupsUseCase(groupRepository);
  late final AddGroupUseCase addGroupUseCase = AddGroupUseCase(groupRepository);
  late final UpdateGroupUseCase updateGroupUseCase =
      UpdateGroupUseCase(groupRepository);
  late final DeleteGroupUseCase deleteGroupUseCase =
      DeleteGroupUseCase(groupRepository);

  late final GetStudentsByGroupUseCase getStudentsByGroupUseCase =
      GetStudentsByGroupUseCase(studentRepository);
  late final AddStudentUseCase addStudentUseCase =
      AddStudentUseCase(studentRepository);
  late final UpdateStudentUseCase updateStudentUseCase =
      UpdateStudentUseCase(studentRepository);
  late final DeleteStudentUseCase deleteStudentUseCase =
      DeleteStudentUseCase(studentRepository);

  late final LoadGroupAttendanceUseCase loadGroupAttendanceUseCase =
      LoadGroupAttendanceUseCase(
    studentRepository: studentRepository,
    attendanceRepository: attendanceRepository,
    homeworkRepository: homeworkRepository,
  );
  late final SaveDailyAttendanceUseCase saveDailyAttendanceUseCase =
      SaveDailyAttendanceUseCase(
    attendanceRepository: attendanceRepository,
    homeworkRepository: homeworkRepository,
  );

  late final GetReportsSummaryUseCase getReportsSummaryUseCase =
      GetReportsSummaryUseCase(
    groupRepository: groupRepository,
    studentRepository: studentRepository,
    attendanceRepository: attendanceRepository,
    homeworkRepository: homeworkRepository,
  );
  late final ShareStudentReportUseCase shareStudentReportUseCase =
      ShareStudentReportUseCase(reportShareService);
  late final GenerateClassReportPdfUseCase generateClassReportPdfUseCase =
      GenerateClassReportPdfUseCase(classReportPdfGenerator);

  AppDependencies({
    required this.authRepository,
    required this.groupRepository,
    required this.studentRepository,
    required this.attendanceRepository,
    required this.homeworkRepository,
    this.reportShareService = const StudentReportPdfService(),
    this.classReportPdfGenerator = const ClassReportPdfService(),
  });

  factory AppDependencies.fromSupabase(SupabaseClient client) {
    return AppDependencies(
      authRepository: AuthRepositoryImpl(SupabaseAuthRemoteDataSource(client)),
      groupRepository:
          GroupRepositoryImpl(SupabaseGroupRemoteDataSource(client)),
      studentRepository:
          StudentRepositoryImpl(SupabaseStudentRemoteDataSource(client)),
      attendanceRepository:
          AttendanceRepositoryImpl(SupabaseAttendanceRemoteDataSource(client)),
      homeworkRepository:
          HomeworkRepositoryImpl(SupabaseHomeworkRemoteDataSource(client)),
      reportShareService: const StudentReportPdfService(),
      classReportPdfGenerator: const ClassReportPdfService(),
    );
  }

  AuthCubit createAuthCubit() {
    return AuthCubit(
      getCurrentTeacher: getCurrentTeacherUseCase,
      signIn: signInUseCase,
      signUp: signUpUseCase,
      signOut: signOutUseCase,
      changePassword: changePasswordUseCase,
    );
  }

  GroupsCubit createGroupsCubit() {
    return GroupsCubit(
      getGroups: getGroupsUseCase,
      addGroup: addGroupUseCase,
      updateGroup: updateGroupUseCase,
      deleteGroup: deleteGroupUseCase,
    );
  }

  GroupStudentsCubit createGroupStudentsCubit(int groupId) {
    return GroupStudentsCubit(
      groupId: groupId,
      getStudentsByGroup: getStudentsByGroupUseCase,
      addStudent: addStudentUseCase,
      updateStudent: updateStudentUseCase,
      deleteStudent: deleteStudentUseCase,
    );
  }

  AttendanceCubit createAttendanceCubit() {
    return AttendanceCubit(
      loadGroupAttendance: loadGroupAttendanceUseCase,
      saveDailyAttendance: saveDailyAttendanceUseCase,
    );
  }

  ReportsCubit createReportsCubit() {
    return ReportsCubit(getReportsSummary: getReportsSummaryUseCase);
  }
}

/// Exposes [AppDependencies] down the widget tree without service-locator globals.
class AppDependenciesScope extends InheritedWidget {
  const AppDependenciesScope({
    super.key,
    required this.dependencies,
    required super.child,
  });

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope =
        context.getInheritedWidgetOfExactType<AppDependenciesScope>();
    assert(scope != null, 'AppDependenciesScope not found in widget tree');
    return scope!.dependencies;
  }

  static AppDependencies? maybeOf(BuildContext context) {
    return context
        .getInheritedWidgetOfExactType<AppDependenciesScope>()
        ?.dependencies;
  }

  @override
  bool updateShouldNotify(AppDependenciesScope oldWidget) {
    return dependencies != oldWidget.dependencies;
  }
}
