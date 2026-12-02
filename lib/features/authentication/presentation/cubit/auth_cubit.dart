import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';
import 'package:sajilni/features/authentication/domain/usecases/change_password_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/get_current_teacher_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_in_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_out_usecase.dart';
import 'package:sajilni/features/authentication/domain/usecases/sign_up_usecase.dart';

part 'auth_state.dart';

/// Presentation Cubit managing teacher authentication and session state.
class AuthCubit extends Cubit<AuthState> {
  final GetCurrentTeacherUseCase _getCurrentTeacher;
  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final SignOutUseCase _signOut;
  final ChangePasswordUseCase _changePassword;
  StreamSubscription<bool>? _sessionSub;

  AuthCubit({
    required GetCurrentTeacherUseCase getCurrentTeacher,
    required SignInUseCase signIn,
    required SignUpUseCase signUp,
    required SignOutUseCase signOut,
    required ChangePasswordUseCase changePassword,
  })  : _getCurrentTeacher = getCurrentTeacher,
        _signIn = signIn,
        _signUp = signUp,
        _signOut = signOut,
        _changePassword = changePassword,
        super(AuthInitial());

  Future<void> initialize() async {
    await checkSession();
    await _sessionSub?.cancel();
    _sessionSub = _getCurrentTeacher.onSessionChanged.listen((hasSession) async {
      if (!hasSession) {
        if (!isClosed && state is! AuthNeedsEmailConfirmation) {
          emit(AuthUnauthenticated());
        }
      } else {
        await _loadTeacherProfile();
      }
    });
  }

  Future<void> checkSession() async {
    if (!_getCurrentTeacher.hasActiveSession) {
      emit(AuthUnauthenticated());
      return;
    }
    await _loadTeacherProfile();
  }

  Future<void> _loadTeacherProfile() async {
    try {
      final teacher = await _getCurrentTeacher();
      if (!isClosed) {
        emit(AuthAuthenticated(teacher: teacher));
      }
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_extractMessage(e)));
      }
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final result = await _signIn(email: email, password: password);
      if (isClosed) return;
      _emitFromSessionResult(result);
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_extractMessage(e)));
      }
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final result = await _signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (isClosed) return;
      _emitFromSessionResult(result);
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_extractMessage(e)));
      }
    }
  }

  Future<void> signOut() async {
    try {
      await _signOut();
      if (!isClosed) {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      if (!isClosed) {
        emit(AuthError(_extractMessage(e)));
      }
    }
  }

  /// Verifies [currentPassword] and updates to [newPassword] without signing out.
  /// Returns an Arabic error message on failure, or `null` on success.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } catch (e) {
      return _extractMessage(e);
    }
  }

  void returnToLogin() {
    emit(AuthUnauthenticated());
  }

  void _emitFromSessionResult(AuthSessionResult result) {
    switch (result.status) {
      case AuthSessionStatus.authenticated:
        emit(AuthAuthenticated(teacher: result.teacher!));
      case AuthSessionStatus.needsEmailConfirmation:
        emit(AuthNeedsEmailConfirmation(email: result.pendingEmail ?? ''));
      case AuthSessionStatus.unauthenticated:
        emit(AuthUnauthenticated());
    }
  }

  String _extractMessage(Object error) {
    if (error is Failure) return error.message;
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }

  @override
  Future<void> close() async {
    await _sessionSub?.cancel();
    return super.close();
  }
}
