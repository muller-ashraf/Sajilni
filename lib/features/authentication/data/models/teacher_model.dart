import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

/// Data transfer model for `public.teachers`.
class TeacherModel {
  final String id;
  final String fullName;
  final String email;
  final DateTime? createdAt;

  const TeacherModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.createdAt,
  });

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    return TeacherModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? 'معلم',
      email: json['email']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
    };
  }

  Teacher toEntity() {
    return Teacher(
      id: id,
      fullName: fullName,
      email: email,
      createdAt: createdAt,
    );
  }
}
