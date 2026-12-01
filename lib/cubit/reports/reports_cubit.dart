import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/model/attendance_model.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/model/homework_model.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/repositories/attendance_repository.dart';
import 'package:sajilni/repositories/group_repository.dart';
import 'package:sajilni/repositories/homework_repository.dart';
import 'package:sajilni/repositories/student_repository.dart';

part 'reports_state.dart';

/// Aggregates attendance and homework records across the teacher's groups and students.
class ReportsCubit extends Cubit<ReportsState> {
  final GroupRepository _groupRepository;
  final StudentRepository _studentRepository;
  final AttendanceRepository _attendanceRepository;
  final HomeworkRepository _homeworkRepository;

  ReportsCubit({
    GroupRepository? groupRepository,
    StudentRepository? studentRepository,
    AttendanceRepository? attendanceRepository,
    HomeworkRepository? homeworkRepository,
  })  : _groupRepository = groupRepository ?? GroupRepository(),
        _studentRepository = studentRepository ?? StudentRepository(),
        _attendanceRepository = attendanceRepository ?? AttendanceRepository(),
        _homeworkRepository = homeworkRepository ?? HomeworkRepository(),
        super(ReportsInitial());

  Future<void> loadReports() async {
    final prevGroupId =
        state is ReportsLoaded ? (state as ReportsLoaded).selectedGroupId : null;
    final prevSearch =
        state is ReportsLoaded ? (state as ReportsLoaded).searchQuery : '';

    if (state is! ReportsLoaded) {
      emit(ReportsLoading());
    }

    try {
      final results = await Future.wait<dynamic>([
        _groupRepository.getGroups(),
        _studentRepository.getAllStudents(),
        _attendanceRepository.getAllAttendance(),
        _homeworkRepository.getAllHomework(),
      ]);

      final groups = results[0] as List<GroupModel>;
      final students = results[1] as List<StudentModel>;
      final attendanceRecords = results[2] as List<AttendanceModel>;
      final homeworkRecords = results[3] as List<HomeworkModel>;

      final groupNameById = {for (final g in groups) g.id: g.name};

      final attendanceByStudent = <int, List<AttendanceModel>>{};
      for (final record in attendanceRecords) {
        attendanceByStudent
            .putIfAbsent(record.studentId, () => [])
            .add(record);
      }

      final homeworkByStudent = <int, List<HomeworkModel>>{};
      for (final record in homeworkRecords) {
        homeworkByStudent
            .putIfAbsent(record.studentId, () => [])
            .add(record);
      }

      final summaries = students.map((student) {
        final attList = attendanceByStudent[student.id] ?? const [];
        final hwList = homeworkByStudent[student.id] ?? const [];

        final presentCount = attList.where((a) => a.isPresent).length;
        final homeworkDoneCount = hwList.where((h) => h.isDone).length;

        // Merge attendance & homework by normalized calendar date (YYYY-MM-DD)
        final entriesByDate = <String, _MutableDayRecord>{};
        for (final a in attList) {
          final key = AttendanceModel.formatDate(a.recordDate);
          entriesByDate
              .putIfAbsent(key, () => _MutableDayRecord(a.recordDate))
              .isPresent = a.isPresent;
        }
        for (final h in hwList) {
          final key = HomeworkModel.formatDate(h.recordDate);
          entriesByDate
              .putIfAbsent(key, () => _MutableDayRecord(h.recordDate))
              .isHomeworkDone = h.isDone;
        }

        final history = entriesByDate.values
            .map(
              (entry) => StudentHistoryEntry(
                date: entry.date,
                isPresent: entry.isPresent,
                isHomeworkDone: entry.isHomeworkDone,
              ),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        return StudentReportSummary(
          student: student,
          groupName: groupNameById[student.groupId] ?? 'مجموعة غير معروفة',
          presentCount: presentCount,
          attendanceTotal: attList.length,
          homeworkDoneCount: homeworkDoneCount,
          homeworkTotal: hwList.length,
          history: history,
        );
      }).toList();

      final validPrevGroup = prevGroupId != null &&
              groups.any((g) => g.id == prevGroupId)
          ? prevGroupId
          : null;

      if (!isClosed) {
        emit(
          ReportsLoaded(
            groups: groups,
            allReports: summaries,
            selectedGroupId: validPrevGroup,
            searchQuery: prevSearch,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(ReportsError('تعذر تحميل التقارير. حاول مرة أخرى.'));
      }
    }
  }

  void selectGroup(int? groupId) {
    final current = state;
    if (current is! ReportsLoaded) return;
    if (groupId == null) {
      emit(current.copyWith(clearSelectedGroup: true));
    } else {
      emit(current.copyWith(selectedGroupId: groupId));
    }
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! ReportsLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }

  void resetFilters() {
    final current = state;
    if (current is! ReportsLoaded) return;
    emit(current.copyWith(clearSelectedGroup: true, searchQuery: ''));
  }
}

class _MutableDayRecord {
  final DateTime date;
  bool? isPresent;
  bool? isHomeworkDone;

  _MutableDayRecord(this.date);
}
