import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/bank_details.dart';
import '../../domain/repositories/bank_details_repository.dart';

class BankDetailsRepositoryImpl implements BankDetailsRepository {
  @override
  ResultFuture<BankDetails> simulateVerify(BankDetails details) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!AppConfig.isDemoAuthEnabled) {
      return const Error(
        ServerFailure('Bank verification API is not configured.'),
      );
    }
    if (!details.isComplete) {
      return const Error(ValidationFailure('Bank details are incomplete.'));
    }
    return Success(
      details.copyWith(verificationStatus: BankVerificationStatus.verified),
    );
  }
}
