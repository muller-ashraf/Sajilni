import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/model/attendance_model.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/model/homework_model.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/repositories/attendance_repository.dart';
import 'package:sajilni/repositories/homework_repository.dart';
import 'package:sajilni/repositories/student_repository.dart';

part 'attendance_state.dart';

/// Manages daily per-student attendance and homework state for a selected group and date.
class AttendanceCubit extends Cubit<AttendanceState> {
  final StudentRepository _studentRepository;
  final AttendanceRepository _attendanceRepository;
  final HomeworkRepository _homeworkRepository;

  AttendanceCubit({
    StudentRepository? studentRepository,
    AttendanceRepository? attendanceRepository,
    HomeworkRepository? homeworkRepository,
  })  : _studentRepository = studentRepository ?? StudentRepository(),
        _attendanceRepository = attendanceRepository ?? AttendanceRepository(),
        _homeworkRepository = homeworkRepository ?? HomeworkRepository(),
        super(AttendanceInitial());

  Future<void> loadGroupDate({
    required GroupModel group,
    required DateTime date,
  }) async {
    final currentQuery =
        state is AttendanceLoaded ? (state as AttendanceLoaded).searchQuery : '';
    emit(AttendanceLoading());

    try {
      final results = await Future.wait<dynamic>([
        _studentRepository.getStudentsByGroup(group.id),
        _attendanceRepository.getAttendanceByGroupAndDate(
          groupId: group.id,
          date: date,
        ),
        _homeworkRepository.getHomeworkByGroupAndDate(
          groupId: group.id,
          date: date,
        ),
      ]);

      final students = results[0] as List<StudentModel>;
      final attendanceList = results[1] as List<AttendanceModel>;
      final homeworkList = results[2] as List<HomeworkModel>;

      final attendanceMap = {
        for (final record in attendanceList) record.studentId: record.isPresent,
      };
      final homeworkMap = {
        for (final record in homeworkList) record.studentId: record.isDone,
      };

      final items = students
          .map(
            (student) => StudentAttendanceItem(
              student: student,
              isPresent: attendanceMap[student.id] ?? false,
              isHomeworkDone: homeworkMap[student.id] ?? false,
            ),
          )
          .toList();

      if (!isClosed) {
        emit(
          AttendanceLoaded(
            group: group,
            date: date,
            items: items,
            searchQuery: currentQuery,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(AttendanceError('تعذر تحميل بيانات الحضور والواجبات. حاول مرة أخرى.'));
      }
    }
  }

  void togglePresence(int studentId, bool isPresent) {
    final current = state;
    if (current is! AttendanceLoaded || current.isSaving) return;

    final updated = current.items.map((item) {
      if (item.student.id == studentId) {
        return item.copyWith(isPresent: isPresent);
      }
      return item;
    }).toList();

    emit(current.copyWith(items: updated));
  }

  void toggleHomework(int studentId, bool isDone) {
    final current = state;
    if (current is! AttendanceLoaded || current.isSaving) return;

    final updated = current.items.map((item) {
      if (item.student.id == studentId) {
        return item.copyWith(isHomeworkDone: isDone);
      }
      return item;
    }).toList();

    emit(current.copyWith(items: updated));
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! AttendanceLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }

  /// Saves both attendance and homework records separately in Supabase.
  /// Returns an error message on failure, or `null` on success.
  Future<String?> saveDailyRecord() async {
    final current = state;
    if (current is! AttendanceLoaded) {
      return 'اختر المجموعة أولاً قبل الحفظ';
    }
    if (current.items.isEmpty) {
      return 'لا يوجد طلاب في هذه المجموعة لحفظ سجلهم';
    }
    if (current.isSaving) return null;

    emit(current.copyWith(isSaving: true));
    try {
      final attendanceMap = {
        for (final item in current.items) item.student.id: item.isPresent,
      };
      final homeworkMap = {
        for (final item in current.items) item.student.id: item.isHomeworkDone,
      };

      await Future.wait([
        _attendanceRepository.saveGroupAttendance(
          groupId: current.group.id,
          date: current.date,
          attendanceByStudent: attendanceMap,
        ),
        _homeworkRepository.saveGroupHomework(
          groupId: current.group.id,
          date: current.date,
          homeworkByStudent: homeworkMap,
        ),
      ]);

      if (!isClosed && state is AttendanceLoaded) {
        emit((state as AttendanceLoaded).copyWith(isSaving: false));
      }
      return null;
    } catch (e) {
      if (!isClosed && state is AttendanceLoaded) {
        emit((state as AttendanceLoaded).copyWith(isSaving: false));
      }
      return 'تعذر حفظ سجل اليوم. تحقق من الاتصال وحاول مجدداً.';
    }
  }
}
