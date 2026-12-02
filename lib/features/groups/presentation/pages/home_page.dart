import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/app/widgets/screen_scaffold.dart';
import 'package:sajilni/core/constants/app_constants.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/app_error.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/core/widgets/primary_button.dart';
import 'package:sajilni/features/groups/presentation/cubit/groups_cubit.dart';
import 'package:sajilni/features/groups/presentation/widgets/group_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showAddGroupDialog(BuildContext context) async {
    final cubit = context.read<GroupsCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => _AddGroupDialog(cubit: cubit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = Responsive.isCompact(context);
    final hPad = Responsive.horizontalPadding(context);

    return ScreenScaffold(
      title: AppConstants.appName,
      drawerActiveIndex: 0,
      leading: Builder(
        builder: (ctx) => InkWell(
          onTap: () => Scaffold.of(ctx).openDrawer(),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.person,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<GroupsCubit>().loadGroups(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'صباح الخير،',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'أهلاً بك مجدداً',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 22 : 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 16 : 20),
                PrimaryButton(
                  label: 'إضافة مجموعة جديدة',
                  color: AppColors.primary,
                  icon: Icons.add_rounded,
                  onPressed: () => _showAddGroupDialog(context),
                ),
                SizedBox(height: compact ? 20 : 24),
                const Text(
                  'المجموعات المسجلة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                BlocBuilder<GroupsCubit, GroupsState>(
                  builder: (context, state) {
                    if (state is GroupsLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: AppLoading(),
                      );
                    }

                    if (state is GroupsError) {
                      return AppErrorWidget(
                        message: state.message,
                        onRetry: () {
                          context.read<GroupsCubit>().loadGroups();
                        },
                      );
                    }

                    if (state is GroupsLoaded) {
                      final groups = state.groups;

                      if (groups.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'لا توجد مجموعات حتى الآن',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        );
                      }

                      return ResponsiveGrid(
                        spacing: 12,
                        runSpacing: 12,
                        mobileColumns: 1,
                        tabletColumns: 2,
                        largeColumns: 3,
                        children: groups
                            .map((group) => GroupCard(group: group))
                            .toList(),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddGroupDialog extends StatefulWidget {
  const _AddGroupDialog({required this.cubit});

  final GroupsCubit cubit;

  @override
  State<_AddGroupDialog> createState() => _AddGroupDialogState();
}

class _AddGroupDialogState extends State<_AddGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final error = await widget.cubit.addGroup(_controller.text);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorText = error;
      });
      return;
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('إضافة مجموعة جديدة'),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Responsive.dialogMaxWidth(context),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _controller,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'اسم المجموعة'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال اسم المجموعة';
                    }
                    return null;
                  },
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      color: AppColors.absent,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('إضافة'),
        ),
      ],
    );
  }
}
