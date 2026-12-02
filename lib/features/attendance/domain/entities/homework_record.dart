/// Pure domain entity representing a student's homework status for a single date.
class HomeworkRecord {
  final int? id;
  final String? teacherId;
  final int groupId;
  final int studentId;
  final DateTime recordDate;
  final bool isDone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HomeworkRecord({
    this.id,
    this.teacherId,
    required this.groupId,
    required this.studentId,
    required this.recordDate,
    required this.isDone,
    this.createdAt,
    this.updatedAt,
  });
}
