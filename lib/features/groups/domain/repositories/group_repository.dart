import 'package:sajilni/features/groups/domain/entities/group.dart';

/// Domain contract for managing the authenticated teacher's groups.
abstract interface class GroupRepository {
  Future<List<Group>> getGroups();

  Future<Group> addGroup(String name);

  Future<Group> updateGroup({
    required int groupId,
    required String name,
  });

  Future<void> deleteGroup(int groupId);
}
