import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/rx_empty_state.dart';

class WalletPlaceholderPage extends StatelessWidget {
  const WalletPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: const RxEmptyState(
        title: 'Wallet arrives in Phase 6',
        message:
            'Balances, withdrawals, and transactions will be backend-controlled. Demo wallet will be clearly labelled.',
        icon: Icons.account_balance_wallet_outlined,
      ),
    );
  }
}
