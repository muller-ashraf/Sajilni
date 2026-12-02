import 'package:sajilni/features/students/domain/entities/student.dart';

/// Domain contract for managing students owned by the authenticated teacher.
abstract interface class StudentRepository {
  Future<List<Student>> getAllStudents();

  Future<List<Student>> getStudentsByGroup(int groupId);

  Future<Student> addStudent({
    required String name,
    String? mobile,
    String? location,
    required int groupId,
  });

  Future<Student> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  });

  Future<void> deleteStudent(int studentId);
}
