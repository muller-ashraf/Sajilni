part of 'attendance_cubit.dart';

@immutable
class StudentAttendanceItem {
  final StudentModel student;
  final bool isPresent;
  final bool isHomeworkDone;

  const StudentAttendanceItem({
    required this.student,
    this.isPresent = false,
    this.isHomeworkDone = false,
  });

  StudentAttendanceItem copyWith({
    bool? isPresent,
    bool? isHomeworkDone,
  }) {
    return StudentAttendanceItem(
      student: student,
      isPresent: isPresent ?? this.isPresent,
      isHomeworkDone: isHomeworkDone ?? this.isHomeworkDone,
    );
  }
}

@immutable
sealed class AttendanceState {}

final class AttendanceInitial extends AttendanceState {}

final class AttendanceLoading extends AttendanceState {}

final class AttendanceLoaded extends AttendanceState {
  final GroupModel group;
  final DateTime date;
  final List<StudentAttendanceItem> items;
  final String searchQuery;
  final bool isSaving;

  AttendanceLoaded({
    required this.group,
    required this.date,
    required this.items,
    this.searchQuery = '',
    this.isSaving = false,
  });

  List<StudentAttendanceItem> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where((item) => item.student.name.toLowerCase().contains(q))
        .toList();
  }

  AttendanceLoaded copyWith({
    List<StudentAttendanceItem>? items,
    String? searchQuery,
    bool? isSaving,
  }) {
    return AttendanceLoaded(
      group: group,
      date: date,
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

final class AttendanceError extends AttendanceState {
  final String message;

  AttendanceError(this.message);
}
