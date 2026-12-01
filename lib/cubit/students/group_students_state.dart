part of 'group_students_cubit.dart';

@immutable
sealed class GroupStudentsState {}

final class GroupStudentsInitial extends GroupStudentsState {}

final class GroupStudentsLoading extends GroupStudentsState {}

final class GroupStudentsLoaded extends GroupStudentsState {
  final List<StudentModel> students;

  GroupStudentsLoaded({required this.students});
}

final class GroupStudentsError extends GroupStudentsState {
  final String message;

  GroupStudentsError(this.message);
}
