/// Pure domain entity representing a student enrolled in a group.
class Student {
  final int id;
  final String name;
  final String? mobile;
  final String? location;
  final int groupId;
  final String? teacherId;
  final DateTime? createdAt;

  const Student({
    required this.id,
    required this.name,
    this.mobile,
    this.location,
    required this.groupId,
    this.teacherId,
    this.createdAt,
  });
}
