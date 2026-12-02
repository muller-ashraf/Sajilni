import 'package:sajilni/features/attendance/data/datasources/homework_remote_data_source.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';
import 'package:sajilni/features/attendance/domain/repositories/homework_repository.dart';

class HomeworkRepositoryImpl implements HomeworkRepository {
  final HomeworkRemoteDataSource _remoteDataSource;

  const HomeworkRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<HomeworkRecord>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  }) async {
    final models = await _remoteDataSource.getHomeworkByGroupAndDate(
      groupId: groupId,
      date: date,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<HomeworkRecord>> getHomeworkByStudent(int studentId) async {
    final models = await _remoteDataSource.getHomeworkByStudent(studentId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<HomeworkRecord>> getAllHomework({int? groupId}) async {
    final models = await _remoteDataSource.getAllHomework(groupId: groupId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  }) {
    return _remoteDataSource.saveGroupHomework(
      groupId: groupId,
      date: date,
      homeworkByStudent: homeworkByStudent,
    );
  }
}
