import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';

class AddGroupUseCase {
  final GroupRepository _repository;

  const AddGroupUseCase(this._repository);

  Future<Group> call(String name) => _repository.addGroup(name);
}
