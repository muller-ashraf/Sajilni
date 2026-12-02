import 'package:sajilni/features/authentication/domain/entities/teacher.dart';

enum AuthSessionStatus {
  authenticated,
  needsEmailConfirmation,
  unauthenticated,
}

/// Result of an authentication operation, decoupled from external auth SDK types.
class AuthSessionResult {
  final AuthSessionStatus status;
  final Teacher? teacher;
  final String? pendingEmail;

  const AuthSessionResult._({
    required this.status,
    this.teacher,
    this.pendingEmail,
  });

  const AuthSessionResult.authenticated(Teacher teacher)
      : this._(status: AuthSessionStatus.authenticated, teacher: teacher);

  const AuthSessionResult.needsEmailConfirmation(String email)
      : this._(
          status: AuthSessionStatus.needsEmailConfirmation,
          pendingEmail: email,
        );

  const AuthSessionResult.unauthenticated()
      : this._(status: AuthSessionStatus.unauthenticated);
}
