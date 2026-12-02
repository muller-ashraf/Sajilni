import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class GetStudentsByGroupUseCase {
  final StudentRepository _repository;

  const GetStudentsByGroupUseCase(this._repository);

  Future<List<Student>> call(int groupId) =>
      _repository.getStudentsByGroup(groupId);
}
