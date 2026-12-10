import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/driver.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_session_model.dart';
import '../models/driver_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
    required ApiClient apiClient,
  })  : _remote = remoteDataSource,
        _local = localDataSource,
        _networkInfo = networkInfo,
        _apiClient = apiClient;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final ApiClient _apiClient;

  @override
  ResultFuture<void> sendOtp({required String mobileNumber}) async {
    if (!await _networkInfo.isConnected) {
      return const Error(NetworkFailure());
    }
    try {
      await _remote.sendOtp(mobileNumber: mobileNumber);
      return const Success(null);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AuthSession> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Error(NetworkFailure());
    }
    try {
      final session = await _remote.verifyOtp(
        mobileNumber: mobileNumber,
        otp: otp,
      );
      await _local.cacheSession(session);
      _apiClient.setAuthToken(session.accessToken);
      return Success(session);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AuthSession?> restoreSession() async {
    try {
      final session = await _local.readSession();
      if (session != null) {
        _apiClient.setAuthToken(session.accessToken);
      }
      return Success(session);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AuthSession> updateDriver(Driver driver) async {
    try {
      final current = await _local.readSession();
      if (current == null) {
        return const Error(AuthFailure('No active session to update.'));
      }
      final updated = AuthSessionModel(
        accessToken: current.accessToken,
        refreshToken: current.refreshToken,
        driver: DriverModel.fromEntity(driver),
        issuedAt: current.issuedAt,
      );
      await _local.cacheSession(updated);
      return Success(updated);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<void> logout() async {
    try {
      await _local.clearSession();
      _apiClient.setAuthToken(null);
      return const Success(null);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final session = await _local.readSession();
    return session != null;
  }
}
