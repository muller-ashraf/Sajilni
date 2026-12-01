part of 'group_details_cubit.dart';

@immutable
sealed class GroupDetailsState {}

final class GroupDetailsInitial extends GroupDetailsState {}
final class GroupDetailsLoaded extends GroupDetailsState {
  final List<GroupModel> group;
  GroupDetailsLoaded({required this.group});
}
final class GroupDetailsError extends GroupDetailsState {
  final String message;
  GroupDetailsError(this.message);
}
final class GroupDetailsLoading extends GroupDetailsState {}