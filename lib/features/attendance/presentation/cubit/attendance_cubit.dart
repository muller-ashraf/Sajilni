import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/attendance/domain/entities/student_attendance_item.dart';
import 'package:sajilni/features/attendance/domain/usecases/load_group_attendance_usecase.dart';
import 'package:sajilni/features/attendance/domain/usecases/save_daily_attendance_usecase.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';

part 'attendance_state.dart';

/// Presentation Cubit managing daily attendance and homework state.
class AttendanceCubit extends Cubit<AttendanceState> {
  final LoadGroupAttendanceUseCase _loadGroupAttendance;
  final SaveDailyAttendanceUseCase _saveDailyAttendance;

  AttendanceCubit({
    required LoadGroupAttendanceUseCase loadGroupAttendance,
    required SaveDailyAttendanceUseCase saveDailyAttendance,
  })  : _loadGroupAttendance = loadGroupAttendance,
        _saveDailyAttendance = saveDailyAttendance,
        super(AttendanceInitial());

  Future<void> loadGroupDate({
    required Group group,
    required DateTime date,
  }) async {
    final currentQuery =
        state is AttendanceLoaded ? (state as AttendanceLoaded).searchQuery : '';
    emit(AttendanceLoading());

    try {
      final items = await _loadGroupAttendance(
        groupId: group.id,
        date: date,
      );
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
        emit(
          AttendanceError(
            _extractMessage(
              e,
              'تعذر تحميل بيانات الحضور والواجبات. حاول مرة أخرى.',
            ),
          ),
        );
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
      await _saveDailyAttendance(
        groupId: current.group.id,
        date: current.date,
        items: current.items,
      );

      if (!isClosed && state is AttendanceLoaded) {
        emit((state as AttendanceLoaded).copyWith(isSaving: false));
      }
      return null;
    } catch (e) {
      if (!isClosed && state is AttendanceLoaded) {
        emit((state as AttendanceLoaded).copyWith(isSaving: false));
      }
      return _extractMessage(
        e,
        'تعذر حفظ سجل اليوم. تحقق من الاتصال وحاول مجدداً.',
      );
    }
  }

  String _extractMessage(Object error, String fallback) {
    if (error is Failure) return error.message;
    return fallback;
  }
}
