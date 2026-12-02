import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';

class DeleteGroupUseCase {
  final GroupRepository _repository;

  const DeleteGroupUseCase(this._repository);

  Future<void> call(int groupId) => _repository.deleteGroup(groupId);
}
