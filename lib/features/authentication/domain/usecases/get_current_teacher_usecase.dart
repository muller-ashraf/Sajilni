import 'package:sajilni/features/authentication/domain/entities/teacher.dart';
import 'package:sajilni/features/authentication/domain/repositories/auth_repository.dart';

class GetCurrentTeacherUseCase {
  final AuthRepository _repository;

  const GetCurrentTeacherUseCase(this._repository);

  bool get hasActiveSession => _repository.hasActiveSession;

  Stream<bool> get onSessionChanged => _repository.onSessionChanged;

  Future<Teacher> call() => _repository.getCurrentTeacher();
}
