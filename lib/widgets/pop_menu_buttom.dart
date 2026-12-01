import 'package:flutter/material.dart';
import 'package:sajilni/model/groups_model.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/glass_card.dart';

class PopMenuButton extends StatelessWidget {
  const PopMenuButton({
    super.key,
    required this.groups,
    required this.onChanged,
    this.selectedGroup,
  });

  final List<GroupModel> groups;
  final GroupModel? selectedGroup;
  final ValueChanged<GroupModel> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<GroupModel>(
      enabled: groups.isNotEmpty,
      onSelected: onChanged,
      color: AppColors.cardSolid,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) {
        return groups.map((group) {
          return PopupMenuItem<GroupModel>(
            value: group,
            height: 48,
            child: Row(
              children: [
                const Icon(
                  Icons.groups_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
      child: GlassCard(
        child: SizedBox(
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text(
                  groups.isEmpty
                      ? 'لا توجد مجموعات مسجلة'
                      : (selectedGroup?.name ?? 'اختار اسم المجموعة'),
                  style: TextStyle(
                    color: selectedGroup == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Icon(Icons.keyboard_arrow_down_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
