import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/repositories/group_repository.dart';

class GetGroupsUseCase {
  final GroupRepository _repository;

  const GetGroupsUseCase(this._repository);

  Future<List<Group>> call() => _repository.getGroups();
}
