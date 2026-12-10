import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RestoreSession extends NoParamsUseCase<AuthSession?> {
  RestoreSession(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<AuthSession?> call() => _repository.restoreSession();
}
