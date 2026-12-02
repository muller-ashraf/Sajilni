part of 'groups_cubit.dart';

@immutable
sealed class GroupsState {}

final class GroupsInitial extends GroupsState {}

final class GroupsLoading extends GroupsState {}

final class GroupsLoaded extends GroupsState {
  final List<Group> groups;

  GroupsLoaded({required this.groups});
}

final class GroupsError extends GroupsState {
  final String message;

  GroupsError(this.message);
}
