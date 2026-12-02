import 'package:flutter_test/flutter_test.dart';
import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/data/models/attendance_model.dart';
import 'package:sajilni/features/attendance/data/models/homework_model.dart';
import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';
import 'package:sajilni/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';
import 'package:sajilni/features/attendance/domain/usecases/load_group_attendance_usecase.dart';
import 'package:sajilni/features/attendance/domain/usecases/save_daily_attendance_usecase.dart';
import 'package:sajilni/features/attendance/presentation/cubit/attendance_cubit.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';
import 'package:sajilni/features/reports/domain/usecases/get_reports_summary_usecase.dart';
import 'package:sajilni/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:sajilni/features/students/data/models/student_model.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class _FakeGroupRepo implements GroupRepository {
  @override
  Future<List<Group>> getGroups() async => const [
        Group(id: 1, name: 'المجموعة الأولى', teacherId: 't-1'),
      ];

  @override
  Future<Group> addGroup(String name) async =>
      Group(id: 2, name: name, teacherId: 't-1');

  @override
  Future<void> deleteGroup(int groupId) async {}

  @override
  Future<Group> updateGroup({
    required int groupId,
    required String name,
  }) async =>
      Group(id: groupId, name: name, teacherId: 't-1');
}

class _FakeStudentRepo implements StudentRepository {
  final students = const [
    Student(id: 10, name: 'أحمد علي', groupId: 1, mobile: '0111'),
    Student(id: 11, name: 'مريم طارق', groupId: 1),
  ];

  @override
  Future<List<Student>> getAllStudents() async => students;

  @override
  Future<List<Student>> getStudentsByGroup(int groupId) async =>
      students.where((s) => s.groupId == groupId).toList();

  @override
  Future<Student> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async =>
      Student(id: 12, name: name, groupId: groupId);

  @override
  Future<void> deleteStudent(int studentId) async {}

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
  Map<int, bool> lastSaved = {};

  @override
  Future<List<AttendanceRecord>> getAllAttendance({int? groupId}) async => [
        AttendanceRecord(
          groupId: 1,
          studentId: 10,
          recordDate: DateTime(2026, 11, 20),
          isPresent: true,
        ),
      ];

  @override
  Future<List<AttendanceRecord>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      [
        AttendanceRecord(
          groupId: groupId,
          studentId: 10,
          recordDate: date,
          isPresent: true,
        ),
      ];

  @override
  Future<List<AttendanceRecord>> getAttendanceByStudent(int studentId) async =>
      [];

  @override
  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  }) async {
    lastSaved = Map<int, bool>.from(attendanceByStudent);
  }
}

class _FakeHomeworkRepo implements HomeworkRepository {
  Map<int, bool> lastSaved = {};

  @override
  Future<List<HomeworkRecord>> getAllHomework({int? groupId}) async => [
        HomeworkRecord(
          groupId: 1,
          studentId: 10,
          recordDate: DateTime(2026, 11, 20),
          isDone: false,
        ),
      ];

  @override
  Future<List<HomeworkRecord>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      [
        HomeworkRecord(
          groupId: groupId,
          studentId: 10,
          recordDate: date,
          isDone: true,
        ),
      ];

  @override
  Future<List<HomeworkRecord>> getHomeworkByStudent(int studentId) async => [];

  @override
  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  }) async {
    lastSaved = Map<int, bool>.from(homeworkByStudent);
  }
}

void main() {
  group('Models & DateFormatter', () {
    test('StudentModel.toJson uses phone key matching Supabase schema', () {
      final student = StudentModel.fromJson({
        'id': 1,
        'name': 'علي',
        'phone': '0123456789',
        'location': 'الجيزة',
        'group_id': 5,
        'teacher_id': 'uuid-1',
      });

      final json = student.toJson();
      expect(json['phone'], '0123456789');
      expect(json.containsKey('mobile'), isFalse);
      expect(json['teacher_id'], 'uuid-1');
      expect(student.toEntity().name, 'علي');
    });

    test('DateFormatter & models format YYYY-MM-DD', () {
      final date = DateTime(2026, 3, 5);
      expect(DateFormatter.toIsoDate(date), '2026-03-05');

      final att = AttendanceModel(
        groupId: 1,
        studentId: 2,
        recordDate: date,
        isPresent: true,
      );
      final hw = HomeworkModel(
        groupId: 1,
        studentId: 2,
        recordDate: date,
        isDone: false,
      );

      expect(att.toUpsertJson()['record_date'], '2026-03-05');
      expect(hw.toUpsertJson()['record_date'], '2026-03-05');
    });
  });

  group('AttendanceCubit', () {
    test('loads existing attendance & homework and saves both separately',
        () async {
      final attRepo = _FakeAttendanceRepo();
      final hwRepo = _FakeHomeworkRepo();
      final studentRepo = _FakeStudentRepo();

      final cubit = AttendanceCubit(
        loadGroupAttendance: LoadGroupAttendanceUseCase(
          studentRepository: studentRepo,
          attendanceRepository: attRepo,
          homeworkRepository: hwRepo,
        ),
        saveDailyAttendance: SaveDailyAttendanceUseCase(
          attendanceRepository: attRepo,
          homeworkRepository: hwRepo,
        ),
      );

      const group = Group(id: 1, name: 'المجموعة الأولى');
      final date = DateTime(2026, 11, 20);
      await cubit.loadGroupDate(group: group, date: date);

      final loaded = cubit.state as AttendanceLoaded;
      expect(loaded.items.length, 2);
      expect(loaded.items[0].isPresent, isTrue);
      expect(loaded.items[0].isHomeworkDone, isTrue);
      expect(loaded.items[1].isPresent, isFalse);
      expect(loaded.items[1].isHomeworkDone, isFalse);

      cubit.togglePresence(11, true);
      cubit.toggleHomework(10, false);

      final error = await cubit.saveDailyRecord();
      expect(error, isNull);
      expect(attRepo.lastSaved, {10: true, 11: true});
      expect(hwRepo.lastSaved, {10: false, 11: false});

      await cubit.close();
    });
  });

  group('ReportsCubit', () {
    test('computes averages safely including students with 0 records',
        () async {
      final cubit = ReportsCubit(
        getReportsSummary: GetReportsSummaryUseCase(
          groupRepository: _FakeGroupRepo(),
          studentRepository: _FakeStudentRepo(),
          attendanceRepository: _FakeAttendanceRepo(),
          homeworkRepository: _FakeHomeworkRepo(),
        ),
      );

      await cubit.loadReports();
      final loaded = cubit.state as ReportsLoaded;

      expect(loaded.allReports.length, 2);
      expect(loaded.allReports[0].attendancePercent, 100);
      expect(loaded.allReports[0].homeworkPercent, 0);
      expect(loaded.allReports[1].attendanceRate, 0.0);
      expect(loaded.allReports[1].attendancePercent, 0);

      expect(loaded.averageAttendancePercent, 100);
      expect(loaded.averageHomeworkPercent, 0);

      cubit.setSearchQuery('مريم');
      final searched = cubit.state as ReportsLoaded;
      expect(searched.filteredReports.length, 1);
      expect(searched.filteredReports.first.student.name, 'مريم طارق');

      cubit.resetFilters();
      final reset = cubit.state as ReportsLoaded;
      expect(reset.filteredReports.length, 2);

      await cubit.close();
    });
  });
}
