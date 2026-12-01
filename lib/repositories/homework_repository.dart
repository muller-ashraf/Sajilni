import 'package:sajilni/model/homework_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for storing and querying daily per-student homework in `public.homework`.
class HomeworkRepository {
  final SupabaseClient _supabase;

  HomeworkRepository([SupabaseClient? client])
      : _supabase = client ?? Supabase.instance.client;

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  /// Fetches homework records for [groupId] on [date].
  Future<List<HomeworkModel>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    final formattedDate = HomeworkModel.formatDate(date);
    final response = await _supabase
        .from('homework')
        .select()
        .eq('group_id', groupId)
        .eq('record_date', formattedDate);

    return (response as List)
        .map((json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Fetches all homework records for a specific student, newest first.
  Future<List<HomeworkModel>> getHomeworkByStudent(int studentId) async {
    final response = await _supabase
        .from('homework')
        .select()
        .eq('student_id', studentId)
        .order('record_date', ascending: false);

    return (response as List)
        .map((json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Fetches all homework records for the current teacher (optionally filtered by [groupId]).
  Future<List<HomeworkModel>> getAllHomework({int? groupId}) async {
    var query = _supabase.from('homework').select();
    if (groupId != null) {
      query = query.eq('group_id', groupId);
    }
    final response = await query.order('record_date', ascending: false);

    return (response as List)
        .map((json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Upserts homework rows for all given students in [groupId] on [date].
  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  }) async {
    if (homeworkByStudent.isEmpty) return;
    final teacherId = _requireTeacherId();
    final formattedDate = HomeworkModel.formatDate(date);

    final payload = homeworkByStudent.entries
        .map(
          (entry) => {
            'teacher_id': teacherId,
            'group_id': groupId,
            'student_id': entry.key,
            'record_date': formattedDate,
            'is_done': entry.value,
          },
        )
        .toList();

    await _supabase
        .from('homework')
        .upsert(payload, onConflict: 'student_id,record_date');
  }
}
