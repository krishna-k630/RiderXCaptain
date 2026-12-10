import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../shared/widgets/rx_empty_state.dart';

class EarningsPlaceholderPage extends StatelessWidget {
  const EarningsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const DemoBanner(
              message:
                  'New captains start at ${AppConfig.currencySymbol}0 — no fabricated income',
            ),
            const Expanded(
              child: RxEmptyState(
                title: 'Detailed earnings in Phase 6',
                message:
                    'Charts, weekly/monthly breakdowns, and incentives will land with the earnings dashboard.',
                icon: Icons.bar_chart_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
