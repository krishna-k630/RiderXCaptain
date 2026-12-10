import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/widgets/demo_banner.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../../bank_details/presentation/bloc/bank_details_bloc.dart';
import '../../../domain/entities/bank_details.dart';

class BankDetailsStep extends StatefulWidget {
  const BankDetailsStep({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  State<BankDetailsStep> createState() => _BankDetailsStepState();
}

class _BankDetailsStepState extends State<BankDetailsStep> {
  late final TextEditingController _holder;
  late final TextEditingController _bank;
  late final TextEditingController _account;
  late final TextEditingController _confirm;
  late final TextEditingController _ifsc;
  late final TextEditingController _upi;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final details = context.read<BankDetailsBloc>().state;
    _holder = TextEditingController(text: details.accountHolderName);
    _bank = TextEditingController(text: details.bankName);
    _account = TextEditingController(text: details.accountNumber);
    _confirm = TextEditingController(text: details.confirmAccountNumber);
    _ifsc = TextEditingController(text: details.ifscCode);
    _upi = TextEditingController(text: details.upiId);
  }

  @override
  void dispose() {
    _holder.dispose();
    _bank.dispose();
    _account.dispose();
    _confirm.dispose();
    _ifsc.dispose();
    _upi.dispose();
    super.dispose();
  }

  void _sync() {
    context.read<BankDetailsBloc>().update(
          BankDetails(
            accountHolderName: _holder.text,
            bankName: _bank.text,
            accountNumber: _account.text,
            confirmAccountNumber: _confirm.text,
            ifscCode: _ifsc.text.toUpperCase(),
            upiId: _upi.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BankDetailsBloc, BankDetails>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Bank account details',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const DemoBanner(
              message:
                  'Use test bank details only. Full account numbers are stored in secure storage, never SharedPreferences.',
            ),
            const SizedBox(height: 16),
            RxTextField(
              label: 'Account holder name',
              controller: _holder,
              onChanged: (_) => _sync(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Bank name',
              controller: _bank,
              onChanged: (_) => _sync(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Account number',
              controller: _account,
              obscureText: _obscure,
              keyboardType: TextInputType.number,
              onChanged: (_) => _sync(),
              suffix: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Confirm account number',
              controller: _confirm,
              obscureText: _obscure,
              keyboardType: TextInputType.number,
              onChanged: (_) => _sync(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'IFSC code',
              controller: _ifsc,
              onChanged: (_) => _sync(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'UPI ID (optional)',
              controller: _upi,
              onChanged: (_) => _sync(),
            ),
            if (state.accountNumber.length >= 4) ...[
              const SizedBox(height: 12),
              Text(
                'Masked preview: ${state.maskedAccountNumber}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            RxButton(
              label: 'Verify & continue',
              onPressed: () {
                _sync();
                final err = context.read<BankDetailsBloc>().validate();
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                widget.onContinue();
              },
            ),
            const SizedBox(height: 8),
            RxButton(
              label: 'Back',
              variant: RxButtonVariant.outline,
              onPressed: widget.onBack,
            ),
          ],
        );
      },
    );
  }
}
