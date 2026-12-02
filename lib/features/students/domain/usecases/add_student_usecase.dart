import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class AddStudentUseCase {
  final StudentRepository _repository;

  const AddStudentUseCase(this._repository);

  Future<Student> call({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) {
    return _repository.addStudent(
      name: name,
      mobile: mobile,
      location: location,
      groupId: groupId,
    );
  }
}
