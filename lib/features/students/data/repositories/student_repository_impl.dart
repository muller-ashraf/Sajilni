import 'package:sajilni/features/students/data/datasources/student_remote_data_source.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/repositories/student_repository.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource _remoteDataSource;

  const StudentRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Student>> getAllStudents() async {
    final models = await _remoteDataSource.getAllStudents();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Student>> getStudentsByGroup(int groupId) async {
    final models = await _remoteDataSource.getStudentsByGroup(groupId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Student> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  }) async {
    final model = await _remoteDataSource.addStudent(
      name: name,
      mobile: mobile,
      location: location,
      groupId: groupId,
    );
    return model.toEntity();
  }

  @override
  Future<Student> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async {
    final model = await _remoteDataSource.updateStudent(
      studentId: studentId,
      name: name,
      mobile: mobile,
      location: location,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteStudent(int studentId) =>
      _remoteDataSource.deleteStudent(studentId);
}
