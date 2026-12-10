import 'package:equatable/equatable.dart';

import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SendOtp extends UseCase<void, SendOtpParams> {
  SendOtp(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<void> call(SendOtpParams params) {
    return _repository.sendOtp(mobileNumber: params.mobileNumber);
  }
}

class SendOtpParams extends Equatable {
  const SendOtpParams({required this.mobileNumber});

  final String mobileNumber;

  @override
  List<Object?> get props => [mobileNumber];
}
