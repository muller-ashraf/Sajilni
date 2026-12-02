import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/domain/usecases/add_student_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/delete_student_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/get_students_by_group_usecase.dart';
import 'package:sajilni/features/students/domain/usecases/update_student_usecase.dart';

part 'group_students_state.dart';

/// Presentation Cubit managing students for a single group.
class GroupStudentsCubit extends Cubit<GroupStudentsState> {
  final int groupId;
  final GetStudentsByGroupUseCase _getStudentsByGroup;
  final AddStudentUseCase _addStudent;
  final UpdateStudentUseCase _updateStudent;
  final DeleteStudentUseCase _deleteStudent;

  GroupStudentsCubit({
    required this.groupId,
    required GetStudentsByGroupUseCase getStudentsByGroup,
    required AddStudentUseCase addStudent,
    required UpdateStudentUseCase updateStudent,
    required DeleteStudentUseCase deleteStudent,
  })  : _getStudentsByGroup = getStudentsByGroup,
        _addStudent = addStudent,
        _updateStudent = updateStudent,
        _deleteStudent = deleteStudent,
        super(GroupStudentsInitial());

  Future<void> loadStudents() async {
    emit(GroupStudentsLoading());
    try {
      final students = await _getStudentsByGroup(groupId);
      if (!isClosed) {
        emit(GroupStudentsLoaded(students: students));
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          GroupStudentsError(
            _extractMessage(e, 'تعذر تحميل بيانات الطلاب. حاول مرة أخرى.'),
          ),
        );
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
      await _addStudent(
        name: trimmed,
        mobile: mobile,
        location: location,
        groupId: groupId,
      );
      await loadStudents();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر إضافة الطالب. حاول مرة أخرى.');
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
      await _updateStudent(
        studentId: studentId,
        name: trimmed,
        mobile: mobile,
        location: location,
      );
      await loadStudents();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر تعديل بيانات الطالب. حاول مرة أخرى.');
    }
  }

  Future<String?> deleteStudent(int studentId) async {
    try {
      await _deleteStudent(studentId);
      await loadStudents();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر حذف الطالب. حاول مرة أخرى.');
    }
  }

  String _extractMessage(Object error, String fallback) {
    if (error is Failure) return error.message;
    return fallback;
  }
}
