import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/model/teacher_model.dart';
import 'package:sajilni/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_state.dart';

/// Manages multi-teacher Supabase authentication and current teacher profile state.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<AuthState>? _authStateSub;
  StreamSubscription<dynamic>? _supabaseAuthSub;

  AuthCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(AuthInitial());

  /// Initializes session checks and listens to Supabase auth state changes.
  Future<void> initialize() async {
    await checkSession();
    _supabaseAuthSub?.cancel();
    _supabaseAuthSub = _authRepository.onAuthStateChange.listen((event) async {
      final session = event.session;
      if (session == null) {
        if (!isClosed && state is! AuthNeedsEmailConfirmation) {
          emit(AuthUnauthenticated());
        }
      } else {
        await _loadTeacherProfile();
      }
    });
  }

  Future<void> checkSession() async {
    if (_authRepository.currentSession == null) {
      emit(AuthUnauthenticated());
      return;
    }
    await _loadTeacherProfile();
  }

  Future<void> _loadTeacherProfile() async {
    try {
      final teacher = await _authRepository.getTeacherProfile();
      if (!isClosed) {
        emit(AuthAuthenticated(teacher: teacher));
      }
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_mapAuthError(e)));
      }
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.signIn(
        email: email,
        password: password,
      );
      if (response.session != null) {
        await _loadTeacherProfile();
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(_mapAuthError(e)));
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (response.session != null) {
        await _loadTeacherProfile();
      } else {
        emit(AuthNeedsEmailConfirmation(email: email.trim()));
      }
    } catch (e) {
      emit(AuthError(_mapAuthError(e)));
    }
  }

  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      if (!isClosed) {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_mapAuthError(e)));
      }
    }
  }

  void returnToLogin() {
    emit(AuthUnauthenticated());
  }

  String _mapAuthError(Object error) {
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

  @override
  Future<void> close() async {
    await _authStateSub?.cancel();
    await _supabaseAuthSub?.cancel();
    return super.close();
  }
}
