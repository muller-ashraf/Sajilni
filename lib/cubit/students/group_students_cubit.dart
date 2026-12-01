import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/repositories/student_repository.dart';

part 'group_students_state.dart';

/// Manages student CRUD operations for a single group.
class GroupStudentsCubit extends Cubit<GroupStudentsState> {
  final int groupId;
  final StudentRepository _repository;

  GroupStudentsCubit({
    required this.groupId,
    StudentRepository? repository,
  })  : _repository = repository ?? StudentRepository(),
        super(GroupStudentsInitial());

  Future<void> loadStudents() async {
    emit(GroupStudentsLoading());
    try {
      final students = await _repository.getStudentsByGroup(groupId);
      if (!isClosed) {
        emit(GroupStudentsLoaded(students: students));
      }
    } catch (e) {
      if (!isClosed) {
        emit(GroupStudentsError('تعذر تحميل بيانات الطلاب. حاول مرة أخرى.'));
      }
    }
  }

  Future<String?> addStudent({
    required String name,
    String? mobile,
    String? location,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'يرجى إدخال اسم الطالب';
    }
    try {
      await _repository.addStudent(
        name: trimmed,
        mobile: mobile,
        location: location,
        groupId: groupId,
      );
      await loadStudents();
      return null;
    } catch (e) {
      return 'تعذر إضافة الطالب. حاول مرة أخرى.';
    }
  }

  Future<String?> updateStudent({
    required int studentId,
    required String name,
    String? mobile,
    String? location,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'يرجى إدخال اسم الطالب';
    }
    try {
      await _repository.updateStudent(
        studentId: studentId,
        name: trimmed,
        mobile: mobile,
        location: location,
      );
      await loadStudents();
      return null;
    } catch (e) {
      return 'تعذر تعديل بيانات الطالب. حاول مرة أخرى.';
    }
  }

  Future<String?> deleteStudent(int studentId) async {
    try {
      await _repository.deleteStudent(studentId);
      await loadStudents();
      return null;
    } catch (e) {
      return 'تعذر حذف الطالب. حاول مرة أخرى.';
    }
  }
}
