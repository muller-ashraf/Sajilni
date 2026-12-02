import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/data/models/homework_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class HomeworkRemoteDataSource {
  Future<List<HomeworkModel>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  });

  Future<List<HomeworkModel>> getHomeworkByStudent(int studentId);

  Future<List<HomeworkModel>> getAllHomework({int? groupId});

  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  });
}

class SupabaseHomeworkRemoteDataSource implements HomeworkRemoteDataSource {
  final SupabaseClient _supabase;

  SupabaseHomeworkRemoteDataSource(this._supabase);

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  @override
  Future<List<HomeworkModel>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    try {
      final formattedDate = DateFormatter.toIsoDate(date);
      final response = await _supabase
          .from('homework')
          .select()
          .eq('group_id', groupId)
          .eq('record_date', formattedDate);

      return (response as List)
          .map(
            (json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجلات الواجبات. حاول مرة أخرى.');
    }
  }

  @override
  Future<List<HomeworkModel>> getHomeworkByStudent(int studentId) async {
    try {
      final response = await _supabase
          .from('homework')
          .select()
          .eq('student_id', studentId)
          .order('record_date', ascending: false);

      return (response as List)
          .map(
            (json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجل واجبات الطالب.');
    }
  }

  @override
  Future<List<HomeworkModel>> getAllHomework({int? groupId}) async {
    try {
      var query = _supabase.from('homework').select();
      if (groupId != null) {
        query = query.eq('group_id', groupId);
      }
      final response = await query.order('record_date', ascending: false);

      return (response as List)
          .map(
            (json) => HomeworkModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل سجلات الواجبات.');
    }
  }

  @override
  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  }) async {
    if (homeworkByStudent.isEmpty) return;
    try {
      final teacherId = _requireTeacherId();
      final formattedDate = DateFormatter.toIsoDate(date);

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
    } on Failure {
      rethrow;
    } catch (e) {
      throw const ServerFailure('تعذر حفظ سجل الواجبات.');
    }
  }
}
