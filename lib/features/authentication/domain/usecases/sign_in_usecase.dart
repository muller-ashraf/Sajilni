import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:sajilni/features/authentication/domain/repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository _repository;

  const SignInUseCase(this._repository);

  Future<AuthSessionResult> call({
    required String email,
    required String password,
  }) {
    return _repository.signIn(email: email, password: password);
  }
}
