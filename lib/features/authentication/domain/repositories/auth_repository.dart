import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

/// Domain contract for teacher authentication and session state.
abstract interface class AuthRepository {
  bool get hasActiveSession;

  Stream<bool> get onSessionChanged;

  Future<Teacher> getCurrentTeacher();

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
