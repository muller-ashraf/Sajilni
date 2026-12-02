import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/groups/domain/usecases/add_group_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/delete_group_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/get_groups_usecase.dart';
import 'package:sajilni/features/groups/domain/usecases/update_group_usecase.dart';

part 'groups_state.dart';

class GroupsCubit extends Cubit<GroupsState> {
  final GetGroupsUseCase _getGroups;
  final AddGroupUseCase _addGroup;
  final UpdateGroupUseCase _updateGroup;
  final DeleteGroupUseCase _deleteGroup;

  GroupsCubit({
    required GetGroupsUseCase getGroups,
    required AddGroupUseCase addGroup,
    required UpdateGroupUseCase updateGroup,
    required DeleteGroupUseCase deleteGroup,
  })  : _getGroups = getGroups,
        _addGroup = addGroup,
        _updateGroup = updateGroup,
        _deleteGroup = deleteGroup,
        super(GroupsInitial());

  Future<void> loadGroups() async {
    emit(GroupsLoading());
    try {
      final groups = await _getGroups();
      if (!isClosed) {
        emit(GroupsLoaded(groups: groups));
      }
    } catch (e) {
      if (!isClosed) {
        emit(GroupsError(_extractMessage(e, 'تعذر تحميل المجموعات. حاول مرة أخرى.')));
      }
    }
  }

  /// Adds a group and refreshes the list. Returns an error message on failure, or `null` on success.
  Future<String?> addGroup(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'يرجى إدخال اسم المجموعة';
    }
    try {
      await _addGroup(trimmed);
      await loadGroups();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر إضافة المجموعة. حاول مرة أخرى.');
    }
  }

  /// Updates a group's name and refreshes the list. Returns an error message on failure, or `null` on success.
  Future<String?> updateGroup({
    required int groupId,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'يرجى إدخال اسم المجموعة';
    }
    try {
      await _updateGroup(groupId: groupId, name: trimmed);
      await loadGroups();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر تعديل اسم المجموعة. حاول مرة أخرى.');
    }
  }

  /// Deletes a group and refreshes the list. Returns an error message on failure, or `null` on success.
  Future<String?> deleteGroup(int groupId) async {
    try {
      await _deleteGroup(groupId);
      await loadGroups();
      return null;
    } catch (e) {
      return _extractMessage(e, 'تعذر حذف المجموعة. حاول مرة أخرى.');
    }
  }

  String _extractMessage(Object error, String fallback) {
    if (error is Failure) return error.message;
    return fallback;
  }
}
