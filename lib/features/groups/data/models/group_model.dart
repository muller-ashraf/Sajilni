import 'package:sajilni/features/groups/domain/entities/group.dart';

/// Data transfer model for `public.groups`.
class GroupModel {
  final int id;
  final String name;
  final String? teacherId;
  final DateTime? createdAt;

  const GroupModel({
    required this.id,
    required this.name,
    this.teacherId,
    this.createdAt,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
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
      if (teacherId != null) 'teacher_id': teacherId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  Group toEntity() {
    return Group(
      id: id,
      name: name,
      teacherId: teacherId,
      createdAt: createdAt,
    );
  }
}
