import 'package:flutter/material.dart';
import 'package:sajilni/model/teacher_model.dart';
import 'package:sajilni/theme/app_colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.activeIndex,
    this.teacher,
    this.onItemTap,
  });

  final int activeIndex;
  final TeacherModel? teacher;
  final ValueChanged<int>? onItemTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('الرئيسية', Icons.dashboard_rounded),
      ('المجموعات', Icons.groups_rounded),
      ('التقارير', Icons.bar_chart_rounded),
      ('الملف الشخصي', Icons.person_rounded),
    ];

    final teacherName = (teacher?.fullName.trim().isNotEmpty ?? false)
        ? teacher!.fullName.trim()
        : 'المعلم';
    final teacherEmail = teacher?.email ?? '';
    final initial = teacherName.characters.first;

    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  teacherName,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (teacherEmail.isNotEmpty)
                  Text(
                    teacherEmail,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final (label, icon) = items[index];
                final selected = index == activeIndex;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    tileColor: selected ? AppColors.primary : null,
                    leading: Icon(
                      icon,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      label,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onItemTap?.call(index);
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(color: AppColors.border),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'سجلني | Sajilni • v1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
