import 'package:sajilni/core/utils/date_formatter.dart';
import 'package:sajilni/features/attendance/domain/entities/attendance_record.dart';

/// Data transfer model for `public.attendance`.
class AttendanceModel {
  final int? id;
  final String? teacherId;
  final int groupId;
  final int studentId;
  final DateTime recordDate;
  final bool isPresent;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AttendanceModel({
    this.id,
    this.teacherId,
    required this.groupId,
    required this.studentId,
    required this.recordDate,
    required this.isPresent,
    this.createdAt,
    this.updatedAt,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: (json['id'] as num?)?.toInt(),
      teacherId: json['teacher_id']?.toString(),
      groupId: (json['group_id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      recordDate: DateTime.parse(json['record_date'].toString()),
      isPresent: json['is_present'] as bool? ?? false,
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
      'is_present': isPresent,
    };
  }

  AttendanceRecord toEntity() {
    return AttendanceRecord(
      id: id,
      teacherId: teacherId,
      groupId: groupId,
      studentId: studentId,
      recordDate: recordDate,
      isPresent: isPresent,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
