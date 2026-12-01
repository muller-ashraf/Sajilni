import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/core/const_widget/app_error.dart';
import 'package:sajilni/core/const_widget/app_loading.dart';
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
        content: Text('هل أنت متأكد من حذف الطالب "${student.name}"؟'),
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xCC0E1511),
        title: const Text(
          'تفاصيل المجموعة',
          style: TextStyle(
            color: AppColors.primaryLight,
            fontSize: 18,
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
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              children: [
                Column(
                  children: [
                    Text(
                      groupName,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'العدد : ${students.length}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (students.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        'لا يوجد طلاب في هذه المجموعة',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  ...students.map(
                    (student) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StudentInfo(
                        studentData: student,
                        onEdit: () =>
                            _showStudentDialog(context, existing: student),
                        onDelete: () =>
                            _confirmDeleteStudent(context, student),
                      ),
                    ),
                  ),
              ],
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
    return GlassCard(
      accentBorder: AppColors.primary,
      accentWidth: 4,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight, width: 2),
            ),
            child: const Icon(
              Icons.person,
              size: 34,
              color: AppColors.primaryLight,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studentData.name,
                  style: const TextStyle(
                    fontSize: 18,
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
                    Text(
                      (studentData.mobile?.isNotEmpty ?? false)
                          ? studentData.mobile!
                          : 'غير محدد',
                      style: const TextStyle(color: AppColors.textSecondary),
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
                    Text(
                      (studentData.location?.isNotEmpty ?? false)
                          ? studentData.location!
                          : 'غير محدد',
                      style: const TextStyle(color: AppColors.textSecondary),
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
      content: SingleChildScrollView(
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
                  style: const TextStyle(color: AppColors.absent, fontSize: 13),
                ),
              ],
            ],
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
