import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/students/data/models/student_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class StudentRemoteDataSource {
  Future<List<StudentModel>> getAllStudents();

  Future<List<StudentModel>> getStudentsByGroup(int groupId);

  Future<StudentModel> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  });

  Future<StudentModel> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  });

  Future<void> deleteStudent(int studentId);
}

class SupabaseStudentRemoteDataSource implements StudentRemoteDataSource {
  final SupabaseClient _supabase;

  SupabaseStudentRemoteDataSource(this._supabase);

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  @override
  Future<List<StudentModel>> getAllStudents() async {
    try {
      final response = await _supabase
          .from('students')
          .select()
          .order('name', ascending: true);

      return (response as List)
          .map((json) => StudentModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل الطلاب. حاول مرة أخرى.');
    }
  }

  @override
  Future<List<StudentModel>> getStudentsByGroup(int groupId) async {
    try {
      final response = await _supabase
          .from('students')
          .select()
          .eq('group_id', groupId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => StudentModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل بيانات الطلاب. حاول مرة أخرى.');
    }
  }

  @override
  Future<StudentModel> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async {
    try {
      final teacherId = _requireTeacherId();
      final trimmedMobile = mobile?.trim();
      final trimmedLocation = location?.trim();

      final response = await _supabase
          .from('students')
          .insert({
            'name': name.trim(),
            'phone': (trimmedMobile == null || trimmedMobile.isEmpty)
                ? null
                : trimmedMobile,
            'location': (trimmedLocation == null || trimmedLocation.isEmpty)
                ? null
                : trimmedLocation,
            'group_id': groupId,
            'teacher_id': teacherId,
          })
          .select()
          .single();

      return StudentModel.fromJson(Map<String, dynamic>.from(response));
    } on Failure {
      rethrow;
    } catch (e) {
      throw const ServerFailure('تعذر إضافة الطالب. حاول مرة أخرى.');
    }
  }

  @override
  Future<StudentModel> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async {
    try {
      final trimmedMobile = mobile?.trim();
      final trimmedLocation = location?.trim();

      final response = await _supabase
          .from('students')
          .update({
            'name': name.trim(),
            'phone': (trimmedMobile == null || trimmedMobile.isEmpty)
                ? null
                : trimmedMobile,
            'location': (trimmedLocation == null || trimmedLocation.isEmpty)
                ? null
                : trimmedLocation,
          })
          .eq('id', studentId)
          .select()
          .single();

      return StudentModel.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      throw const ServerFailure('تعذر تعديل بيانات الطالب. حاول مرة أخرى.');
    }
  }

  @override
  Future<void> deleteStudent(int studentId) async {
    try {
      await _supabase.from('students').delete().eq('id', studentId);
    } catch (e) {
      throw const ServerFailure('تعذر حذف الطالب. حاول مرة أخرى.');
    }
  }
}
