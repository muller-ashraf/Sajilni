import 'package:flutter_test/flutter_test.dart';
import 'package:sajilni/cubit/attendance/attendance_cubit.dart';
import 'package:sajilni/cubit/reports/reports_cubit.dart';
import 'package:sajilni/model/attendance_model.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/model/homework_model.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/repositories/attendance_repository.dart';
import 'package:sajilni/repositories/group_repository.dart';
import 'package:sajilni/repositories/homework_repository.dart';
import 'package:sajilni/repositories/student_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeGroupRepo implements GroupRepository {
  @override
  SupabaseClient get supabaseClient => throw UnimplementedError();

  @override
  Future<List<GroupModel>> getGroups() async => [
        GroupModel(id: 1, name: 'المجموعة الأولى', teacherId: 't-1'),
      ];

  @override
  Future<GroupModel> addGroup(String name) async =>
      GroupModel(id: 2, name: name, teacherId: 't-1');

  @override
  Future<void> deleteGroup(int groupId) async {}

  @override
  Future<GroupModel> updateGroup({
    required int groupId,
    required String name,
  }) async =>
      GroupModel(id: groupId, name: name, teacherId: 't-1');
}

class _FakeStudentRepo implements StudentRepository {
  @override
  SupabaseClient get supabase => throw UnimplementedError();

  final students = [
    StudentModel(id: 10, name: 'أحمد علي', groupId: 1, mobile: '0111'),
    StudentModel(id: 11, name: 'مريم طارق', groupId: 1),
  ];

  @override
  Future<List<StudentModel>> getAllStudents() async => students;

  @override
  Future<List<StudentModel>> getStudentsByGroup(int groupId) async =>
      students.where((s) => s.groupId == groupId).toList();

  @override
  Future<StudentModel> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async =>
      StudentModel(id: 12, name: name, groupId: groupId);

  @override
  Future<void> deleteStudent(int studentId) async {}

  @override
  Future<StudentModel> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async =>
      StudentModel(id: studentId, name: name, groupId: 1);
}

class _FakeAttendanceRepo implements AttendanceRepository {
  Map<int, bool> lastSaved = {};

  @override
  Future<List<AttendanceModel>> getAllAttendance({int? groupId}) async => [
        AttendanceModel(
          groupId: 1,
          studentId: 10,
          recordDate: DateTime(2026, 11, 20),
          isPresent: true,
        ),
      ];

  @override
  Future<List<AttendanceModel>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      [
        AttendanceModel(
          groupId: groupId,
          studentId: 10,
          recordDate: date,
          isPresent: true,
        ),
      ];

  @override
  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId) async =>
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
  Future<List<HomeworkModel>> getAllHomework({int? groupId}) async => [
        HomeworkModel(
          groupId: 1,
          studentId: 10,
          recordDate: DateTime(2026, 11, 20),
          isDone: false,
        ),
      ];

  @override
  Future<List<HomeworkModel>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async =>
      [
        HomeworkModel(
          groupId: groupId,
          studentId: 10,
          recordDate: date,
          isDone: true,
        ),
      ];

  @override
  Future<List<HomeworkModel>> getHomeworkByStudent(int studentId) async => [];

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
  group('Models serialization', () {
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
    });

    test('AttendanceModel & HomeworkModel formatDate pads YYYY-MM-DD', () {
      final date = DateTime(2026, 3, 5);
      expect(AttendanceModel.formatDate(date), '2026-03-05');
      expect(HomeworkModel.formatDate(date), '2026-03-05');
    });
  });

  group('AttendanceCubit', () {
    test('loads existing attendance & homework and saves both separately',
        () async {
      final attRepo = _FakeAttendanceRepo();
      final hwRepo = _FakeHomeworkRepo();
      final cubit = AttendanceCubit(
        studentRepository: _FakeStudentRepo(),
        attendanceRepository: attRepo,
        homeworkRepository: hwRepo,
      );

      final group = GroupModel(id: 1, name: 'المجموعة الأولى');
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
        groupRepository: _FakeGroupRepo(),
        studentRepository: _FakeStudentRepo(),
        attendanceRepository: _FakeAttendanceRepo(),
        homeworkRepository: _FakeHomeworkRepo(),
      );

      await cubit.loadReports();
      final loaded = cubit.state as ReportsLoaded;

      expect(loaded.allReports.length, 2);
      // Student 10: 1/1 attendance, 0/1 homework
      expect(loaded.allReports[0].attendancePercent, 100);
      expect(loaded.allReports[0].homeworkPercent, 0);
      // Student 11: 0/0 -> safe 0% without NaN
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
