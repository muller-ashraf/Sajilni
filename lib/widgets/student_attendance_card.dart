import 'package:flutter/material.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/glass_card.dart';
import 'package:sajilni/widgets/toggle_chip.dart';

class StudentAttendanceCard extends StatelessWidget {
  const StudentAttendanceCard({
    super.key,
    required this.student,
    required this.isPresent,
    required this.isHomeworkDone,
    required this.onPresenceChanged,
    required this.onHomeworkChanged,
  });

  final StudentModel student;
  final bool isPresent;
  final bool isHomeworkDone;
  final ValueChanged<bool> onPresenceChanged;
  final ValueChanged<bool> onHomeworkChanged;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.presentBg,
                child: Icon(Icons.person, color: AppColors.primaryLight),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'الحضور',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ToggleChip(
                  label: 'غائب',
                  icon: Icons.block,
                  selected: !isPresent,
                  selectedColor: AppColors.absent,
                  onTap: () => onPresenceChanged(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ToggleChip(
                  label: 'حاضر',
                  icon: Icons.check_circle_outline,
                  selected: isPresent,
                  selectedColor: AppColors.primary,
                  onTap: () => onPresenceChanged(true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'الواجبات',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ToggleChip(
                  label: 'لم يتم',
                  icon: Icons.close,
                  selected: !isHomeworkDone,
                  selectedColor: AppColors.absent,
                  outlined: true,
                  onTap: () => onHomeworkChanged(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ToggleChip(
                  label: 'تم',
                  icon: Icons.check,
                  selected: isHomeworkDone,
                  selectedColor: AppColors.primaryLight,
                  outlined: true,
                  onTap: () => onHomeworkChanged(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
