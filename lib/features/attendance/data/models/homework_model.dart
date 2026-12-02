import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/domain/entities/homework_record.dart';

/// Data transfer model for `public.homework`.
class HomeworkModel {
  final int? id;
  final String? teacherId;
  final int groupId;
  final int studentId;
  final DateTime recordDate;
  final bool isDone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HomeworkModel({
    this.id,
    this.teacherId,
    required this.groupId,
    required this.studentId,
    required this.recordDate,
    required this.isDone,
    this.createdAt,
    this.updatedAt,
  });

  factory HomeworkModel.fromJson(Map<String, dynamic> json) {
    return HomeworkModel(
      id: (json['id'] as num?)?.toInt(),
      teacherId: json['teacher_id']?.toString(),
      groupId: (json['group_id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      recordDate: DateTime.parse(json['record_date'].toString()),
      isDone: json['is_done'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toUpsertJson({String? overrideTeacherId}) {
    final effectiveTeacherId = overrideTeacherId ?? teacherId;
    return {
      'teacher_id': ?effectiveTeacherId,
      'group_id': groupId,
      'student_id': studentId,
      'record_date': DateFormatter.toIsoDate(recordDate),
      'is_done': isDone,
    };
  }

  HomeworkRecord toEntity() {
    return HomeworkRecord(
      id: id,
      teacherId: teacherId,
      groupId: groupId,
      studentId: studentId,
      recordDate: recordDate,
      isDone: isDone,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
