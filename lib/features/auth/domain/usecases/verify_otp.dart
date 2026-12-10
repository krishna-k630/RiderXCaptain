import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class VerifyOtp extends UseCase<AuthSession, VerifyOtpParams> {
  VerifyOtp(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<AuthSession> call(VerifyOtpParams params) {
    return _repository.verifyOtp(
      mobileNumber: params.mobileNumber,
      otp: params.otp,
    );
  }
}

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({
    required this.mobileNumber,
    required this.otp,
  });

  final String mobileNumber;
  final String otp;

  @override
  List<Object?> get props => [mobileNumber, otp];
}
