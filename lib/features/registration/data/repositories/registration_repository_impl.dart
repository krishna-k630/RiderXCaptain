import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/registration_draft.dart';
import '../../domain/repositories/registration_repository.dart';
import '../datasources/registration_local_datasource.dart';
import '../datasources/registration_remote_datasource.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl({
    required RegistrationLocalDataSource local,
    required RegistrationRemoteDataSource remote,
    required NetworkInfo networkInfo,
  })  : _local = local,
        _remote = remote,
        _networkInfo = networkInfo;

  final RegistrationLocalDataSource _local;
  final RegistrationRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  @override
  ResultFuture<RegistrationDraft?> loadDraft(String driverId) async {
    try {
      final draft = await _local.readDraft(driverId);
      return Success(draft);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<RegistrationDraft> saveDraft(RegistrationDraft draft) async {
    try {
      final updated = draft.copyWith(updatedAt: DateTime.now().toUtc());
      await _local.writeDraft(updated);
      return Success(updated);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<RegistrationDraft> submit(RegistrationDraft draft) async {
    if (!await _networkInfo.isConnected) {
      return const Error(NetworkFailure());
    }
    try {
      final submitted = await _remote.submit(draft);
      await _local.writeDraft(submitted);
      return Success(submitted);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<void> clearDraft(String driverId) async {
    try {
      await _local.clearDraft(driverId);
      return const Success(null);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }
}
