import 'package:flutter/widgets.dart';
import 'package:sajilni/app/widgets/app_bottom_nav.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

/// Provides tab-switching and teacher context to screens inside `MainShell`.
class MainShellScope extends InheritedWidget {
  const MainShellScope({
    super.key,
    required this.teacher,
    required this.onSelectTab,
    required super.child,
  });

  final Teacher? teacher;
  final ValueChanged<AppTab> onSelectTab;

  static MainShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellScope>();
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) {
    return teacher?.id != oldWidget.teacher?.id;
  }
}
