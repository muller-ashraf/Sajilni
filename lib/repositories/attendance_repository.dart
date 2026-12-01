import 'package:sajilni/model/attendance_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for storing and querying daily per-student attendance in `public.attendance`.
class AttendanceRepository {
  final SupabaseClient _supabase;

  AttendanceRepository([SupabaseClient? client])
      : _supabase = client ?? Supabase.instance.client;

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  /// Fetches attendance records for [groupId] on [date].
  Future<List<AttendanceModel>> getAttendanceByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    final formattedDate = AttendanceModel.formatDate(date);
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
  }

  /// Fetches all attendance records for a specific student, newest first.
  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId) async {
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
  }

  /// Fetches all attendance records for the current teacher (optionally filtered by [groupId]).
  Future<List<AttendanceModel>> getAllAttendance({int? groupId}) async {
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
  }

  /// Upserts attendance rows for all given students in [groupId] on [date].
  Future<void> saveGroupAttendance({
    required int groupId,
    required DateTime date,
    required Map<int, bool> attendanceByStudent,
  }) async {
    if (attendanceByStudent.isEmpty) return;
    final teacherId = _requireTeacherId();
    final formattedDate = AttendanceModel.formatDate(date);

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
  }
}
