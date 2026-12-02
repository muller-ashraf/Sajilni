import 'package:flutter/material.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.activeIndex,
    this.teacher,
    this.onItemTap,
  });

  final int activeIndex;
  final Teacher? teacher;
  final ValueChanged<int>? onItemTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('الرئيسية', Icons.dashboard_rounded),
      ('المجموعات', Icons.groups_rounded),
      ('التقارير', Icons.bar_chart_rounded),
      ('الملف الشخصي', Icons.person_rounded),
    ];

    final size = Responsive.screenSize(context);
    final drawerWidth = (size.width * 0.78).clamp(248.0, 320.0);
    final shortHeight = size.height < 520;

    final teacherName = (teacher?.fullName.trim().isNotEmpty ?? false)
        ? teacher!.fullName.trim()
        : 'المعلم';
    final teacherEmail = teacher?.email ?? '';
    final initial = teacherName.characters.first;

    return Drawer(
      width: drawerWidth,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  shortHeight ? 16 : 28,
                  20,
                  shortHeight ? 10 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: shortHeight ? 40 : 48,
                      height: shortHeight ? 40 : 48,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.primaryLight,
                        fontSize: shortHeight ? 17 : 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (teacherEmail.isNotEmpty)
                      Text(
                        teacherEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final (label, icon) = items[index];
                  final selected = index == activeIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: ListTile(
                      dense: shortHeight,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Divider(color: AppColors.border),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      '${AppConstants.appName} • ${AppConstants.appVersion}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
