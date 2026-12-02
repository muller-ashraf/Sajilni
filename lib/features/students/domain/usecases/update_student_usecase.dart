import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class UpdateStudentUseCase {
  final StudentRepository _repository;

  const UpdateStudentUseCase(this._repository);

  Future<Student> call({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) {
    return _repository.updateStudent(
      studentId: studentId,
      name: name,
      mobile: mobile,
      location: location,
    );
  }
}
