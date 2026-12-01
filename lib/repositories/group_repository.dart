import 'package:sajilni/model/groups_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for managing groups belonging to the authenticated teacher.
class GroupRepository {
  final SupabaseClient supabaseClient;

  GroupRepository([SupabaseClient? client])
      : supabaseClient = client ?? Supabase.instance.client;

  String _requireTeacherId() {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('يجب تسجيل الدخول أولاً');
    }
    return userId;
  }

  /// Fetches all groups owned by the current teacher, ordered by creation time.
  Future<List<GroupModel>> getGroups() async {
    final response = await supabaseClient
        .from('groups')
        .select()
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => GroupModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Creates a new group for the current teacher and returns the inserted model.
  Future<GroupModel> addGroup(String name) async {
    final teacherId = _requireTeacherId();
    final response = await supabaseClient
        .from('groups')
        .insert({
          'name': name.trim(),
          'teacher_id': teacherId,
        })
        .select()
        .single();

    return GroupModel.fromJson(Map<String, dynamic>.from(response));
  }

  /// Updates an existing group's name.
  Future<GroupModel> updateGroup({
    required int groupId,
    required String name,
  }) async {
    final response = await supabaseClient
        .from('groups')
        .update({'name': name.trim()})
        .eq('id', groupId)
        .select()
        .single();

    return GroupModel.fromJson(Map<String, dynamic>.from(response));
  }

  /// Deletes a group (and cascades to its students, attendance, and homework).
  Future<void> deleteGroup(int groupId) async {
    await supabaseClient.from('groups').delete().eq('id', groupId);
  }
}
