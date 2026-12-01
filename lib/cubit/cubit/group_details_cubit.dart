import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/repositories/group_repository.dart';

part 'group_details_state.dart';

class GroupDetailsCubit extends Cubit<GroupDetailsState> {
  final GroupRepository _repository;

  GroupDetailsCubit({GroupRepository? repository})
      : _repository = repository ?? GroupRepository(),
        super(GroupDetailsInitial());

  Future<void> getGroupDetails() async {
    emit(GroupDetailsLoading());
    try {
      final value = await _repository.getGroups();
      if (!isClosed) {
        emit(GroupDetailsLoaded(group: value));
      }
    } catch (e) {
      if (!isClosed) {
        emit(GroupDetailsError('تعذر تحميل المجموعات. حاول مرة أخرى.'));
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
      await _repository.addGroup(trimmed);
      await getGroupDetails();
      return null;
    } catch (e) {
      return 'تعذر إضافة المجموعة. حاول مرة أخرى.';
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
      await _repository.updateGroup(groupId: groupId, name: trimmed);
      await getGroupDetails();
      return null;
    } catch (e) {
      return 'تعذر تعديل اسم المجموعة. حاول مرة أخرى.';
    }
  }

  /// Deletes a group and refreshes the list. Returns an error message on failure, or `null` on success.
  Future<String?> deleteGroup(int groupId) async {
    try {
      await _repository.deleteGroup(groupId);
      await getGroupDetails();
      return null;
    } catch (e) {
      return 'تعذر حذف المجموعة. حاول مرة أخرى.';
    }
  }
}
