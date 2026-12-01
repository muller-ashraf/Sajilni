import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/core/const_widget/app_error.dart';
import 'package:sajilni/core/const_widget/app_loading.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/cubit/students/group_students_cubit.dart';
import 'package:sajilni/model/student_model.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/glass_card.dart';

class GroupDetailesScreen extends StatelessWidget {
  const GroupDetailesScreen({
    super.key,
    this.studentData = const [],
    required this.groupName,
    required this.groupId,
  });

  final List<StudentModel> studentData;
  final String groupName;
  final int groupId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupStudentsCubit(groupId: groupId)..loadStudents(),
      child: _GroupDetailsView(groupName: groupName),
    );
  }
}

class _GroupDetailsView extends StatelessWidget {
  const _GroupDetailsView({required this.groupName});

  final String groupName;

  Future<void> _showStudentDialog(
    BuildContext context, {
    StudentModel? existing,
  }) async {
    final cubit = context.read<GroupStudentsCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => _StudentFormDialog(cubit: cubit, existing: existing),
    );
  }

  Future<void> _confirmDeleteStudent(
    BuildContext context,
    StudentModel student,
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
              : const <StudentModel>[];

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
                              (student) => StudentInfo(
                                studentData: student,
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

class StudentInfo extends StatelessWidget {
  const StudentInfo({
    super.key,
    required this.studentData,
    this.onEdit,
    this.onDelete,
  });

  final StudentModel studentData;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final compact = Responsive.isCompact(context);
    final avatarSize = compact ? 50.0 : 60.0;

    return GlassCard(
      accentBorder: AppColors.primary,
      accentWidth: 4,
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight, width: 2),
            ),
            child: Icon(
              Icons.person,
              size: compact ? 28 : 34,
              color: AppColors.primaryLight,
            ),
          ),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studentData.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_android_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        (studentData.mobile?.isNotEmpty ?? false)
                            ? studentData.mobile!
                            : 'غير محدد',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        (studentData.location?.isNotEmpty ?? false)
                            ? studentData.location!
                            : 'غير محدد',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert,
                color: AppColors.textSecondary,
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit?.call();
                } else if (value == 'delete') {
                  onDelete?.call();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('تعديل'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('حذف', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StudentFormDialog extends StatefulWidget {
  const _StudentFormDialog({required this.cubit, this.existing});

  final GroupStudentsCubit cubit;
  final StudentModel? existing;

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
