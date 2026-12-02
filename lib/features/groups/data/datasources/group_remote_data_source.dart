import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/groups/data/models/group_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class GroupRemoteDataSource {
  Future<List<GroupModel>> getGroups();

  Future<GroupModel> addGroup(String name);

  Future<GroupModel> updateGroup({required int groupId, required String name});

  Future<void> deleteGroup(int groupId);
}

class SupabaseGroupRemoteDataSource implements GroupRemoteDataSource {
  final SupabaseClient _supabase;

  SupabaseGroupRemoteDataSource(this._supabase);

  String _requireTeacherId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  @override
  Future<List<GroupModel>> getGroups() async {
    try {
      final response = await _supabase
          .from('groups')
          .select()
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => GroupModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      throw const ServerFailure('تعذر تحميل المجموعات. حاول مرة أخرى.');
    }
  }

  @override
  Future<GroupModel> addGroup(String name) async {
    try {
      final teacherId = _requireTeacherId();
      final response = await _supabase
          .from('groups')
          .insert({
            'name': name.trim(),
            'teacher_id': teacherId,
          })
          .select()
          .single();

      return GroupModel.fromJson(Map<String, dynamic>.from(response));
    } on Failure {
      rethrow;
    } catch (e) {
      throw const ServerFailure('تعذر إضافة المجموعة. حاول مرة أخرى.');
    }
  }

  @override
  Future<GroupModel> updateGroup({
    required int groupId,
    required String name,
  }) async {
    try {
      final response = await _supabase
          .from('groups')
          .update({'name': name.trim()})
          .eq('id', groupId)
          .select()
          .single();

      return GroupModel.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      throw const ServerFailure('تعذر تعديل اسم المجموعة. حاول مرة أخرى.');
    }
  }

  @override
  Future<void> deleteGroup(int groupId) async {
    try {
      await _supabase.from('groups').delete().eq('id', groupId);
    } catch (e) {
      throw const ServerFailure('تعذر حذف المجموعة. حاول مرة أخرى.');
    }
  }
}
