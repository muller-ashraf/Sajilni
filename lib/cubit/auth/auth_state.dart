part of 'auth_cubit.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthAuthenticated extends AuthState {
  final TeacherModel teacher;

  AuthAuthenticated({required this.teacher});
}

final class AuthUnauthenticated extends AuthState {}

final class AuthNeedsEmailConfirmation extends AuthState {
  final String email;

  AuthNeedsEmailConfirmation({required this.email});
}

final class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}
