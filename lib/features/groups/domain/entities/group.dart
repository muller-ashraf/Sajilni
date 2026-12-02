/// Pure domain entity representing a student group.
class Group {
  final int id;
  final String name;
  final String? teacherId;
  final DateTime? createdAt;

  const Group({
    required this.id,
    required this.name,
    this.teacherId,
    this.createdAt,
  });
}
