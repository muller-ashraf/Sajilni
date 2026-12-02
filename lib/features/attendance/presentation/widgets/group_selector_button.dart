import 'package:flutter/material.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/glass_card.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';

class GroupSelectorButton extends StatelessWidget {
  const GroupSelectorButton({
    super.key,
    required this.groups,
    required this.onChanged,
    this.selectedGroup,
  });

  final List<Group> groups;
  final Group? selectedGroup;
  final ValueChanged<Group> onChanged;

  @override
  Widget build(BuildContext context) {
    final compact = Responsive.isCompact(context);

    return PopupMenuButton<Group>(
      enabled: groups.isNotEmpty,
      onSelected: onChanged,
      color: AppColors.cardSolid,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) {
        return groups.map((group) {
          return PopupMenuItem<Group>(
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
                Expanded(
                  child: Text(
                    group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
      child: GlassCard(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 10 : 12,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Row(
            children: [
              const SizedBox(width: 24),
              Expanded(
                child: Text(
                  groups.isEmpty
                      ? 'لا توجد مجموعات مسجلة'
                      : (selectedGroup?.name ?? 'اختار اسم المجموعة'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selectedGroup == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontSize: compact ? 14 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
