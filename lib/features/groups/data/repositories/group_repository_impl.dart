import 'package:sajilni/features/groups/data/datasources/group_remote_data_source.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';

class GroupRepositoryImpl implements GroupRepository {
  final GroupRemoteDataSource _remoteDataSource;

  const GroupRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Group>> getGroups() async {
    final models = await _remoteDataSource.getGroups();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Group> addGroup(String name) async {
    final model = await _remoteDataSource.addGroup(name);
    return model.toEntity();
  }

  @override
  Future<Group> updateGroup({
    required int groupId,
    required String name,
  }) async {
    final model = await _remoteDataSource.updateGroup(
      groupId: groupId,
      name: name,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteGroup(int groupId) =>
      _remoteDataSource.deleteGroup(groupId);
}
