/// Pure domain entity representing an authenticated teacher.
class Teacher {
  final String id;
  final String fullName;
  final String email;
  final DateTime? createdAt;

  const Teacher({
    required this.id,
    required this.fullName,
    required this.email,
    this.createdAt,
  });
}
