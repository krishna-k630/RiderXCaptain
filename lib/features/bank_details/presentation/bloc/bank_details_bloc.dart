import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../registration/domain/entities/bank_details.dart';

class BankDetailsBloc extends Cubit<BankDetails> {
  BankDetailsBloc(super.initial);

  void update(BankDetails details) => emit(details);

  String? validate() {
    return Validators.requiredField(
          state.accountHolderName,
          field: 'Account holder name',
        ) ??
        Validators.requiredField(state.bankName, field: 'Bank name') ??
        Validators.accountNumber(state.accountNumber) ??
        Validators.confirmAccountNumber(
          state.confirmAccountNumber,
          state.accountNumber,
        ) ??
        Validators.ifsc(state.ifscCode);
  }
}
