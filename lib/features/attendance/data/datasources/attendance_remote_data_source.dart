import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/data/models/attendance_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  });

  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId);

  Future<List<AttendanceModel>> getAllAttendance({int? groupId});

  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  });
}

class SupabaseAttendanceRemoteDataSource implements AttendanceRemoteDataSource {
  final SupabaseClient _supabase;

  SupabaseAttendanceRemoteDataSource(this._supabase);

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  @override
  Future<List<AttendanceModel>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    try {
      final formattedDate = DateFormatter.toIsoDate(date);
      final response = await _supabase
          .from('attendance')
          .select()
          .eq('group_id', groupId)
          .eq('record_date', formattedDate);

      return (response as List)
          .map(
            (json) => AttendanceModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجلات الحضور. حاول مرة أخرى.');
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId) async {
    try {
      final response = await _supabase
          .from('attendance')
          .select()
          .eq('student_id', studentId)
          .order('record_date', ascending: false);

      return (response as List)
          .map(
            (json) => AttendanceModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجل حضور الطالب.');
    }
  }

  @override
  Future<List<AttendanceModel>> getAllAttendance({int? groupId}) async {
    try {
      var query = _supabase.from('attendance').select();
      if (groupId != null) {
        query = query.eq('group_id', groupId);
      }
      final response = await query.order('record_date', ascending: false);

      return (response as List)
          .map(
            (json) => AttendanceModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجلات الحضور.');
    }
  }

  @override
  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  }) async {
    if (attendanceByStudent.isEmpty) return;
    try {
      final teacherId = _requireTeacherId();
      final formattedDate = DateFormatter.toIsoDate(date);

      final payload = attendanceByStudent.entries
          .map(
            (entry) => {
              'teacher_id': teacherId,
              'group_id': groupId,
              'student_id': entry.key,
              'record_date': formattedDate,
              'is_present': entry.value,
            },
          )
          .toList();

      await _supabase
          .from('attendance')
          .upsert(payload, onConflict: 'student_id,record_date');
    } on Failure {
      rethrow;
    } catch (e) {
      throw const ServerFailure('تعذر حفظ سجل الحضور.');
    }
  }
}
