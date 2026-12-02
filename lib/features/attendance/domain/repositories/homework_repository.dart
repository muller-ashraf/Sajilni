import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';

abstract interface class HomeworkRepository {
  Future<List<HomeworkRecord>> getHomeworkByGroupAndDate({
    required int groupId,
    required DateTime date,
  });

  Future<List<HomeworkRecord>> getHomeworkByStudent(int studentId);

  Future<List<HomeworkRecord>> getAllHomework({int? groupId});

  Future<void> saveGroupHomework({
    required int groupId,
    required DateTime date,
    required Map<int, bool> homeworkByStudent,
  });
}
