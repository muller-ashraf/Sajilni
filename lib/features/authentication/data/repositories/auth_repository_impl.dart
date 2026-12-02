import 'package:sajilni/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:sajilni/features/authentication/domain/entities/auth_session_result.dart';
import 'package:sajilni/features/authentication/domain/entities/teacher.dart';
import 'package:sajilni/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  const AuthRepositoryImpl(this._remoteDataSource);

  @override
  bool get hasActiveSession => _remoteDataSource.hasActiveSession;

  @override
  Stream<bool> get onSessionChanged => _remoteDataSource.onSessionChanged;

  @override
  Future<Teacher> getCurrentTeacher() async {
    final model = await _remoteDataSource.getCurrentTeacher();
    return model.toEntity();
  }

  @override
  Future<AuthSessionResult> signIn({
    required String email,
    required String password,
  }) {
    return _remoteDataSource.signIn(email: email, password: password);
  }

  @override
  Future<AuthSessionResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _remoteDataSource.signUp(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() => _remoteDataSource.signOut();

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _remoteDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
