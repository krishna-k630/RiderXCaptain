import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/bank_details.dart';

abstract class BankDetailsRepository {
  ResultFuture<BankDetails> simulateVerify(BankDetails details);
}
