import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/authentication/data/models/teacher_model.dart';
import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote data source wrapping Supabase Auth and `public.teachers` queries.
abstract interface class AuthRemoteDataSource {
  bool get hasActiveSession;

  Stream<bool> get onSessionChanged;

  Future<TeacherModel> getCurrentTeacher();

  Future<AuthSessionResult> signIn({
    required String email,
    required String password,
  });

  Future<AuthSessionResult> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  final SupabaseClient _supabase;

  SupabaseAuthRemoteDataSource(this._supabase);

  @override
  bool get hasActiveSession => _supabase.auth.currentSession != null;

  @override
  Stream<bool> get onSessionChanged =>
      _supabase.auth.onAuthStateChange.map((event) => event.session != null);

  @override
  Future<TeacherModel> getCurrentTeacher() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw const AuthFailure('لا توجد جلسة مستخدم نشطة');
      }

      final response = await _supabase
          .from('teachers')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        return TeacherModel.fromJson(Map<String, dynamic>.from(response));
      }

      final metadataName = user.userMetadata?['full_name']?.toString().trim();
      final fallbackName =
          (metadataName != null && metadataName.isNotEmpty)
              ? metadataName
              : (user.email?.split('@').first ?? 'معلم');

      return TeacherModel(
        id: user.id,
        fullName: fallbackName,
        email: user.email ?? '',
      );
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<AuthSessionResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.session == null) {
        return const AuthSessionResult.unauthenticated();
      }
      final teacher = await getCurrentTeacher();
      return AuthSessionResult.authenticated(teacher.toEntity());
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<AuthSessionResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );
      if (response.session == null) {
        return AuthSessionResult.needsEmailConfirmation(email.trim());
      }
      final teacher = await getCurrentTeacher();
      return AuthSessionResult.authenticated(teacher.toEntity());
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = _supabase.auth.currentUser?.email;
    if (email == null || email.isEmpty) {
      throw const AuthFailure('لا توجد جلسة مستخدم نشطة');
    }

    // Step 1: Verify the current password by re-authenticating via Supabase Auth.
    try {
      await _supabase.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        throw const AuthFailure('كلمة المرور الحالية غير صحيحة');
      }
      throw AuthFailure(_mapError(e));
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }

    // Step 2: Update the authenticated user's password.
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('different from the old password') ||
          msg.contains('same password')) {
        throw const AuthFailure(
          'كلمة المرور الجديدة يجب أن تختلف عن كلمة المرور الحالية',
        );
      }
      throw AuthFailure(_mapError(e));
    } catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  String _mapError(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      }
      if (msg.contains('email not confirmed')) {
        return 'يرجى تأكيد بريدك الإلكتروني أولاً قبل تسجيل الدخول';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already exists')) {
        return 'هذا البريد الإلكتروني مسجل بالفعل';
      }
      if (msg.contains('password')) {
        return 'كلمة المرور ضعيفة؛ يجب أن تتكون من 6 أحرف على الأقل';
      }
      if (msg.contains('rate limit') || msg.contains('too many requests')) {
        return 'تم تجاوز عدد المحاولات المسموح به. حاول مرة أخرى لاحقاً';
      }
      return error.message;
    }
    return 'حدث خطأ أثناء الاتصال بالخادم. تحقق من اتصال الإنترنت وحاول مجدداً.';
  }
}
