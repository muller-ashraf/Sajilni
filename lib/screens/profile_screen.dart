import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sajilni/cubit/auth/auth_cubit.dart';
import 'package:sajilni/model/teacher_model.dart';
import 'package:sajilni/screens/main_shell.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/widgets/glass_card.dart';
import 'package:sajilni/widgets/primary_buttom.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.teacher});

  final TeacherModel? teacher;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _signingOut = false;

  Future<void> _handleSignOut() async {
    setState(() => _signingOut = true);
    await context.read<AuthCubit>().signOut();
    if (mounted) {
      setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.teacher?.fullName.trim().isNotEmpty == true
        ? widget.teacher!.fullName.trim()
        : 'المعلم';
    final email = widget.teacher?.email ?? '';
    final initial = name.characters.first;

    return ScreenScaffold(
      title: 'الملف الشخصي',
      drawerActiveIndex: 3,
      teacher: widget.teacher,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    email,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 24),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.primaryLight,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'حساب معلم محمي — بياناتك معزولة وخاصة بك فقط',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (_signingOut)
                  const CircularProgressIndicator(color: AppColors.primary)
                else
                  PrimaryButton(
                    label: 'تسجيل الخروج',
                    icon: Icons.logout_rounded,
                    color: AppColors.absent,
                    onPressed: _handleSignOut,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
