import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class DeleteStudentUseCase {
  final StudentRepository _repository;

  const DeleteStudentUseCase(this._repository);

  Future<void> call(int studentId) => _repository.deleteStudent(studentId);
}
