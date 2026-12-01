import 'package:sajilni/model/student_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for managing students belonging to the authenticated teacher.
class StudentRepository {
  final SupabaseClient supabase;

  StudentRepository([SupabaseClient? client])
      : supabase = client ?? Supabase.instance.client;

  String _requireTeacherId() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  /// Fetches all students across all groups owned by the current teacher.
  Future<List<StudentModel>> getAllStudents() async {
    final response = await supabase
        .from('students')
        .select()
        .order('name', ascending: true);

    return (response as List)
        .map((json) => StudentModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Fetches all students in a specific group.
  Future<List<StudentModel>> getStudentsByGroup(int groupId) async {
    final response = await supabase
        .from('students')
        .select()
        .eq('group_id', groupId)
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => StudentModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Adds a new student to a group owned by the current teacher.
  Future<StudentModel> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async {
    final teacherId = _requireTeacherId();
    final trimmedMobile = mobile?.trim();
    final trimmedLocation = location?.trim();

    final response = await supabase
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
  }

  /// Updates an existing student's details.
  Future<StudentModel> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async {
    final trimmedMobile = mobile?.trim();
    final trimmedLocation = location?.trim();

    final response = await supabase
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
  }

  /// Deletes a student by ID.
  Future<void> deleteStudent(int studentId) async {
    await supabase.from('students').delete().eq('id', studentId);
  }
}
