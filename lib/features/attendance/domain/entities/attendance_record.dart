/// Pure domain entity representing a student's attendance for a single date.
class AttendanceRecord {
  final int? id;
  final String? teacherId;
  final int groupId;
  final int studentId;
  final DateTime recordDate;
  final bool isPresent;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AttendanceRecord({
    this.id,
    this.teacherId,
    required this.groupId,
    required this.studentId,
    required this.recordDate,
    required this.isPresent,
    this.createdAt,
    this.updatedAt,
  });
}
