import 'package:sajilni/features/students/domain/entities/student.dart';

/// Data transfer model for `public.students`.
class StudentModel {
  final int id;
  final String name;
  final String? mobile;
  final String? location;
  final int groupId;
  final String? teacherId;
  final DateTime? createdAt;

  const StudentModel({
    required this.id,
    required this.name,
    this.mobile,
    this.location,
    required this.groupId,
    this.teacherId,
    this.createdAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      mobile: json['phone']?.toString(),
      location: json['location']?.toString(),
      groupId: (json['group_id'] as num).toInt(),
      teacherId: json['teacher_id']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': mobile,
      'location': location,
      'group_id': groupId,
      if (teacherId != null) 'teacher_id': teacherId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  Student toEntity() {
    return Student(
      id: id,
      name: name,
      mobile: mobile,
      location: location,
      groupId: groupId,
      teacherId: teacherId,
      createdAt: createdAt,
    );
  }
}
