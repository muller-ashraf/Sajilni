import 'package:flutter/material.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/app/widgets/app_drawer.dart';
import 'package:sajilni/app/widgets/main_shell_scope.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.title,
    required this.body,
    this.drawerActiveIndex = 0,
    this.teacher,
    this.leading,
    this.actions,
    this.floatingAction,
    this.bottomPadding = 24,
  });

  final String title;
  final Widget body;
  final int drawerActiveIndex;
  final Teacher? teacher;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingAction;
  final double bottomPadding;

  void _handleDrawerTap(BuildContext context, int index) {
    final scope = MainShellScope.maybeOf(context);
    if (scope == null) return;

    switch (index) {
      case 0:
        scope.onSelectTab(AppTab.home);
      case 1:
        scope.onSelectTab(AppTab.groups);
      case 2:
        scope.onSelectTab(AppTab.reports);
      case 3:
        scope.onSelectTab(AppTab.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = MainShellScope.maybeOf(context);
    final effectiveTeacher = teacher ?? scope?.teacher;
    final compact = Responsive.isCompact(context);
    final hPad = Responsive.horizontalPadding(context);
    final maxW = Responsive.contentMaxWidth(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: AppDrawer(
        activeIndex: drawerActiveIndex,
        teacher: effectiveTeacher,
        onItemTap: (index) => _handleDrawerTap(context, index),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            leading ??
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: compact ? 18 : 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: actions,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: floatingAction != null ? 84 : bottomPadding,
              ),
              child: body,
            ),
          ),
          if (floatingAction != null)
            Positioned(
              left: hPad,
              right: hPad,
              bottom: 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxW.isFinite ? maxW : double.infinity,
                  ),
                  child: floatingAction!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
