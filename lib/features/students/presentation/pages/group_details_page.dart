import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/app_error.dart';
import 'package:sajilni/core/widgets/app_loading.dart';
import 'package:sajilni/features/students/domain/entities/student.dart';
import 'package:sajilni/features/students/presentation/cubit/group_students_cubit.dart';
import 'package:sajilni/features/students/presentation/widgets/student_info_card.dart';

class GroupDetailsPage extends StatelessWidget {
  const GroupDetailsPage({
    super.key,
    required this.groupName,
    required this.groupId,
    this.cubitOverride,
  });

  final String groupName;
  final int groupId;
  final GroupStudentsCubit? cubitOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GroupStudentsCubit>(
      create: (ctx) =>
          cubitOverride ??
          (AppDependenciesScope.of(ctx).createGroupStudentsCubit(groupId)
            ..loadStudents()),
      child: _GroupDetailsView(groupName: groupName),
    );
  }
}

class _GroupDetailsView extends StatelessWidget {
  const _GroupDetailsView({required this.groupName});

  final String groupName;

  Future<void> _showStudentDialog(
    BuildContext context, {
    Student? existing,
  }) async {
    final cubit = context.read<GroupStudentsCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => _StudentFormDialog(cubit: cubit, existing: existing),
    );
  }

  Future<void> _confirmDeleteStudent(
    BuildContext context,
    Student student,
  ) async {
    final cubit = context.read<GroupStudentsCubit>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف الطالب'),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.dialogMaxWidth(ctx),
          ),
          child: SingleChildScrollView(
            child: Text('هل أنت متأكد من حذف الطالب "${student.name}"؟'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.absent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final error = await cubit.deleteStudent(student.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.absent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = Responsive.isCompact(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        title: Text(
          'تفاصيل المجموعة',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.primaryLight,
            fontSize: compact ? 16 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryDark,
        onPressed: () => _showStudentDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<GroupStudentsCubit, GroupStudentsState>(
        builder: (context, state) {
          if (state is GroupStudentsLoading || state is GroupStudentsInitial) {
            return const AppLoading();
          }

          if (state is GroupStudentsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<GroupStudentsCubit>().loadStudents(),
            );
          }

          final students = state is GroupStudentsLoaded
              ? state.students
              : const <Student>[];

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<GroupStudentsCubit>().loadStudents(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 88),
              child: ResponsiveContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      groupName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: compact ? 22 : 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'العدد : ${students.length}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: compact ? 16 : 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (students.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Text(
                            'لا يوجد طلاب في هذه المجموعة',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    else
                      ResponsiveGrid(
                        spacing: 12,
                        runSpacing: 12,
                        mobileColumns: 1,
                        tabletColumns: 2,
                        largeColumns: 3,
                        children: students
                            .map(
                              (student) => StudentInfoCard(
                                student: student,
                                onEdit: () => _showStudentDialog(
                                  context,
                                  existing: student,
                                ),
                                onDelete: () =>
                                    _confirmDeleteStudent(context, student),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StudentFormDialog extends StatefulWidget {
  const _StudentFormDialog({required this.cubit, this.existing});

  final GroupStudentsCubit cubit;
  final Student? existing;

  @override
  State<_StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<_StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _locationController;
  bool _isSaving = false;
  String? _errorText;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _mobileController = TextEditingController(
      text: widget.existing?.mobile ?? '',
    );
    _locationController = TextEditingController(
      text: widget.existing?.location ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final String? error;
    if (_isEdit) {
      error = await widget.cubit.updateStudent(
        studentId: widget.existing!.id,
        name: _nameController.text,
        mobile: _mobileController.text,
        location: _locationController.text,
      );
    } else {
      error = await widget.cubit.addStudent(
        name: _nameController.text,
        mobile: _mobileController.text,
        location: _locationController.text,
      );
    }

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
      title: Text(_isEdit ? 'تعديل بيانات الطالب' : 'إضافة طالب'),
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
                  controller: _nameController,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'اسم الطالب'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال اسم الطالب';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(hintText: 'المكان'),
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
              : Text(_isEdit ? 'حفظ' : 'إضافة'),
        ),
      ],
    );
  }
}
