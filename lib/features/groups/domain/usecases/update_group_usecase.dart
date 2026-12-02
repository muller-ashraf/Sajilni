import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';

class UpdateGroupUseCase {
  final GroupRepository _repository;

  const UpdateGroupUseCase(this._repository);

  Future<Group> call({required int groupId, required String name}) {
    return _repository.updateGroup(groupId: groupId, name: name);
  }
}
