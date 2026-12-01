import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sajilni/core/const_widget/app_loading.dart';
import 'package:sajilni/cubit/auth/auth_cubit.dart';
import 'package:sajilni/screens/auth/login_screen.dart';
import 'package:sajilni/screens/main_shell.dart';
import 'package:sajilni/theme/app_colors.dart';
import 'package:sajilni/theme/app_theme.dart';
import 'package:sajilni/widgets/glass_card.dart';
import 'package:sajilni/widgets/primary_buttom.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://nicjaaqvvhkrbeckyldl.supabase.co',
    publishableKey: 'sb_publishable_q1FVXKdtd5Eol7og-8aaSQ_eItpXX2N',
  );
  runApp(const SajilniApp());
}

class SajilniApp extends StatelessWidget {
  const SajilniApp({super.key, this.authCubit, this.homeOverride});

  final AuthCubit? authCubit;
  final Widget? homeOverride;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سجلني | Sajilni',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.dark(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: homeOverride ??
          BlocProvider<AuthCubit>(
            create: (_) => authCubit ?? (AuthCubit()..initialize()),
            child: const AuthGate(),
          ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: AppLoading(message: 'جاري التحقق من الجلسة...'),
          );
        }

        if (state is AuthAuthenticated) {
          return MainShell(
            key: ValueKey(state.teacher.id),
            teacher: state.teacher,
          );
        }

        if (state is AuthNeedsEmailConfirmation) {
          return _EmailConfirmationScreen(email: state.email);
        }

        return const LoginScreen();
      },
    );
  }
}

class _EmailConfirmationScreen extends StatelessWidget {
  const _EmailConfirmationScreen({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 56,
                    color: AppColors.primaryLight,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تحقق من بريدك الإلكتروني',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تم إرسال رابط التفعيل إلى $email. يرجى تأكيد حسابك ثم تسجيل الدخول.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'العودة لتسجيل الدخول',
                    icon: Icons.login_rounded,
                    color: AppColors.primary,
                    onPressed: () {
                      context.read<AuthCubit>().returnToLogin();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
