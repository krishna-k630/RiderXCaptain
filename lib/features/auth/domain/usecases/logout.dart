import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class Logout extends NoParamsUseCase<void> {
  Logout(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<void> call() => _repository.logout();
}
