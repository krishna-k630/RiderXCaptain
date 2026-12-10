import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session.dart';
import '../entities/driver.dart';

abstract class AuthRepository {
  ResultFuture<void> sendOtp({required String mobileNumber});

  ResultFuture<AuthSession> verifyOtp({
    required String mobileNumber,
    required String otp,
  });

  ResultFuture<AuthSession?> restoreSession();

  ResultFuture<AuthSession> updateDriver(Driver driver);

  ResultFuture<void> logout();

  Future<bool> isAuthenticated();
}
